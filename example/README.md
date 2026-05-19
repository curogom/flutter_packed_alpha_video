# flutter_packed_alpha_video_example

Example app for `flutter_packed_alpha_video`.

It demonstrates:

- `AlphaVideoView.asset()`
- `AlphaVideoController`
- play, pause, stop, replay, and loop controls
- a checkerboard background behind the overlay
- a sample top-bottom packed-alpha MP4 at `assets/effects/sample_top_bottom_alpha.mp4`

The current Android native implementation is still a stub, so the app renders a transparent fallback overlay until the Texture + Media3 + OpenGL pipeline is implemented.
