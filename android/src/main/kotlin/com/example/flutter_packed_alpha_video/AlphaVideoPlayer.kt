package com.example.flutter_packed_alpha_video

internal class AlphaVideoPlayer(
    val id: Long,
    val sourceType: String,
    val source: String,
    val layout: String,
    var loop: Boolean,
) {
    private val texture = AlphaVideoTexture.placeholder()
    private var isPlaying = false
    private var positionMillis = 0L

    fun initializationResult(): Map<String, Any?> {
        return mapOf(
            "playerId" to id,
            "textureId" to texture.textureId,
            "width" to MOCK_WIDTH,
            "height" to MOCK_HEIGHT,
            "durationMillis" to MOCK_DURATION_MILLIS,
            "isMock" to true,
        )
    }

    fun play() {
        isPlaying = true
    }

    fun pause() {
        isPlaying = false
    }

    fun stop() {
        isPlaying = false
        positionMillis = 0L
    }

    fun seekTo(positionMillis: Long) {
        this.positionMillis = positionMillis.coerceAtLeast(0L)
    }

    fun dispose() {
        isPlaying = false
        texture.release()
    }

    private companion object {
        const val MOCK_WIDTH = 320
        const val MOCK_HEIGHT = 180
        const val MOCK_DURATION_MILLIS = 2000L
    }
}
