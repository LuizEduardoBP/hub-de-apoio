package dev.hubdeapoio.hub_de_apoio

import dev.hubdeapoio.hub_de_apoio.wellbeing.DigitalWellbeingChannel
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        DigitalWellbeingChannel(this).register(flutterEngine.dartExecutor.binaryMessenger)
    }
}
