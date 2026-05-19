package com.example.flutter_packed_alpha_video

internal class AlphaVideoRenderer {
    fun release() = Unit

    companion object {
        const val TOP_BOTTOM_FRAGMENT_SHADER = """
            #extension GL_OES_EGL_image_external : require
            precision mediump float;
            varying vec2 vTexCoord;
            uniform samplerExternalOES uTexture;

            void main() {
                vec2 rgbCoord = vec2(vTexCoord.x, vTexCoord.y * 0.5);
                vec2 alphaCoord = vec2(vTexCoord.x, 0.5 + vTexCoord.y * 0.5);
                vec4 rgb = texture2D(uTexture, rgbCoord);
                vec4 alphaSample = texture2D(uTexture, alphaCoord);
                gl_FragColor = vec4(rgb.rgb, alphaSample.r);
            }
        """
    }
}
