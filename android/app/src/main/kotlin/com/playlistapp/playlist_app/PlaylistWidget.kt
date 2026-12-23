package com.playlistapp.playlist_app

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.view.KeyEvent
import android.widget.RemoteViews
import com.ryanheise.audioservice.MediaButtonReceiver

class PlaylistWidget : AppWidgetProvider() {
    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        ids.forEach { manager.updateAppWidget(it, render(context)) }
    }

    companion object {
        fun updateAll(context: Context) {
            val manager = AppWidgetManager.getInstance(context)
            val ids = manager.getAppWidgetIds(ComponentName(context, PlaylistWidget::class.java))
            if (ids.isNotEmpty()) manager.updateAppWidget(ids, render(context))
        }

        private fun render(context: Context): RemoteViews {
            val prefs = context.getSharedPreferences("playlist_widget", Context.MODE_PRIVATE)
            val views = RemoteViews(context.packageName, R.layout.playlist_widget)
            views.setTextViewText(R.id.widget_title, prefs.getString("title", "Your music lives here"))
            views.setTextViewText(R.id.widget_artist, prefs.getString("artist", "Open Playlist to choose a song"))
            val playing = prefs.getBoolean("playing", false)
            views.setImageViewResource(R.id.widget_toggle, if (playing) android.R.drawable.ic_media_pause else android.R.drawable.ic_media_play)
            views.setContentDescription(R.id.widget_toggle, if (playing) "Pause" else "Play")
            views.setImageViewResource(R.id.widget_art, R.drawable.widget_record)
            prefs.getString("artwork", null)?.let { path ->
                try {
                    val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
                    BitmapFactory.decodeFile(path, bounds)
                    val options = BitmapFactory.Options().apply { inSampleSize = maxOf(1, maxOf(bounds.outWidth, bounds.outHeight) / 128) }
                    BitmapFactory.decodeFile(path, options)?.let { image ->
                        views.setImageViewBitmap(R.id.widget_art, Bitmap.createScaledBitmap(image, 128, 128, true))
                    }
                } catch (_: Exception) { /* Keep the record fallback. */ }
            }
            val open = Intent(context, MainActivity::class.java).apply {
                action = "com.playlistapp.OPEN_PLAYER"
                flags = Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_CLEAR_TOP
            }
            val flags = PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            views.setOnClickPendingIntent(R.id.widget_root, PendingIntent.getActivity(context, 10, open, flags))
            // An explicit media-button broadcast reaches the same audio_service session as the lock screen.
            val toggle = Intent(context, MediaButtonReceiver::class.java).apply {
                action = Intent.ACTION_MEDIA_BUTTON
                putExtra(Intent.EXTRA_KEY_EVENT, KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_MEDIA_PLAY_PAUSE))
            }
            views.setOnClickPendingIntent(R.id.widget_toggle, PendingIntent.getBroadcast(context, 11, toggle, flags))
            return views
        }
    }
}
