package io.github.rmayobre.apporium.trial

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import kotlin.concurrent.thread

class InstallReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val pending = goAsync()
        thread {
            install(context.applicationContext, intent)
            pending.finish()
        }
    }
}
