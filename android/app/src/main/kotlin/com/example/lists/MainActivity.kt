package com.example.lists

import android.content.ContentUris
import android.content.ContentValues
import android.os.Build
import android.os.Environment
import android.os.Handler
import android.os.Looper
import android.provider.MediaStore
import android.util.Log
import androidx.annotation.RequiresApi
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.IOException
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale
import java.util.concurrent.Executors

class MainActivity: FlutterActivity() {
    private val executor = Executors.newSingleThreadExecutor()
    private val mainThread = Handler(Looper.getMainLooper())

    @get:RequiresApi(Build.VERSION_CODES.Q)
    private val collection
        get() = MediaStore.Files.getContentUri(MediaStore.VOLUME_EXTERNAL_PRIMARY)

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "lists/backup")
            .setMethodCallHandler { call, result ->
                val content = call.argument<String>("content")
                if (call.method != "save" || content == null) {
                    result.notImplemented()
                } else if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) {
                    result.error("unsupported", "Backups need Android 10", null)
                } else {
                    executor.execute {
                        try {
                            saveBackup(content)
                            mainThread.post { result.success(null) }
                        } catch (e: Exception) {
                            mainThread.post { result.error("failed", e.message, null) }
                        }
                    }
                }
            }
    }

    override fun onDestroy() {
        // Lets a backup in progress finish
        executor.shutdown()
        super.onDestroy()
    }

    @RequiresApi(Build.VERSION_CODES.Q)
    private fun saveBackup(content: String) {
        val stamp = SimpleDateFormat("yyyy-MM-dd_HH-mm-ss-SSS", Locale.US).format(Date())
        val values = ContentValues().apply {
            put(MediaStore.MediaColumns.DISPLAY_NAME, "$PREFIX$stamp.json")
            put(MediaStore.MediaColumns.MIME_TYPE, "application/json")
            put(MediaStore.MediaColumns.RELATIVE_PATH, FOLDER)
            put(MediaStore.MediaColumns.IS_PENDING, 1)
        }
        val uri = contentResolver.insert(collection, values)
            ?: throw IOException("Can't create the backup file")
        try {
            val stream = contentResolver.openOutputStream(uri)
                ?: throw IOException("Can't write the backup file")
            stream.use { it.write(content.toByteArray(Charsets.UTF_8)) }
            val done = ContentValues().apply { put(MediaStore.MediaColumns.IS_PENDING, 0) }
            if (contentResolver.update(uri, done, null, null) != 1) {
                throw IOException("Can't finish the backup file")
            }
        } catch (e: Exception) {
            contentResolver.delete(uri, null, null)
            throw e
        }
        // The new file is safe by now, so failing to tidy up isn't a failed backup
        try { removeOldBackups() } catch (e: Exception) { Log.w(TAG, "Can't remove old backups", e) }
    }

    /** Keeps the newest file of each day, for the newest [DAYS_KEPT] days. */
    @RequiresApi(Build.VERSION_CODES.Q)
    private fun removeOldBackups() {
        val days = mutableSetOf<String>()
        contentResolver.query(
            collection,
            arrayOf(MediaStore.MediaColumns._ID, MediaStore.MediaColumns.DISPLAY_NAME),
            "${MediaStore.MediaColumns.RELATIVE_PATH} = ? AND " +
                "${MediaStore.MediaColumns.DISPLAY_NAME} LIKE ?",
            arrayOf("$FOLDER/", "$PREFIX%"),
            "${MediaStore.MediaColumns.DISPLAY_NAME} DESC"
        )?.use { cursor ->
            while (cursor.moveToNext()) {
                val id = cursor.getLong(0)
                val day = cursor.getString(1).removePrefix(PREFIX).take(10)
                if (day in days || days.size >= DAYS_KEPT) {
                    // Without storage permission only this app's own files
                    // are listed; one that can't be deleted is left alone
                    try {
                        contentResolver.delete(
                            ContentUris.withAppendedId(collection, id),
                            null, null
                        )
                    } catch (e: Exception) {
                        Log.w(TAG, "Can't remove a backup", e)
                    }
                } else {
                    days.add(day)
                }
            }
        }
    }

    private companion object {
        const val TAG = "LISTS_BACKUP"
        const val PREFIX = "lists_backup_"
        const val DAYS_KEPT = 7
        val FOLDER = "${Environment.DIRECTORY_DOCUMENTS}/Lists"
    }
}
