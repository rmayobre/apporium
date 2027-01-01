package io.github.rmayobre.apporium.trial

import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.content.pm.PackageInstaller
import android.os.Build
import android.util.Log
import java.io.File

const val TAG = "ApporiumTrial"

/**
 * Installs the APK named by the `file` extra, asking Android not to require a tap.
 *
 * Every log line carries the `run` extra, so the test runner can match them.
 */
fun install(context: Context, request: Intent) {
    val run = request.getStringExtra("run") ?: return
    val file = File(context.filesDir, request.getStringExtra("file") ?: return)
    try {
        val installer = context.packageManager.packageInstaller
        val params = PackageInstaller.SessionParams(
            PackageInstaller.SessionParams.MODE_FULL_INSTALL,
        )
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            params.setRequireUserAction(
                PackageInstaller.SessionParams.USER_ACTION_NOT_REQUIRED,
            )
        }
        val id = installer.createSession(params)
        installer.openSession(id).use { session ->
            session.openWrite("base.apk", 0, file.length()).use { output ->
                file.inputStream().use { it.copyTo(output) }
                session.fsync(output)
            }
            val mutable =
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) PendingIntent.FLAG_MUTABLE else 0
            val status = PendingIntent.getBroadcast(
                context,
                id,
                Intent(context, StatusReceiver::class.java).putExtra("run", run),
                PendingIntent.FLAG_UPDATE_CURRENT or mutable,
            )
            session.commit(status.intentSender)
        }
        Log.i(TAG, "run=$run committed")
    } catch (error: Exception) {
        Log.e(TAG, "run=$run status=error message=$error")
    }
}
