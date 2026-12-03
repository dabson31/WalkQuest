package io.github.dabson31.walkquest

import android.Manifest
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * WalkQuest's Android activity, it's the one the manifest launches (see
 * AndroidManifest.xml). adds one small platform channel for the "Physical
 * activity" permission (ACTIVITY_RECOGNITION, Android 10+) that the step
 * counter needs, done natively instead of with a plugin to keep the build
 * simple. dart side is lib/services/step_tracking/activity_permission.dart
 */
class WalkQuestActivity : FlutterActivity() {
    private var pendingResult: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "status" -> result.success(if (isGranted()) GRANTED else DENIED)
                    "request" -> request(result)
                    "openSettings" -> {
                        openAppSettings()
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun isGranted(): Boolean =
        Build.VERSION.SDK_INT < Build.VERSION_CODES.Q ||
            checkSelfPermission(Manifest.permission.ACTIVITY_RECOGNITION) ==
            PackageManager.PERMISSION_GRANTED

    private fun request(result: MethodChannel.Result) {
        if (isGranted()) {
            result.success(GRANTED)
            return
        }
        if (pendingResult != null) {
            result.error("busy", "A permission request is already running", null)
            return
        }
        pendingResult = result
        requestPermissions(arrayOf(Manifest.permission.ACTIVITY_RECOGNITION), REQUEST_CODE)
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<String>,
        grantResults: IntArray,
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode != REQUEST_CODE) return
        val result = pendingResult ?: return
        pendingResult = null

        val granted = grantResults.isNotEmpty() &&
            grantResults[0] == PackageManager.PERMISSION_GRANTED
        result.success(
            when {
                granted -> GRANTED
                // no rationale after a denial = "don't ask again": only Settings can fix it
                !shouldShowRequestPermissionRationale(Manifest.permission.ACTIVITY_RECOGNITION) ->
                    PERMANENTLY_DENIED
                else -> DENIED
            },
        )
    }

    private fun openAppSettings() {
        val intent = Intent(
            Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
            Uri.fromParts("package", packageName, null),
        ).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        startActivity(intent)
    }

    private companion object {
        const val CHANNEL = "walkquest/activity_permission"
        const val REQUEST_CODE = 4107
        const val GRANTED = "granted"
        const val DENIED = "denied"
        const val PERMANENTLY_DENIED = "permanentlyDenied"
    }
}
