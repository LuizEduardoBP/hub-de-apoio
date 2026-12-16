package dev.hubdeapoio.hub_de_apoio.wellbeing

import android.content.Context
import org.json.JSONArray
import org.json.JSONObject

data class MonitoredAppRuleNative(
    val packageName: String,
    val appLabel: String,
    val dailyLimitMin: Int?,
    val sessionLimitMin: Int?,
)

data class PauseShieldPolicyNative(
    val enabled: Boolean,
    val pauseDurationSec: Int,
    val rules: List<MonitoredAppRuleNative>,
)

class WellbeingPolicyStore(context: Context) {
    private val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)

    fun savePolicy(policy: PauseShieldPolicyNative) {
        val rulesArray = JSONArray()
        for (rule in policy.rules) {
            val obj = JSONObject()
            obj.put("packageName", rule.packageName)
            obj.put("appLabel", rule.appLabel)
            if (rule.dailyLimitMin != null) {
                obj.put("dailyLimitMin", rule.dailyLimitMin)
            }
            if (rule.sessionLimitMin != null) {
                obj.put("sessionLimitMin", rule.sessionLimitMin)
            }
            rulesArray.put(obj)
        }
        val root = JSONObject()
        root.put("enabled", policy.enabled)
        root.put("pauseDurationSec", policy.pauseDurationSec)
        root.put("rules", rulesArray)
        prefs.edit().putString(KEY_POLICY_JSON, root.toString()).apply()
    }

    fun loadPolicy(): PauseShieldPolicyNative {
        val raw = prefs.getString(KEY_POLICY_JSON, null)
            ?: return PauseShieldPolicyNative(
                enabled = false,
                pauseDurationSec = 300,
                rules = emptyList(),
            )
        return try {
            val root = JSONObject(raw)
            val enabled = root.optBoolean("enabled", false)
            val pauseDurationSec = root.optInt("pauseDurationSec", 300)
            val arr = root.optJSONArray("rules") ?: JSONArray()
            val rules = mutableListOf<MonitoredAppRuleNative>()
            for (i in 0 until arr.length()) {
                val obj = arr.optJSONObject(i) ?: continue
                val pkg = obj.optString("packageName", "")
                if (pkg.isEmpty()) continue
                val label = obj.optString("appLabel", pkg)
                val daily = if (obj.has("dailyLimitMin") && !obj.isNull("dailyLimitMin")) {
                    obj.optInt("dailyLimitMin")
                } else {
                    null
                }
                val session = if (obj.has("sessionLimitMin") && !obj.isNull("sessionLimitMin")) {
                    obj.optInt("sessionLimitMin")
                } else {
                    null
                }
                rules.add(
                    MonitoredAppRuleNative(
                        packageName = pkg,
                        appLabel = label,
                        dailyLimitMin = daily,
                        sessionLimitMin = session,
                    ),
                )
            }
            PauseShieldPolicyNative(
                enabled = enabled,
                pauseDurationSec = pauseDurationSec,
                rules = rules,
            )
        } catch (_: Exception) {
            PauseShieldPolicyNative(
                enabled = false,
                pauseDurationSec = 300,
                rules = emptyList(),
            )
        }
    }

    fun setDisabled() {
        val current = loadPolicy()
        savePolicy(current.copy(enabled = false))
    }

    fun extendPackageUntil(packageName: String, untilEpochMs: Long) {
        prefs.edit().putLong("$KEY_EXTEND_PREFIX$packageName", untilEpochMs).apply()
    }

    fun getExtendedUntil(packageName: String): Long {
        return prefs.getLong("$KEY_EXTEND_PREFIX$packageName", 0L)
    }

    companion object {
        private const val PREFS_NAME = "hub_de_apoio_wellbeing"
        private const val KEY_POLICY_JSON = "policy_json"
        private const val KEY_EXTEND_PREFIX = "extend_until_"
    }
}
