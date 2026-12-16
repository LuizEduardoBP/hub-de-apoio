package dev.hubdeapoio.hub_de_apoio.wellbeing

import android.app.AppOpsManager
import android.app.usage.UsageStatsManager
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.Process
import android.provider.Settings
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * Handler do MethodChannel `hub_de_apoio/digital_wellbeing` (Nível 2 — Android).
 */
class DigitalWellbeingChannel(private val context: Context) : MethodChannel.MethodCallHandler {
    private val store = WellbeingPolicyStore(context.applicationContext)

    fun register(messenger: BinaryMessenger) {
        MethodChannel(messenger, CHANNEL_NAME).setMethodCallHandler(this)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "getPermissionStatus" -> {
                result.success(
                    mapOf(
                        "usageAccessGranted" to hasUsageAccessPermission(),
                        "overlayGranted" to hasOverlayPermission(),
                    ),
                )
            }
            "requestPermissions" -> {
                if (!hasUsageAccessPermission()) {
                    openUsageAccessSettings()
                } else if (!hasOverlayPermission()) {
                    openOverlaySettings()
                }
                result.success(null)
            }
            "openUsageAccessSettings" -> {
                openUsageAccessSettings()
                result.success(null)
            }
            "openOverlaySettings" -> {
                openOverlaySettings()
                result.success(null)
            }
            "queryDailyUsage" -> {
                val startMs = (call.argument<Number>("startEpochMs"))?.toLong() ?: 0L
                val endMs = (call.argument<Number>("endEpochMs"))?.toLong()
                    ?: System.currentTimeMillis()
                result.success(queryDailyUsage(startMs, endMs))
            }
            "listInstalledUserApps" -> {
                result.success(listInstalledUserApps())
            }
            "configurePauseShield" -> {
                val enabled = call.argument<Boolean>("enabled") ?: false
                val pauseDurationSec = call.argument<Number>("pauseDurationSec")?.toInt() ?: 300
                val rawRules = call.argument<List<Map<String, Any?>>>("rules") ?: emptyList()
                val rules = rawRules.mapNotNull { item ->
                    val pkg = item["packageName"] as? String ?: return@mapNotNull null
                    val label = item["appLabel"] as? String ?: pkg
                    val daily = (item["dailyLimitMin"] as? Number)?.toInt()
                    val session = (item["sessionLimitMin"] as? Number)?.toInt()
                    MonitoredAppRuleNative(
                        packageName = pkg,
                        appLabel = label,
                        dailyLimitMin = daily,
                        sessionLimitMin = session,
                    )
                }
                configurePauseShield(
                    PauseShieldPolicyNative(
                        enabled = enabled,
                        pauseDurationSec = pauseDurationSec,
                        rules = rules,
                    ),
                )
                result.success(null)
            }
            "stopPauseShield" -> {
                stopPauseShield()
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }

    private fun hasUsageAccessPermission(): Boolean {
        val appOps =
            context.getSystemService(Context.APP_OPS_SERVICE) as? AppOpsManager ?: return false
        val mode = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            appOps.unsafeCheckOpNoThrow(
                AppOpsManager.OPSTR_GET_USAGE_STATS,
                Process.myUid(),
                context.packageName,
            )
        } else {
            @Suppress("DEPRECATION")
            appOps.checkOpNoThrow(
                AppOpsManager.OPSTR_GET_USAGE_STATS,
                Process.myUid(),
                context.packageName,
            )
        }
        return mode == AppOpsManager.MODE_ALLOWED
    }

