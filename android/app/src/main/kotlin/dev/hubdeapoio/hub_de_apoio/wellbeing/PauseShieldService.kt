package dev.hubdeapoio.hub_de_apoio.wellbeing

import android.app.AppOpsManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.app.usage.UsageEvents
import android.app.usage.UsageStatsManager
import android.content.Context
import android.content.Intent
import android.graphics.Color
import android.graphics.PixelFormat
import android.graphics.Typeface
import android.graphics.drawable.GradientDrawable
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.os.Process
import android.provider.Settings
import android.util.TypedValue
import android.view.Gravity
import android.view.View
import android.view.WindowManager
import android.widget.Button
import android.widget.LinearLayout
import android.widget.TextView
import java.util.Calendar

/**
 * ForegroundService leve de Saúde Digital (Nível 2 — Android).
 *
 * Monitora o app em primeiro plano contra a política configurada em
 * [WellbeingPolicyStore] e exibe um overlay gentil anti-culpa ao atingir
 * o limite de sessão ou diário, oferecendo duas escolhas conscientes:
 * - "Fazer pausa de N min" (abre tela de pausa guiada / volta à home)
 * - "Continuar +10 min" (estende temporariamente sem bloqueio punitivo)
 */
class PauseShieldService : Service() {
    private val handler = Handler(Looper.getMainLooper())
    private lateinit var store: WellbeingPolicyStore
    private var windowManager: WindowManager? = null
    private var overlayView: View? = null

    private var currentForegroundPkg: String? = null
    private var sessionStartMs: Long = 0L

    private val pollRunnable = object : Runnable {
        override fun run() {
            try {
                checkForegroundUsage()
            } catch (_: Exception) {
                // Evita qualquer crash em segundo plano.
            }
            handler.postDelayed(this, POLL_INTERVAL_MS)
        }
    }

    override fun onCreate() {
        super.onCreate()
        store = WellbeingPolicyStore(applicationContext)
        windowManager = getSystemService(Context.WINDOW_SERVICE) as? WindowManager
        ensureNotificationChannel()
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        val policy = store.loadPolicy()
        if (!policy.enabled || policy.rules.isEmpty() || !hasPermissions()) {
            removeOverlay()
            stopSelf()
            return START_NOT_STICKY
        }

        startForeground(NOTIFICATION_ID, buildPersistentNotification())
        handler.removeCallbacks(pollRunnable)
        handler.post(pollRunnable)
        return START_STICKY
    }

    override fun onDestroy() {
        handler.removeCallbacks(pollRunnable)
        removeOverlay()
        super.onDestroy()
    }

    override fun onBind(intent: Intent?): IBinder? = null

    private fun hasPermissions(): Boolean {
        val overlayOk = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            Settings.canDrawOverlays(applicationContext)
        } else {
            true
        }
        if (!overlayOk) return false

