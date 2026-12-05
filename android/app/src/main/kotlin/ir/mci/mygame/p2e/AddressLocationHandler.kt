package ir.mci.mygame.p2e

import android.Manifest
import android.content.Context
import android.content.pm.PackageManager
import android.location.Location
import android.location.LocationManager
import android.os.CancellationSignal
import android.os.Handler
import android.os.Looper
import android.os.SystemClock
import androidx.core.content.ContextCompat
import androidx.core.location.LocationManagerCompat
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

// PLATFORM(PE-016): foreground one-shot Android location; no provider key/cache.
internal class AddressLocationHandler(private val activity: MainActivity) : MethodChannel.MethodCallHandler {
    companion object { const val PERMISSION_REQUEST = 7081 }
    private data class Request(val id: String, val result: MethodChannel.Result)
    private val manager = activity.getSystemService(Context.LOCATION_SERVICE) as LocationManager
    private val main = Handler(Looper.getMainLooper())
    private var pending: Request? = null
    private var permissionOwner: String? = null
    private val acquisitions = mutableListOf<CancellationSignal>()
    private var foreground = false
    private val timeout = Runnable {
        finish(error = if (!hasAccess()) "denied" else if (enabledProviders().isEmpty()) "services_disabled" else "unavailable")
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        val id = call.argument<String>("id")
        if (id == null || !id.matches(Regex("[a-f0-9]{32}"))) {
            result.error("invalid_request", null, null); return
        }
        when (call.method) {
            "cancel" -> { if (pending?.id == id) finish(error = "cancelled"); result.success(null) }
            "locate" -> {
                if (!foreground) { result.error("cancelled", null, null); return }
                if (pending != null || permissionOwner != null) { result.error("unavailable", null, null); return }
                pending = Request(id, result)
                if (enabledProviders().isEmpty()) { finish(error = "services_disabled"); return }
                if (hasAccess()) acquire() else {
                    permissionOwner = id
                    activity.requestPermissions(arrayOf(Manifest.permission.ACCESS_FINE_LOCATION, Manifest.permission.ACCESS_COARSE_LOCATION), PERMISSION_REQUEST)
                }
            }
            else -> result.notImplemented()
        }
    }

    fun onPermissionResult() {
        val owner = permissionOwner
        permissionOwner = null
        if (owner == null || pending?.id != owner) return
        if (hasAccess()) acquire() else finish(error = "denied")
    }

    private fun granted(permission: String) = activity.checkSelfPermission(permission) == PackageManager.PERMISSION_GRANTED
    private fun hasAccess() = granted(Manifest.permission.ACCESS_FINE_LOCATION) || granted(Manifest.permission.ACCESS_COARSE_LOCATION)
    private fun enabledProviders(): List<String> = manager.allProviders.filter { provider ->
        provider in listOf("gps", "network", "fused") && runCatching { manager.isProviderEnabled(provider) }.getOrDefault(false)
    }

    private fun acquire() {
        val request = pending ?: return
        if (!foreground) { finish(error = "cancelled"); return }
        if (!hasAccess()) { finish(error = "denied"); return }
        val available = enabledProviders()
        if (available.isEmpty()) { finish(error = "services_disabled"); return }
        var remaining = available.size
        var registered = false
        // D-297: use the explicit single-current-fix API and keep the freshness
        // guard when the OS can supply only aged coarse data or no new fix.
        // The installed AndroidX1.13.1 supplies the compatible older-API path.
        main.postDelayed(timeout, 20_000L)
        for (provider in available) {
            if (pending !== request) break
            val cancellation = CancellationSignal()
            acquisitions.add(cancellation)
            // D-290: let the OS enforce provider eligibility and coarse output.
            // Modern Android can deliver privacy-reduced GPS with coarse access;
            // older implementations may reject that provider and keep the others.
            try {
                LocationManagerCompat.getCurrentLocation(
                    manager, provider, cancellation, ContextCompat.getMainExecutor(activity),
                    callback@ { location ->
                        if (pending !== request) return@callback
                        remaining--
                        if (!foreground) { finish(error = "cancelled"); return@callback }
                        if (!hasAccess()) { finish(error = "denied"); return@callback }
                        if (enabledProviders().isEmpty()) { finish(error = "services_disabled"); return@callback }
                        if (location != null) {
                            val age = SystemClock.elapsedRealtimeNanos() - location.elapsedRealtimeNanos
                            if (age >= 0 && age <= 30_000_000_000L && location.latitude.isFinite() && location.longitude.isFinite() &&
                                location.latitude in -90.0..90.0 && location.longitude in -180.0..180.0 && location.hasAccuracy() &&
                                location.accuracy.isFinite() && location.accuracy >= 0) {
                                finish(location = location)
                                return@callback
                            }
                        }
                        if (remaining == 0) timeout.run()
                    }
                )
                registered = true
            } catch (_: SecurityException) {
                acquisitions.remove(cancellation)
                cancellation.cancel()
                remaining--
                if (!hasAccess()) { finish(error = "denied"); return }
            } catch (_: IllegalArgumentException) {
                acquisitions.remove(cancellation)
                cancellation.cancel()
                remaining--
            }
        }
        if (!registered || remaining == 0) timeout.run()
    }

    private fun finish(error: String? = null, location: Location? = null) {
        val request = pending ?: return
        pending = null
        main.removeCallbacks(timeout)
        acquisitions.forEach { runCatching { it.cancel() } }
        acquisitions.clear()
        if (location != null) request.result.success(mapOf("id" to request.id, "latitude" to location.latitude, "longitude" to location.longitude))
        else request.result.error(error ?: "unavailable", null, null)
    }
    fun onStart() { foreground = true }
    // D-285: a permission wait is pending work too; it has no listener yet.
    fun onStop() { foreground = false; finish(error = "cancelled") }
    fun dispose() { foreground = false; finish(error = "cancelled"); permissionOwner = null }
}
