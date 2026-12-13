package com.vignesh.upipaymentlab

import android.app.Activity
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.security.MessageDigest
import java.util.Locale

class UpiIntentBridge(private val activity: Activity) : MethodChannel.MethodCallHandler {
    private val requestCode = 41005
    private var pending: MethodChannel.Result? = null

    @Suppress("DEPRECATION")
    private fun apps(uri: Uri): List<Map<String, String>> {
        val manager = activity.packageManager
        return manager.queryIntentActivities(Intent(Intent.ACTION_VIEW, uri), PackageManager.MATCH_DEFAULT_ONLY)
            .filter { it.activityInfo.exported && it.activityInfo.enabled }
            .distinctBy { it.activityInfo.packageName }
            .map {
                val id = it.activityInfo.packageName
                val name = it.activityInfo.applicationInfo?.let { info ->
                    manager.getApplicationLabel(info).toString().lineSequence().first().trim().take(64)
                }
                mapOf("package" to id, "label" to (name?.takeIf(String::isNotBlank) ?: id))
            }
            .sortedBy { it["label"] }
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        if (pending != null) return result.error("busy", "Already waiting for a result", null)
        try {
            if (call.method != "launch" && call.method != "apps") return result.notImplemented()
            val uri = Uri.parse(call.argument<String>("uri") ?: "")
            if (uri.scheme != "upi" || uri.authority != "pay" || !uri.path.isNullOrEmpty() ||
                uri.getQueryParameter("cu") != "INR" || uri.getQueryParameter("pa").isNullOrBlank() ||
                uri.getQueryParameter("am")?.toBigDecimalOrNull()?.signum() != 1) {
                return result.error("invalid", "Invalid request", null)
            }
            if (call.method == "apps") return result.success(apps(uri))
            val target = call.argument<String>("package")
            val reference = uri.getQueryParameter("tr").orEmpty()
            if (call.argument<Boolean>("confirmed") != true || reference.isBlank() ||
                target.isNullOrBlank() || apps(uri).none { it["package"] == target }) {
                return result.error("unavailable", "Unavailable payment app", null)
            }

            // Reserve before dispatch. Never replay an uncertain payment after process death.
            val key = MessageDigest.getInstance("SHA-256")
                .digest(reference.uppercase(Locale.ROOT).toByteArray())
                .joinToString("") { "%02x".format(it) }
            val used = activity.getSharedPreferences("upi_references", Activity.MODE_PRIVATE)
            if (used.contains(key)) return result.error("duplicate", "Reference already used", null)
            if (!used.edit().putBoolean(key, true).commit()) {
                return result.error("storage", "Cannot reserve reference", null)
            }
            pending = result
            activity.startActivityForResult(Intent(Intent.ACTION_VIEW, uri).setPackage(target), requestCode)
        } catch (_: Exception) {
            pending = null
            result.error("unavailable", "Cannot open payment app", null)
        }
    }

    fun onResult(request: Int, code: Int, data: Intent?): Boolean {
        if (request != requestCode) return false
        val callback = pending ?: return true
        pending = null
        val raw = try {
            val response = listOf("response", "Response", "RESPONSE")
                .firstNotNullOfOrNull { data?.getStringExtra(it)?.takeIf(String::isNotBlank) }
                ?: data?.dataString
                ?: listOf("Status", "status", "txnId", "txnRef", "responseCode", "ApprovalRefNo")
                    .mapNotNull { key -> data?.getStringExtra(key)?.let { key + "=" + Uri.encode(it) } }
                    .joinToString("&")
            response.takeIf { it.length <= 8192 }
        } catch (_: Exception) { null }
        callback.success(mapOf("code" to code, "raw" to raw))
        return true
    }
}
