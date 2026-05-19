package com.example.flutter_packed_alpha_video

import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

internal class AlphaVideoMethodHandler : MethodChannel.MethodCallHandler {
    private val players = mutableMapOf<Long, AlphaVideoPlayer>()
    private var nextPlayerId = 1L

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "create", "initialize" -> create(call, result)
            "play" -> withPlayer(call, result) { player ->
                player.play()
                result.success(null)
            }
            "pause" -> withPlayer(call, result) { player ->
                player.pause()
                result.success(null)
            }
            "stop" -> withPlayer(call, result) { player ->
                player.stop()
                result.success(null)
            }
            "seekTo" -> withPlayer(call, result) { player ->
                val positionMillis = call.argument<Number>("positionMillis")?.toLong() ?: 0L
                player.seekTo(positionMillis)
                result.success(null)
            }
            "setLooping" -> withPlayer(call, result) { player ->
                player.loop = call.argument<Boolean>("loop") ?: false
                result.success(null)
            }
            "dispose" -> dispose(call, result)
            else -> result.notImplemented()
        }
    }

    fun disposeAll() {
        players.values.forEach { player -> player.dispose() }
        players.clear()
    }

    private fun create(call: MethodCall, result: MethodChannel.Result) {
        val layout = call.argument<String>("layout") ?: "topBottom"
        if (layout != "topBottom") {
            result.error(
                "unsupported_layout",
                "Only topBottom packed-alpha layout is supported by the Android MVP stub.",
                null,
            )
            return
        }

        val playerId = nextPlayerId++
        val player = AlphaVideoPlayer(
            id = playerId,
            sourceType = call.argument<String>("sourceType") ?: "asset",
            source = call.argument<String>("source") ?: "",
            layout = layout,
            loop = call.argument<Boolean>("loop") ?: false,
        )
        players[playerId] = player

        result.success(player.initializationResult())
    }

    private fun dispose(call: MethodCall, result: MethodChannel.Result) {
        val playerId = call.argument<Number>("playerId")?.toLong()
        if (playerId == null) {
            result.error("missing_player_id", "Missing playerId.", null)
            return
        }

        players.remove(playerId)?.dispose()
        result.success(null)
    }

    private inline fun withPlayer(
        call: MethodCall,
        result: MethodChannel.Result,
        block: (AlphaVideoPlayer) -> Unit,
    ) {
        val playerId = call.argument<Number>("playerId")?.toLong()
        val player = playerId?.let { id -> players[id] }
        if (player == null) {
            result.error("unknown_player", "Unknown alpha video player: $playerId", null)
            return
        }

        block(player)
    }
}
