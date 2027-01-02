package io.github.rmayobre.apporium.trial

import android.app.Activity

class InstallActivity : Activity() {
    private var started = false

    // Installs only once the window is on screen. Android refuses to open its
    // confirmation dialog for an app with nothing visible.
    override fun onWindowFocusChanged(hasFocus: Boolean) {
        super.onWindowFocusChanged(hasFocus)
        if (hasFocus && !started) {
            started = true
            install(this, intent)
        }
    }
}
