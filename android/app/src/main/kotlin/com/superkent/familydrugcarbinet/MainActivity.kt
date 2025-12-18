package com.superkent.familydrugcarbinet

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.superkent.familydrugcarbinet/config"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "getAdConfig" -> {
                    val config = mapOf(
                        "bannerId" to getString(R.string.admob_banner_id),
                        "interstitialId" to getString(R.string.admob_interstitial_id),
                        "appOpenId" to getString(R.string.admob_app_open_id)
                    )
                    result.success(config)
                }
                else -> result.notImplemented()
            }
        }
    }
}
