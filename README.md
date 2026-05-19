# flutter_packed_alpha_video

A Flutter plugin MVP for rendering packed-alpha videos as transparent overlay effects.

This package is not a general-purpose video player. It is designed for short transparent effects such as campaign overlays, commerce event effects, particle animations, reward animations, and AR-style UI effects.

Current status: the Dart API, example app, MethodChannel wiring, Android plugin entry point, and Android stub player are implemented. Native Media3 decoding, OpenGL rendering, and Flutter Texture output are the next implementation phases.

See [PLAN.md](PLAN.md) for the implementation roadmap.

## Why packed-alpha?

Many native video pipelines do not reliably preserve alpha channels from WebM, MOV, or HEVC alpha across Android devices and Flutter renderer configurations.

This package uses a regular MP4 where the RGB frame and alpha mask are packed into one video frame. Android can decode the MP4 through the normal media pipeline, then a native shader can reconstruct RGBA before handing the result to Flutter as a Texture.

## Packed format

MVP layout: `AlphaVideoLayout.topBottom`

```text
+----------------------+
| RGB frame            |
+----------------------+
| Alpha mask grayscale |
+----------------------+
```

The encoded video dimensions are `width x height * 2`.

The rendered output dimensions are `width x height`.

Alpha mask values:

- white = opaque
- black = transparent

`AlphaVideoLayout.sideBySide` is present in the public enum but intentionally unsupported in the Android MVP.

## Usage

```dart
Stack(
  children: [
    const ProductPage(),
    IgnorePointer(
      child: AlphaVideoView.asset(
        'assets/effects/sample_top_bottom_alpha.mp4',
        autoPlay: true,
        loop: false,
        fit: BoxFit.cover,
        layout: AlphaVideoLayout.topBottom,
      ),
    ),
  ],
)
```

With a controller:

```dart
final controller = AlphaVideoController();

AlphaVideoView.asset(
  'assets/effects/sample_top_bottom_alpha.mp4',
  controller: controller,
  autoPlay: true,
);

await controller.pause();
await controller.seekTo(Duration.zero);
await controller.play();
await controller.dispose();
```

## Android rendering plan

The intended native pipeline is:

```text
Flutter AlphaVideoView
  -> MethodChannel
      -> Android Kotlin plugin
          -> Media3 ExoPlayer
          -> SurfaceTexture decode target
          -> OpenGL ES renderer
          -> Fragment shader
              -> samples top RGB region
              -> samples bottom alpha mask region
          -> Flutter TextureRegistry output
```

Shader concept:

```glsl
precision mediump float;
varying vec2 vTexCoord;
uniform sampler2D uTexture;

void main() {
  vec2 rgbCoord = vec2(vTexCoord.x, vTexCoord.y * 0.5);
  vec2 alphaCoord = vec2(vTexCoord.x, 0.5 + vTexCoord.y * 0.5);
  vec4 rgb = texture2D(uTexture, rgbCoord);
  vec4 alphaSample = texture2D(uTexture, alphaCoord);
  gl_FragColor = vec4(rgb.rgb, alphaSample.r);
}
```

The Android implementation will use `samplerExternalOES` for decoded external textures and apply the `SurfaceTexture` transform matrix before sampling.

## Example

The example app includes:

- `AlphaVideoView.asset()`
- controller-driven play, pause, stop, replay, and loop controls
- checkerboard background
- Flutter UI behind the overlay
- a small packed-alpha MP4 sample at `example/assets/effects/sample_top_bottom_alpha.mp4`

Run it with:

```sh
cd example
fvm flutter run
```

## MVP scope

Included in this skeleton:

- Android-only plugin registration
- Dart public API
- MethodChannel calls for create, play, pause, stop, seek, loop, and dispose
- Android stub responses
- placeholder/fallback overlay rendering while native Texture output is not implemented
- sample app and tests

Planned next phases:

1. Create a real `TextureRegistry.SurfaceTextureEntry`.
2. Attach Media3 ExoPlayer output to a decode `SurfaceTexture`.
3. Add an OpenGL ES renderer for top-bottom RGB + alpha composition.
4. Publish the composed RGBA frames through Flutter Texture.
5. Add completion/error events from Android to Dart.