    private fun hasOverlayPermission(): Boolean {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            Settings.canDrawOverlays(context)
        } else {
            true
        }
    }

    private fun openUsageAccessSettings() {
        val intent = Intent(Settings.ACTION_USAGE_ACCESS_SETTINGS).apply {
            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        }
        try {
            context.startActivity(intent)
        } catch (_: Exception) {
            // Alguns dispositivos exigem abertura manual nas configurações.
        }
    }

    private fun openOverlaySettings() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.M) return
        val intent = Intent(
            Settings.ACTION_MANAGE_OVERLAY_PERMISSION,
            Uri.parse("package:${context.packageName}"),
        ).apply {
            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        }
        try {
            context.startActivity(intent)
        } catch (_: Exception) {
            // Fallback silencioso.
        }
    }

    private fun queryDailyUsage(startMs: Long, endMs: Long): List<Map<String, Any?>> {
        if (!hasUsageAccessPermission()) return emptyList()
        val usageStatsManager =
            context.getSystemService(Context.USAGE_STATS_SERVICE) as? UsageStatsManager
                ?: return emptyList()
        val stats = usageStatsManager.queryUsageStats(
            UsageStatsManager.INTERVAL_DAILY,
            startMs,
            endMs,
        ) ?: return emptyList()

        val aggregatedMs = mutableMapOf<String, Long>()
        val lastUsedByPkg = mutableMapOf<String, Long>()
        for (item in stats) {
            val pkg = item.packageName ?: continue
            if (pkg == context.packageName) continue
            val total = item.totalTimeInForeground
            if (total <= 0L) continue
            aggregatedMs[pkg] = (aggregatedMs[pkg] ?: 0L) + total
            val prevLast = lastUsedByPkg[pkg] ?: 0L
            if (item.lastTimeUsed > prevLast) {
                lastUsedByPkg[pkg] = item.lastTimeUsed
            }
        }

        val pm = context.packageManager
        val result = mutableListOf<Map<String, Any?>>()
        for ((pkg, totalMs) in aggregatedMs) {
            val minutes = (totalMs / 60_000L).toInt()
            if (minutes <= 0) continue
            val label = try {
                val appInfo = pm.getApplicationInfo(pkg, 0)
                pm.getApplicationLabel(appInfo).toString()
            } catch (_: Exception) {
                pkg
            }
            result.add(
                mapOf(
                    "packageName" to pkg,
                    "appLabel" to label,
                    "usageMinutes" to minutes,
                    "lastUsedEpochMs" to lastUsedByPkg[pkg],
                ),
            )
        }
        result.sortByDescending { (it["usageMinutes"] as? Int) ?: 0 }
        return result
    }

    private fun listInstalledUserApps(): List<Map<String, Any?>> {
        val pm = context.packageManager
        val launcherIntent = Intent(Intent.ACTION_MAIN, null).apply {
            addCategory(Intent.CATEGORY_LAUNCHER)
        }
        val activities = pm.queryIntentActivities(launcherIntent, 0)
        val seen = mutableSetOf<String>()
        val result = mutableListOf<Map<String, Any?>>()
        for (info in activities) {
            val pkg = info.activityInfo?.packageName ?: continue
            if (pkg == context.packageName || !seen.add(pkg)) continue
            val label = info.loadLabel(pm)?.toString()?.takeIf { it.isNotBlank() } ?: pkg
            result.add(
                mapOf(
                    "packageName" to pkg,
                    "appLabel" to label,
                ),
            )
        }
        result.sortBy { (it["appLabel"] as? String)?.lowercase() ?: "" }
        return result
    }

    private fun configurePauseShield(policy: PauseShieldPolicyNative) {
        store.savePolicy(policy)
        val serviceIntent = Intent(context, PauseShieldService::class.java)
        if (!policy.enabled || policy.rules.isEmpty() || !hasUsageAccessPermission() || !hasOverlayPermission()) {
            context.stopService(serviceIntent)
            return
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            context.startForegroundService(serviceIntent)
        } else {
            context.startService(serviceIntent)
        }
    }

    private fun stopPauseShield() {
        store.setDisabled()
        context.stopService(Intent(context, PauseShieldService::class.java))
    }

    companion object {
        const val CHANNEL_NAME = "hub_de_apoio/digital_wellbeing"
    }
}
