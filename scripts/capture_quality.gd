class_name ShowcaseCaptureQuality
extends RefCounted

## Capture settings are opt-in; interactive project defaults remain inexpensive.
static func apply(viewport: Viewport, quality: String) -> void:
	assert(quality in ["preview", "high", "final"])
	if quality == "preview":
		return
	viewport.msaa_3d = Viewport.MSAA_4X
	viewport.use_taa = true
	viewport.positional_shadow_atlas_size = 8192
	viewport.positional_shadow_atlas_quad_0 = Viewport.SHADOW_ATLAS_QUADRANT_SUBDIV_1
	viewport.positional_shadow_atlas_quad_1 = Viewport.SHADOW_ATLAS_QUADRANT_SUBDIV_4
	RenderingServer.directional_shadow_atlas_set_size(8192, true)
	RenderingServer.directional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_HIGH)
	RenderingServer.positional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_HIGH)
	RenderingServer.environment_set_ssao_quality(RenderingServer.ENV_SSAO_QUALITY_HIGH, false, 0.5, 2, 20.0, 40.0)
	RenderingServer.environment_set_ssil_quality(RenderingServer.ENV_SSIL_QUALITY_HIGH, false, 0.5, 4, 20.0, 40.0)
	RenderingServer.environment_set_ssr_half_size(false)
