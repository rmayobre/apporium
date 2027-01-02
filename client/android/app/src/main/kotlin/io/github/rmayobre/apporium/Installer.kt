package io.github.rmayobre.apporium

import android.app.Activity
import android.app.PendingIntent
import android.content.Intent
import android.content.pm.PackageInfo
import android.content.pm.PackageInstaller
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.provider.Settings
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.security.MessageDigest
import kotlin.concurrent.thread

private const val UNINSTALL = 4100

/** What only Android can do (spec 008): ask about, install and remove apps. */
class Installer(private val activity: Activity, messenger: BinaryMessenger) {
    private var uninstalling: MethodChannel.Result? = null

    init {
        MethodChannel(messenger, "apporium/installer").setMethodCallHandler(::handle)
    }

    private fun handle(call: MethodCall, result: MethodChannel.Result) {
        try {
            when (call.method) {
                "device" -> result.success(
                    mapOf(
                        "sdk" to Build.VERSION.SDK_INT,
                        "abis" to Build.SUPPORTED_ABIS.toList(),
                        "cache" to activity.cacheDir.path,
                    ),
                )
                "installed" -> result.success(installed(call.arguments as String))
                "canInstall" -> result.success(activity.packageManager.canRequestPackageInstalls())
                "openInstallSettings" -> {
                    activity.startActivity(
                        Intent(
                            Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES,
                            Uri.parse("package:${activity.packageName}"),
                        ),
                    )
                    result.success(null)
                }
                "install" -> install(
                    File(call.argument<String>("path")!!),
                    call.argument<String>("appId")!!,
                    result,
                )
                "launch" -> {
                    activity.packageManager
                        .getLaunchIntentForPackage(call.arguments as String)
                        ?.let(activity::startActivity)
                    result.success(null)
                }
                "uninstall" -> {
                    uninstalling?.success(null)
                    uninstalling = result
                    @Suppress("DEPRECATION")
                    activity.startActivityForResult(
                        Intent(Intent.ACTION_DELETE, Uri.parse("package:${call.arguments}")),
                        UNINSTALL,
                    )
                }
                else -> result.notImplemented()
            }
        } catch (error: Exception) {
            result.error("installer", error.message, null)
        }
    }

    fun onActivityResult(requestCode: Int): Boolean {
        if (requestCode != UNINSTALL) return false
        uninstalling?.success(null)
        uninstalling = null
        return true
    }

    private fun installed(appId: String): Map<String, Any>? {
        val signing = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            PackageManager.GET_SIGNING_CERTIFICATES
        } else {
            @Suppress("DEPRECATION")
            PackageManager.GET_SIGNATURES
        }
        val info: PackageInfo = try {
            activity.packageManager.getPackageInfo(appId, signing or PackageManager.GET_PERMISSIONS)
        } catch (_: PackageManager.NameNotFoundException) {
            return null
        }
        val signatures = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            // With a rotated key, the history includes the earlier ones.
            info.signingInfo?.let {
                if (it.hasMultipleSigners()) it.apkContentsSigners else it.signingCertificateHistory
            }
        } else {
            @Suppress("DEPRECATION")
            info.signatures
        }
        val version = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            info.longVersionCode
        } else {
            @Suppress("DEPRECATION")
            info.versionCode.toLong()
        }
        val digest = MessageDigest.getInstance("SHA-256")
        return mapOf(
            "versionCode" to version,
            "versionName" to (info.versionName ?: ""),
            "permissions" to (info.requestedPermissions?.toList() ?: emptyList<String>()),
            "certificates" to signatures.orEmpty().map { signature ->
                digest.digest(signature.toByteArray()).joinToString("") { "%02x".format(it) }
            },
        )
    }

    /** Answers with null once installed, or with what to tell the person. */
    private fun install(file: File, appId: String, result: MethodChannel.Result) {
        val installer = activity.packageManager.packageInstaller
        thread {
            try {
                val params = PackageInstaller.SessionParams(
                    PackageInstaller.SessionParams.MODE_FULL_INSTALL,
                )
                // Android refuses the file if it is a different package.
                params.setAppPackageName(appId)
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
                    val mutable = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                        PendingIntent.FLAG_MUTABLE
                    } else {
                        0
                    }
                    InstallStatusReceiver.waiting[id] = { problem ->
                        file.delete()
                        activity.runOnUiThread { result.success(problem) }
                    }
                    val status = PendingIntent.getBroadcast(
                        activity,
                        id,
                        Intent(activity, InstallStatusReceiver::class.java),
                        PendingIntent.FLAG_UPDATE_CURRENT or mutable,
                    )
                    session.commit(status.intentSender)
                }
            } catch (error: Exception) {
                file.delete()
                activity.runOnUiThread {
                    result.success("Android could not install it: ${error.message}")
                }
            }
        }
    }
}
