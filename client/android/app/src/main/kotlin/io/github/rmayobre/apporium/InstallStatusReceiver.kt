package io.github.rmayobre.apporium

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.pm.PackageInstaller
import android.os.Build
import java.util.concurrent.ConcurrentHashMap

/** What Android says about an install: ask the person, or how it ended. */
class InstallStatusReceiver : BroadcastReceiver() {
    companion object {
        /** Who to tell, by session. */
        val waiting = ConcurrentHashMap<Int, (String?) -> Unit>()
    }

    override fun onReceive(context: Context, intent: Intent) {
        val session = intent.getIntExtra(PackageInstaller.EXTRA_SESSION_ID, -1)
        val status = intent.getIntExtra(PackageInstaller.EXTRA_STATUS, PackageInstaller.STATUS_FAILURE)
        if (status == PackageInstaller.STATUS_PENDING_USER_ACTION) {
            val confirm = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                intent.getParcelableExtra(Intent.EXTRA_INTENT, Intent::class.java)
            } else {
                @Suppress("DEPRECATION")
                intent.getParcelableExtra(Intent.EXTRA_INTENT)
            }
            context.startActivity(confirm?.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK) ?: return)
            return
        }
        waiting.remove(session)?.invoke(
            when (status) {
                PackageInstaller.STATUS_SUCCESS -> null
                // The person said no, which needs no message.
                PackageInstaller.STATUS_FAILURE_ABORTED -> ""
                PackageInstaller.STATUS_FAILURE_STORAGE -> "There is not enough space."
                PackageInstaller.STATUS_FAILURE_CONFLICT ->
                    "It conflicts with an app already on this phone."
                PackageInstaller.STATUS_FAILURE_INCOMPATIBLE -> "It does not work on this phone."
                else -> "Android did not install it: " +
                    intent.getStringExtra(PackageInstaller.EXTRA_STATUS_MESSAGE)
            },
        )
    }
}
