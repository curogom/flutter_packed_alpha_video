package com.example.flutter_packed_alpha_video

import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodChannel

/** FlutterPackedAlphaVideoPlugin */
class FlutterPackedAlphaVideoPlugin : FlutterPlugin {
    private lateinit var channel: MethodChannel
    private var methodHandler: AlphaVideoMethodHandler? = null

    override fun onAttachedToEngine(flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
        channel = MethodChannel(flutterPluginBinding.binaryMessenger, "flutter_packed_alpha_video")
        methodHandler = AlphaVideoMethodHandler()
        channel.setMethodCallHandler(methodHandler)
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
        methodHandler?.disposeAll()
        methodHandler = null
    }
}
