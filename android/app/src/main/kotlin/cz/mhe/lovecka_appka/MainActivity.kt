package cz.mhe.lovecka_appka

import android.os.Build
import android.view.WindowInsets
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Výška systémové navigační lišty (tlačítka nebo gesta) v pixelech.
        // Některé telefony (Samsung, Android 15+) ji Flutteru občas nepředají
        // a spodní lišta aplikace pak zajede pod systémová tlačítka.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "huntxp/okno").setMethodCallHandler { volani, vysledek ->
            when (volani.method) {
                "spodniOkraj" -> {
                    val insets = window.decorView.rootWindowInsets
                    val px = when {
                        insets == null -> 0
                        Build.VERSION.SDK_INT >= Build.VERSION_CODES.R ->
                            insets.getInsets(WindowInsets.Type.navigationBars()).bottom
                        else -> @Suppress("DEPRECATION") insets.systemWindowInsetBottom
                    }
                    vysledek.success(px / resources.displayMetrics.density.toDouble())
                }
                else -> vysledek.notImplemented()
            }
        }
    }
}
