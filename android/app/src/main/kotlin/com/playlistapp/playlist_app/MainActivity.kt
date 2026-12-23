package com.playlistapp.playlist_app

import android.content.Intent
import android.content.Context
import android.media.MediaMetadataRetriever
import com.ryanheise.audioservice.AudioServiceActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.Executors
import android.os.Handler
import android.os.Looper

class MainActivity : AudioServiceActivity() {
    private var channel: MethodChannel? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val appContext = applicationContext
        val executor = Executors.newSingleThreadExecutor()
        val mainThread = Handler(Looper.getMainLooper())
        channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "playlist/platform")
        channel!!.setMethodCallHandler { call, result ->
            when (call.method) {
                "metadata" -> {
                    val path = call.argument<String>("path")
                    if (path == null) { result.error("path", "Missing file path", null); return@setMethodCallHandler }
                    executor.execute {
                        val data = mutableMapOf<String, Any>()
                        val retriever = MediaMetadataRetriever()
                        try {
                            retriever.setDataSource(path)
                            retriever.extractMetadata(MediaMetadataRetriever.METADATA_KEY_TITLE)?.let { data["title"] = it }
                            retriever.extractMetadata(MediaMetadataRetriever.METADATA_KEY_ARTIST)?.let { data["artist"] = it }
                            retriever.extractMetadata(MediaMetadataRetriever.METADATA_KEY_DURATION)?.toLongOrNull()?.let { data["durationMs"] = it }
                            retriever.embeddedPicture?.let { if (it.size <= 8 * 1024 * 1024) data["artwork"] = it }
                        } catch (_: Exception) { /* Metadata is optional; playback reports decoder errors. */ }
                        finally { retriever.release() }
                        mainThread.post { result.success(data) }
                    }
                }
                "updateWidget" -> {
                    appContext.getSharedPreferences("playlist_widget", Context.MODE_PRIVATE).edit()
                        .putString("title", call.argument<String>("title"))
                        .putString("artist", call.argument<String>("artist"))
                        .putString("artwork", call.argument<String>("artwork"))
                        .putBoolean("playing", call.argument<Boolean>("playing") ?: false).apply()
                    PlaylistWidget.updateAll(appContext)
                    result.success(null)
                }
                "initialPlayerLink" -> {
                    result.success(intent?.action == "com.playlistapp.OPEN_PLAYER")
                    if (intent?.action == "com.playlistapp.OPEN_PLAYER") intent.action = Intent.ACTION_MAIN
                }
                else -> result.notImplemented()
            }
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        if (intent.action == "com.playlistapp.OPEN_PLAYER") channel?.invokeMethod("openPlayer", null)
    }
}
