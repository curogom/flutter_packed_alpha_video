# flutter_packed_alpha_video plan

## Goal

Build a Flutter plugin MVP that renders packed-alpha MP4 videos as transparent overlay effects.

The package is intentionally not a general video player. It targets short visual effects that need alpha compositing over Flutter UI.

## Current state

Implemented:

- Flutter plugin skeleton
- Android-only plugin registration
- `AlphaVideoView.asset()`
- `AlphaVideoController`
- `AlphaVideoValue`
- `AlphaVideoLayout.topBottom`
- MethodChannel calls for `create`, `play`, `pause`, `stop`, `seekTo`, `setLooping`, and `dispose`
- Android Kotlin stub classes for method handling, player lifecycle, texture ownership, and renderer placeholder
- Example app with checkerboard background, product UI, overlay view, and playback controls
- Small sample top-bottom packed-alpha MP4
- README documentation for packed-alpha format and intended Android rendering pipeline

Not implemented yet:

- Media3 ExoPlayer decoding
- Flutter `TextureRegistry.SurfaceTextureEntry` output
- OpenGL ES shader composition
- Android event channel for completion/error/position updates
- Real transparent video rendering on device

## Format

MVP input format is top-bottom packed alpha:

```text
+----------------------+
| RGB frame            |
+----------------------+
| Alpha mask grayscale |
+----------------------+
```

The encoded MP4 is `width x height * 2`. The rendered Flutter output is `width x height`.

Alpha mask values:

- white = opaque
- black = transparent

## Milestones

### 1. Native texture output

- Create `TextureRegistry.SurfaceTextureEntry` in Android.
- Return the real Flutter texture id from `create`.
- Render a known native test frame into the texture before connecting video.
- Verify the Flutter `Texture` widget displays that output in the example app.

### 2. Media3 playback

- Add AndroidX Media3 ExoPlayer dependency.
- Resolve Flutter asset keys with `FlutterAssets`.
- Support asset and file sources.
- Attach ExoPlayer output to an input `SurfaceTexture`.
- Implement play, pause, stop, seek, loop, and dispose against the real player.

### 3. OpenGL composition

- Build an EGL/OpenGL ES renderer.
- Sample the decoded external OES texture.
- Apply the `SurfaceTexture` transform matrix.
- Reconstruct RGBA from the top RGB half and bottom alpha mask half.
- Publish the composed output texture to Flutter.
- Start with straight alpha.

### 4. Events and controller state

- Add EventChannel or per-player event channel.
- Emit initialized, position, completed, error, and buffering events.
- Keep `AlphaVideoValue` synchronized with native playback state.
- Wire `onCompleted` and `onError` to native events instead of stub state.

### 5. Device validation

- Pixel Android 10+
- Samsung Galaxy Android 13+
- Android 15 device
- Flutter stable with Impeller enabled and disabled
- Hot restart/hot reload release stability
- Multiple simultaneous overlays
- `IgnorePointer` over interactive Flutter UI

## Acceptance criteria for Android MVP

- `AlphaVideoView.asset()` plays a packed-alpha MP4 in the example app.
- Flutter UI below the video is visible through transparent regions.
- Android device output does not show a black background.
- `IgnorePointer` lets touches pass to underlying UI.
- `play`, `pause`, `stop`, `loop`, `seekTo`, and `dispose` work.
- `onCompleted` fires after playback finishes.
- Dispose does not leak textures or crash on lifecycle changes.
- README explains the packed-alpha format and Android rendering path.

## Later work

- Evaluate whether `fvp` or Tencent VAP wrappers can cover some use cases.
- Add iOS implementation.
- Add side-by-side layout.
- Add packed-alpha encoding CLI as a separate package.
- Add quality guidance for alpha-mask compression artifacts.
