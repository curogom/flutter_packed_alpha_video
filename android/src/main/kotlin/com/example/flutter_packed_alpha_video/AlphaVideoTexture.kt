package com.example.flutter_packed_alpha_video

import io.flutter.view.TextureRegistry

internal class AlphaVideoTexture private constructor(
    private val entry: TextureRegistry.SurfaceTextureEntry?,
) {
    val textureId: Long?
        get() = entry?.id()

    fun release() {
        entry?.release()
    }

    companion object {
        fun placeholder(): AlphaVideoTexture = AlphaVideoTexture(null)
    }
}