        val appOps = getSystemService(Context.APP_OPS_SERVICE) as? AppOpsManager ?: return false
        val mode = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            appOps.unsafeCheckOpNoThrow(
                AppOpsManager.OPSTR_GET_USAGE_STATS,
                Process.myUid(),
                packageName,
            )
        } else {
            @Suppress("DEPRECATION")
            appOps.checkOpNoThrow(
                AppOpsManager.OPSTR_GET_USAGE_STATS,
                Process.myUid(),
                packageName,
            )
        }
        return mode == AppOpsManager.MODE_ALLOWED
    }

    private fun checkForegroundUsage() {
        val policy = store.loadPolicy()
        if (!policy.enabled || policy.rules.isEmpty() || !hasPermissions()) {
            removeOverlay()
            stopSelf()
            return
        }

        if (overlayView != null) {
            return
        }

        val now = System.currentTimeMillis()
        val fgPkg = detectForegroundPackage(now) ?: return
        if (fgPkg == packageName) {
            currentForegroundPkg = fgPkg
            sessionStartMs = now
            return
        }

        if (fgPkg != currentForegroundPkg) {
            currentForegroundPkg = fgPkg
            sessionStartMs = now
        }

        val rule = policy.rules.firstOrNull { it.packageName == fgPkg } ?: return
        if (now < store.getExtendedUntil(fgPkg)) {
            return
        }

        val sessionMinutes = ((now - sessionStartMs) / 60_000L).toInt()
        val dailyMinutes = queryTodayMinutesForPackage(fgPkg, now)

        val exceededSession = rule.sessionLimitMin != null &&
            rule.sessionLimitMin > 0 &&
            sessionMinutes >= rule.sessionLimitMin
        val exceededDaily = rule.dailyLimitMin != null &&
            rule.dailyLimitMin > 0 &&
            dailyMinutes >= rule.dailyLimitMin

        if (exceededSession || exceededDaily) {
            val minutesShown = if (exceededSession) sessionMinutes else dailyMinutes
            val pauseMinutes = (policy.pauseDurationSec / 60).coerceAtLeast(1)
            showGentleOverlay(
                rule = rule,
                minutesUsed = minutesShown.coerceAtLeast(1),
                pauseMinutes = pauseMinutes,
            )
        }
    }

    private fun detectForegroundPackage(nowMs: Long): String? {
        val usageStatsManager =
            getSystemService(Context.USAGE_STATS_SERVICE) as? UsageStatsManager ?: return null
        val events = usageStatsManager.queryEvents(nowMs - 15_000L, nowMs)
        val event = UsageEvents.Event()
        var lastPkg: String? = null
        while (events.hasNextEvent()) {
            events.getNextEvent(event)
            val isResumed = event.eventType == UsageEvents.Event.ACTIVITY_RESUMED ||
                @Suppress("DEPRECATION")
                (event.eventType == UsageEvents.Event.MOVE_TO_FOREGROUND)
            if (isResumed && !event.packageName.isNullOrEmpty()) {
                lastPkg = event.packageName
            }
        }
        return lastPkg ?: currentForegroundPkg
    }

    private fun queryTodayMinutesForPackage(targetPkg: String, nowMs: Long): Int {
        val usageStatsManager =
            getSystemService(Context.USAGE_STATS_SERVICE) as? UsageStatsManager ?: return 0
        val cal = Calendar.getInstance().apply {
            timeInMillis = nowMs
            set(Calendar.HOUR_OF_DAY, 0)
            set(Calendar.MINUTE, 0)
            set(Calendar.SECOND, 0)
            set(Calendar.MILLISECOND, 0)
        }
        val stats = usageStatsManager.queryUsageStats(
            UsageStatsManager.INTERVAL_DAILY,
            cal.timeInMillis,
            nowMs,
        ) ?: return 0
        var totalMs = 0L
        for (item in stats) {
            if (item.packageName == targetPkg) {
                totalMs += item.totalTimeInForeground
            }
        }
        return (totalMs / 60_000L).toInt()
    }

    private fun showGentleOverlay(
        rule: MonitoredAppRuleNative,
        minutesUsed: Int,
        pauseMinutes: Int,
    ) {
        val wm = windowManager ?: return
        if (overlayView != null) return

        val density = resources.displayMetrics.density
        fun dp(value: Int): Int = (value * density).toInt()

        val root = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER
            setBackgroundColor(Color.parseColor("#CC1E2421"))
            setPadding(dp(24), dp(24), dp(24), dp(24))
        }

        val card = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            background = GradientDrawable().apply {
                setColor(Color.parseColor("#FBF9F5"))
                cornerRadius = dp(24).toFloat()
            }
            setPadding(dp(24), dp(24), dp(24), dp(24))
        }

        val badge = TextView(this).apply {
            text = "PAUSA CONSCIENTE"
            setTextColor(Color.parseColor("#5B5080"))
            setTextSize(TypedValue.COMPLEX_UNIT_SP, 12f)
            setTypeface(null, Typeface.BOLD)
        }

        val title = TextView(this).apply {
            text = "Hora de respirar um pouco?"
            setTextColor(Color.parseColor("#1D2320"))
            setTextSize(TypedValue.COMPLEX_UNIT_SP, 21f)
            setTypeface(null, Typeface.BOLD)
            setPadding(0, dp(8), 0, dp(8))
        }

        val message = TextView(this).apply {
            text = "Já foram $minutesUsed min em ${rule.appLabel}. " +
                "Sem pressa nem culpa: você escolhe se faz uma pausa de $pauseMinutes min ou continua mais um pouco."
            setTextColor(Color.parseColor("#4A5550"))
            setTextSize(TypedValue.COMPLEX_UNIT_SP, 15f)
            setPadding(0, 0, 0, dp(20))
        }

        val pauseBtn = Button(this).apply {
            text = "Fazer pausa de $pauseMinutes min"
            isAllCaps = false
            setTextColor(Color.WHITE)
            background = GradientDrawable().apply {
                setColor(Color.parseColor("#4F6D5A"))
                cornerRadius = dp(14).toFloat()
            }
            setPadding(dp(16), dp(14), dp(16), dp(14))
            setOnClickListener {
                val now = System.currentTimeMillis()
                store.extendPackageUntil(rule.packageName, now + 60_000L)
                sessionStartMs = now
                removeOverlay()
                openPauseScreenOrHome(rule.packageName)
            }
        }

        val spacer = View(this).apply {
            layoutParams = LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT,
                dp(10),
            )
        }

        val extendBtn = Button(this).apply {
            text = "Continuar +10 min"
            isAllCaps = false
            setTextColor(Color.parseColor("#35483D"))
            background = GradientDrawable().apply {
                setColor(Color.parseColor("#E6ECE8"))
                cornerRadius = dp(14).toFloat()
            }
            setPadding(dp(16), dp(14), dp(16), dp(14))
            setOnClickListener {
                val now = System.currentTimeMillis()
                store.extendPackageUntil(rule.packageName, now + EXTEND_MS)
                sessionStartMs = now
                removeOverlay()
            }
        }

        card.addView(badge)
        card.addView(title)
        card.addView(message)
        card.addView(pauseBtn)
        card.addView(spacer)
        card.addView(extendBtn)
        root.addView(
            card,
            LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT,
                LinearLayout.LayoutParams.WRAP_CONTENT,
            ),
        )

        val layoutType = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY
        } else {
            @Suppress("DEPRECATION")
            WindowManager.LayoutParams.TYPE_PHONE
        }

        val params = WindowManager.LayoutParams(
            WindowManager.LayoutParams.MATCH_PARENT,
            WindowManager.LayoutParams.MATCH_PARENT,
            layoutType,
            WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN,
            PixelFormat.TRANSLUCENT,
        )

        try {
            wm.addView(root, params)
            overlayView = root
        } catch (_: Exception) {
            overlayView = null
        }
    }

    private fun openPauseScreenOrHome(sourcePkg: String) {
        try {
            val deepLink = Intent(
                Intent.ACTION_VIEW,
                Uri.parse("hubdeapoio://m/digital_wellbeing/pause?source=$sourcePkg"),
            ).apply {
                setPackage(packageName)
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP)
            }
            startActivity(deepLink)
        } catch (_: Exception) {
            val homeIntent = Intent(Intent.ACTION_MAIN).apply {
                addCategory(Intent.CATEGORY_HOME)
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            }
            startActivity(homeIntent)
        }
    }

    private fun removeOverlay() {
        val view = overlayView ?: return
        try {
            windowManager?.removeView(view)
        } catch (_: Exception) {
            // Já removida.
        } finally {
            overlayView = null
        }
    }

    private fun ensureNotificationChannel() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val manager = getSystemService(Context.NOTIFICATION_SERVICE) as? NotificationManager ?: return
        val channel = NotificationChannel(
            CHANNEL_ID,
            "Pausa de Tela (Monitoramento)",
            NotificationManager.IMPORTANCE_LOW,
        ).apply {
            description = "Mantém o lembrete gentil de pausa de tela ativo em segundo plano."
            setShowBadge(false)
        }
        manager.createNotificationChannel(channel)
    }

    private fun buildPersistentNotification(): Notification {
        val openIntent = packageManager.getLaunchIntentForPackage(packageName)
        val pendingIntent = if (openIntent != null) {
            PendingIntent.getActivity(
                this,
                0,
                openIntent,
                PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
            )
        } else {
            null
        }

        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Notification.Builder(this, CHANNEL_ID)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(this)
        }

        return builder
            .setContentTitle("Hub de Apoio · Pausa de Tela")
            .setContentText("Monitoramento gentil ativo para seus apps selecionados.")
            .setSmallIcon(android.R.drawable.ic_lock_idle_alarm)
            .setOngoing(true)
            .setContentIntent(pendingIntent)
            .build()
    }

    companion object {
        private const val CHANNEL_ID = "hub_wellbeing_monitor"
        private const val NOTIFICATION_ID = 41090
        private const val POLL_INTERVAL_MS = 5_000L
        private const val EXTEND_MS = 10 * 60_000L
    }
}
