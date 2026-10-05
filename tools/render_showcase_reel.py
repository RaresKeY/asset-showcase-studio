#!/usr/bin/env python3
"""Render a finite JSON shot list with hardware Godot; encode bounded intermediates."""
import argparse, json, subprocess, hashlib
from pathlib import Path
ROOT = Path(__file__).resolve().parents[1]

def run(args, **kw):
    subprocess.run([str(x) for x in args], check=True, **kw)

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('plan', type=Path)
    parser.add_argument('output', type=Path, help='Output folder inside this project')
    selection = parser.add_mutually_exclusive_group()
    selection.add_argument('--only', type=int, action='append', help='Regenerate only these one-based shot numbers; reuse matching captured shots')
    selection.add_argument('--assemble-only', action='store_true', help='Rebuild captions/delivery from unchanged captured footage')
    args = parser.parse_args()
    plan = json.loads(args.plan.read_text())
    out = args.output.resolve()
    relative = out.relative_to(ROOT)
    out.mkdir(parents=True, exist_ok=True)
    (out/'.gdignore').touch()
    fps = int(plan.get('fps', 30))
    previous_path = out/'manifest.json'
    previous = json.loads(previous_path.read_text()) if previous_path.exists() else {}
    selected = set() if args.assemble_only else set(args.only or range(1,len(plan.get('shots',[]))+1))
    if not selected.issubset(set(range(1,len(plan.get('shots',[]))+1))):
        parser.error('--only shot number is outside the plan')
    if not 1 <= fps <= 120 or not plan.get('shots'):
        raise ValueError('Expected fps 1..120 and at least one shot')
    runner = Path.home()/'workspace/godot-podman/bin/godot-podman'
    if selected:
        with (out/'import.log').open('w') as log:
            run([runner,'run','--project',ROOT,'--purpose','reel-import','--display','none','--image','localhost/godot-podman:4.7','--','godot','--headless','--path','/workspace','--editor','--import','--quit','--audio-driver','Dummy'],stdout=log,stderr=subprocess.STDOUT)
    captions, clips, provenance, ass_events = [], [], [], []
    start = 0.0
    for index, original in enumerate(plan['shots']):
        shot = dict(original)
        frames = round(float(shot['seconds'])*fps)
        if frames < 2:
            raise ValueError('Each shot needs at least two frames')
        shot['frames'] = frames
        name = f'{index+1:02d}'
        path = out/f'{name}.json'
        if index+1 in selected:
            path.write_text(json.dumps(shot,indent=2)+'\n')
        avi, clip = out/f'{name}.avi', out/f'{name}.mp4'
        if index+1 in selected:
            print(f'Rendering {name}: {shot["title"]}', flush=True)
            with (out/f'{name}.log').open('w') as log:
                run([ROOT/'tools/run_offscreen_capture.sh','--purpose','showcase-reel','--resolution','1920x1080','--','godot','--verbose','--path','/workspace','--audio-driver','Dummy','--write-movie',f'/workspace/{relative}/{name}.avi','--fixed-fps',fps,'--resolution','1920x1080','--quit-after',frames+12,'--disable-vsync','res://scenes/reel_shot.tscn','--',f'--shot=res://{relative}/{name}.json'],stdout=log,stderr=subprocess.STDOUT)
            logtext = (out/f'{name}.log').read_text()
            if 'SCRIPT ERROR:' in logtext or 'ERROR:' in logtext or 'Forward+ - Using Device' not in logtext:
                raise RuntimeError(f'Inspect {name}.log: missing hardware renderer or script error')
            run(['ffmpeg','-v','error','-y','-i',avi,'-an','-vf',f'trim=start_frame=12:end_frame={frames+12},setpts=PTS-STARTPTS','-c:v','libx264','-preset','fast','-threads','4','-crf','18','-pix_fmt','yuv420p','-movflags','+faststart',clip])
            avi.unlink()
        else:
            captured = previous.get('shots', [])
            asset = ROOT/shot['asset'].removeprefix('res://')
            if index >= len(captured) or {k:v for k,v in captured[index].get('shot', {}).items() if k not in ('title','subtitle')} != {k:v for k,v in shot.items() if k not in ('title','subtitle')} or captured[index].get('sha256') != hashlib.sha256(asset.read_bytes()).hexdigest() or not clip.is_file():
                raise RuntimeError(f'Shot {name} changed or is missing; include it with --only')
        metadata = json.loads(subprocess.check_output(['ffprobe','-v','error','-select_streams','v:0','-show_entries','stream=width,height,nb_frames,r_frame_rate','-of','json',str(clip)],text=True))['streams'][0]
        if (metadata['width'], metadata['height'], int(metadata['nb_frames']), metadata['r_frame_rate']) != (1920,1080,frames,f'{fps}/1'):
            raise RuntimeError(f'Incorrect output dimensions/frame count: {metadata}')
        clips.append(clip.name)
        asset = ROOT/shot['asset'].removeprefix('res://')
        provenance.append(dict(shot=shot,sha256=hashlib.sha256(asset.read_bytes()).hexdigest()))
        checkpoints = previous.setdefault('shots', [])
        while len(checkpoints) <= index:
            checkpoints.append({})
        checkpoints[index] = provenance[-1]
        temporary = previous_path.with_suffix('.pending')
        temporary.write_text(json.dumps(previous,indent=2)+'\n')
        temporary.replace(previous_path)
        end = start + frames/fps
        def stamp(seconds):
            ms=round(seconds*1000); return f'{ms//3600000:02}:{ms//60000%60:02}:{ms//1000%60:02},{ms%1000:03}'
        captions.append(f'{index+1}\n{stamp(start)} --> {stamp(end)}\n{shot["title"]}\n{shot.get("subtitle", "")}\n')
        def ass_stamp(seconds):
            cs=round(seconds*100); return f'{cs//360000}:{cs//6000%60:02}:{cs//100%60:02}.{cs%100:02}'
        def ass_text(value):
            return str(value).replace('\\','/').replace('{','(').replace('}',')').replace('\n',r'\N')
        text = r'{\fad(150,150)\fs42}' + ass_text(shot['title']) + r'\N{\fs24\b0}' + ass_text(shot.get('subtitle',''))
        ass_events.append(f'Dialogue: 0,{ass_stamp(start)},{ass_stamp(end)},Default,,0,0,0,,{text}\n')
        start=end
    (out/'concat.txt').write_text(''.join(f"file '{name}'\n" for name in clips))
    (out/'captions.srt').write_text('\n'.join(captions))
    (out/'captions.ass').write_text('[Script Info]\nScriptType: v4.00+\nPlayResX: 1920\nPlayResY: 1080\n\n[V4+ Styles]\nFormat: Name, Fontname, Fontsize, PrimaryColour, SecondaryColour, OutlineColour, BackColour, Bold, Italic, Underline, StrikeOut, ScaleX, ScaleY, Spacing, Angle, BorderStyle, Outline, Shadow, Alignment, MarginL, MarginR, MarginV, Encoding\nStyle: Default,DejaVu Sans,42,&H00FFFFFF,&H00FFFFFF,&H00202020,&H80000000,-1,0,0,0,100,100,0,0,1,1,1,7,48,48,48,1\n\n[Events]\nFormat: Layer, Start, End, Style, Name, MarginL, MarginR, MarginV, Effect, Text\n'+''.join(ass_events))
    run(['ffmpeg','-v','error','-y','-f','concat','-safe','0','-i',out/'concat.txt','-c','copy','-an','-movflags','+faststart',out/'pc_components_clean.mp4'])
    # Deliver captions as burned-in text and retain clean footage plus editable SRT.
    run(['ffmpeg','-v','error','-y','-i',out/'pc_components_clean.mp4','-vf',"ass=captions.ass",'-an','-c:v','libx264','-preset','fast','-threads','4','-crf','18','-pix_fmt','yuv420p','-movflags','+faststart',out/'pc_components_devlog.mp4'],cwd=out)
    (out/'manifest.json').write_text(json.dumps({'fps':fps,'resolution':[1920,1080],'seconds':start,'audio':'silent','showcase_commit':subprocess.check_output(['git','rev-parse','HEAD'],cwd=ROOT,text=True).strip(),'appearance':'Baked PBR interchange; not exact game shader proof','shots':provenance},indent=2)+'\n')
    for candidate in out.iterdir():
        if candidate.stem.isdigit() and int(candidate.stem) > len(plan['shots']) and candidate.suffix in {'.mp4','.avi','.json','.log','.png'}:
            candidate.unlink()
    print(out/'pc_components_devlog.mp4',flush=True)

if __name__ == '__main__':
    main()
