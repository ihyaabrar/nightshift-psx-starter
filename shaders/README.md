# NIGHTSHIFT PSX Shader Pack

Engine-ready shaders matching the NIGHTSHIFT PSX 3D asset pack.

## Godot 4.x (`shaders/godot4/`)
1. **`psx_spatial.gdshader`**: Assign as a `ShaderMaterial` override on imported `.glb` meshes.
   - Plug the mesh texture from `textures/<name>.png` into `albedo_tex` (`filter_nearest` is already enabled in the shader).
   - For emissive props (`vending_machine_glow`, `tv_crt_14inch`, `light_exit_sign_red`, `light_fluorescent_cage`), also plug the texture into `emissive_tex` and set `emissive_energy` to `1.0` or higher.
   - Tune `snap_resolution` (`320x240` for classic PS1, `480x270` for modern widescreen retro) and `jitter_strength`.
2. **`psx_crt_post.gdshader`**: Place a `CanvasLayer` > `ColorRect` (Layout: Full Rect, Mouse Filter: Ignore) and assign this shader material.
   - Toggle `enable_pixelate`, `dither_strength`, `color_steps` (`32.0` matches 15-bit RGB555), `scanline_strength`, and `vignette_strength`.

## Unity Built-in Pipeline (`shaders/unity/`)
1. **`PSXRetroLit.shader`**: Assign to materials referencing textures in `textures/`. Set Texture Import Filter Mode to **Point (no filter)** and disable Compression for authentic crisp pixels.
2. **`PSXDitherPost.shader`**: Attach via a simple `OnRenderImage(RenderTexture src, RenderTexture dst)` camera script using `Graphics.Blit(src, dst, postMaterial)`.

## Three.js (`shaders/threejs/psxShaderKit.ts`)
- Import `applyPsxMaterialPatch` and `createPsxPostMaterial`.
- Render your scene into a `THREE.WebGLRenderTarget` configured with `minFilter: THREE.NearestFilter`, `magFilter: THREE.NearestFilter`, and `generateMipmaps: false` at `320x240` (or `480x270`), then composite to screen using a fullscreen orthographic quad with `createPsxPostMaterial`.
