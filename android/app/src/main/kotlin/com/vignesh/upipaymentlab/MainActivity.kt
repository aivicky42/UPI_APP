package com.vignesh.upipaymentlab

import android.content.Intent
import android.content.pm.PackageInfo
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.provider.Settings
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.security.MessageDigest

class MainActivity : FlutterActivity() {
    private val upi = UpiIntentBridge(this)

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (!upi.onResult(requestCode, resultCode, data)) {
            super.onActivityResult(requestCode, resultCode, data)
        }
    }

    private val directory get() = File(cacheDir, "updates")
    private val apk get() = File(directory, "update.apk")

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "upi_lab/intent")
            .setMethodCallHandler(upi)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "upi_lab/updates")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "path" -> {
                        directory.mkdirs()
                        result.success(apk.absolutePath)
                    }
                    "settings" -> {
                        try {
                            startActivity(Intent(Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES,
                                Uri.parse("package:$packageName")))
                            result.success(null)
                        } catch (_: Exception) {
                            result.error("settings", "Settings unavailable", null)
                        }
                    }
                    "install" -> {
                        val code = call.argument<Int>("code")
                        val version = call.argument<String>("version")
                        Thread {
                            val valid = try {
                                verify(code, version)
                            } catch (_: Exception) { false }
                            runOnUiThread {
                                if (!valid) {
                                    result.error("invalid", "Incompatible APK", null)
                                } else if (isFinishing || isDestroyed) {
                                    result.error("closed", "Activity closed", null)
                                } else {
                                    openInstaller(result)
                                }
                            }
                        }.start()
                    }
                    else -> result.notImplemented()
                }
            }
    }

    @Suppress("DEPRECATION")
    private fun verify(code: Int?, version: String?): Boolean {
        val modern = Build.VERSION.SDK_INT >= 28
        val flags = if (modern) PackageManager.GET_SIGNING_CERTIFICATES else PackageManager.GET_SIGNATURES
        val candidate = packageManager.getPackageArchiveInfo(apk.path, flags) ?: return false
        val installed = packageManager.getPackageInfo(packageName, flags)
        if (candidate.packageName != packageName || candidate.versionName != version ||
            candidate.versionCode != code || candidate.versionCode <= installed.versionCode ||
            (candidate.applicationInfo?.minSdkVersion ?: Int.MAX_VALUE) > Build.VERSION.SDK_INT) return false
        fun signer(info: PackageInfo) = if (Build.VERSION.SDK_INT >= 28)
            info.signingInfo?.apkContentsSigners?.singleOrNull()
        else info.signatures?.singleOrNull()
        val signature = signer(candidate) ?: return false
        if (signature != signer(installed)) return false
        val hash = MessageDigest.getInstance("SHA-256").digest(signature.toByteArray())
        return hash.joinToString("") { "%02X".format(it) } ==
            "183B691269CD0427F74341AC39723D5F63671CABF79334DE3C0A4F94981FBC1E"
    }

    private fun openInstaller(result: MethodChannel.Result) {
        try {
            if (Build.VERSION.SDK_INT >= 26 && !packageManager.canRequestPackageInstalls()) {
                result.success("permission")
                return
            }
            val uri = FileProvider.getUriForFile(this, "$packageName.updates", apk)
            startActivity(Intent(Intent.ACTION_VIEW)
                .setDataAndType(uri, "application/vnd.android.package-archive")
                .addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION))
            result.success("opened")
        } catch (_: Exception) {
            result.error("installer", "Installer unavailable", null)
        }
    }
}
