package com.example.flutter_packed_alpha_video

import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import kotlin.test.assertEquals
import kotlin.test.assertNull
import kotlin.test.Test

/*
 * This demonstrates a simple unit test of the Kotlin portion of this plugin's implementation.
 *
 * Once you have built the plugin's example app, you can run these tests from the command
 * line by running `./gradlew testDebugUnitTest` in the `example/android/` directory, or
 * you can run them directly from IDEs that support JUnit such as Android Studio.
 */

internal class FlutterPackedAlphaVideoPluginTest {
    @Test
    fun onMethodCall_create_returnsMockInitializationResult() {
        val handler = AlphaVideoMethodHandler()
        val result = CapturingResult()

        handler.onMethodCall(
            MethodCall(
                "create",
                mapOf(
                    "sourceType" to "asset",
                    "source" to "assets/effects/sample_top_bottom_alpha.mp4",
                    "layout" to "topBottom",
                    "loop" to false,
                ),
            ),
            result,
        )

        val payload = result.successValue as Map<*, *>
        assertEquals(1L, payload["playerId"])
        assertNull(payload["textureId"])
        assertEquals(320, payload["width"])
        assertEquals(180, payload["height"])
        assertEquals(true, payload["isMock"])
    }

    private class CapturingResult : MethodChannel.Result {
        var successValue: Any? = null

        override fun success(result: Any?) {
            successValue = result
        }

        override fun error(
            errorCode: String,
            errorMessage: String?,
            errorDetails: Any?,
        ) = throw AssertionError("$errorCode: $errorMessage")

        override fun notImplemented() = throw AssertionError("not implemented")
    }
}
