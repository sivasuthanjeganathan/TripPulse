package lk.trippulse.app

import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import android.util.Log
import android.view.View
import androidx.annotation.RequiresApi
import androidx.core.view.WindowCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var releaseSplash: (() -> Unit)? = null

    // Use the same cold-start decision for the native listener and Dart.
    // Flutter observes the transition scale, which can differ from animator duration.
    private val reduceMotion by lazy {
        fun disabled(scale: String) = Settings.Global.getFloat(contentResolver, scale, 1f) == 0f
        disabled(Settings.Global.ANIMATOR_DURATION_SCALE) ||
                disabled(Settings.Global.TRANSITION_ANIMATION_SCALE)
    }

    override fun getDartEntrypointArgs(): List<String>? {
        val args = super.getDartEntrypointArgs()
        return if (reduceMotion) args.orEmpty() + "trippulse.reduceMotion" else args
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            WindowCompat.setDecorFitsSystemWindows(window, false)
            // Without a custom listener Android dismisses the splash on first draw.
            if (!reduceMotion) coordinateSplash()
        }
        traceStartup("reduceMotion=$reduceMotion, customExit=${releaseSplash != null}")
    }

    override fun onFlutterUiDisplayed() {
        super.onFlutterUiDisplayed()
        traceStartup("Flutter surface displayed")
    }

    private fun traceStartup(message: String) {
        if (Log.isLoggable("TripPulseStartup", Log.DEBUG)) Log.d("TripPulseStartup", message)
    }

    @RequiresApi(Build.VERSION_CODES.S)
    private fun coordinateSplash() {
        val messenger = flutterEngine?.dartExecutor?.binaryMessenger ?: return
        val channel = MethodChannel(messenger, "lk.trippulse.app/startup")
        val flutterView = findViewById<View>(FLUTTER_VIEW_ID)
        var pending: MethodChannel.Result? = null
        var bounds: List<Double>? = null
        var removeView: (() -> Unit)? = null
        val main = Handler(Looper.getMainLooper())
        val timeout = Runnable { releaseSplash?.invoke() }

        // Android and Dart can arrive in either order. Never hold the system
        // view indefinitely, even if Dart is paused or the activity goes away.
        releaseSplash = {
            releaseSplash = null
            main.removeCallbacks(timeout)
            removeView?.invoke()
            traceStartup("Release requested, native view received=${removeView != null}")
            removeView = null
            pending?.success(null)
            pending = null
            channel.setMethodCallHandler(null)
        }
        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "measure" -> if (removeView != null) result.success(bounds) else pending = result
                "release" -> {
                    releaseSplash?.invoke()
                    result.success(null)
                }

                else -> result.notImplemented()
            }
        }
        splashScreen.setOnExitAnimationListener { splash ->
            // Clear only on delivery. If Dart releases during the transfer,
            // Android can already have attached a view that we must remove.
            splashScreen.clearOnExitAnimationListener()
            if (releaseSplash == null) {
                splash.remove()
                traceStartup("Removed late native splash")
                return@setOnExitAnimationListener
            }
            removeView = { splash.remove() }
            main.postDelayed(timeout, 500)
            val icon = splash.iconView
            if (icon != null && icon.width > 0) {
                val origin = IntArray(2)
                val position = IntArray(2)
                flutterView.getLocationOnScreen(origin)
                icon.getLocationOnScreen(position)
                // The icon view contains the 192 dp viewport of splash_icon.
                // Return the center and artwork width in Flutter surface pixels.
                bounds = listOf(
                    position[0] - origin[0] + icon.width / 2.0,
                    position[1] - origin[1] + icon.height / 2.0,
                    icon.width / 2.0,
                )
            }
            pending?.success(bounds)
            pending = null
        }
    }

    override fun onDestroy() {
        releaseSplash?.invoke()
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            splashScreen.clearOnExitAnimationListener()
        }
        super.onDestroy()
    }
}
