package com.example.feedback_app


import android.content.ContentValues
import android.os.Build
import android.os.Environment
import android.provider.MediaStore
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterFragmentActivity() {

    private val channelName = "app.export/downloads"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            channelName
        ).setMethodCallHandler { call, result ->

            when (call.method) {
                "saveCsv" -> {
                    val fileName = call.argument<String>("fileName")
                    val content = call.argument<String>("content")
                    val folderName = call.argument<String>("folderName")

                    if (fileName.isNullOrBlank() ||
                        content == null ||
                        folderName.isNullOrBlank()
                    ) {
                        result.error(
                            "INVALID_ARGUMENTS",
                            "Missing file name, content or folder name",
                            null
                        )
                        return@setMethodCallHandler
                    }

                    Thread {
                        try {
                            val uri = saveCsvToDownloads(
                                fileName,
                                content,
                                folderName
                            )

                            runOnUiThread {
                                result.success(uri.toString())
                            }
                        } catch (e: Exception) {
                            runOnUiThread {
                                result.error(
                                    "EXPORT_FAILED",
                                    e.message,
                                    null
                                )
                            }
                        }
                    }.start()
                }

                else -> result.notImplemented()
            }
        }
    }

    private fun saveCsvToDownloads(
        fileName: String,
        content: String,
        folderName: String
    ): android.net.Uri {

        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) {
            throw UnsupportedOperationException(
                "This implementation requires Android 10 or later"
            )
        }

        val resolver = applicationContext.contentResolver

        val values = ContentValues().apply {
            put(MediaStore.MediaColumns.DISPLAY_NAME, fileName)
            put(MediaStore.MediaColumns.MIME_TYPE, "text/csv")
            put(
                MediaStore.MediaColumns.RELATIVE_PATH,
                "${Environment.DIRECTORY_DOWNLOADS}/$folderName"
            )
            put(MediaStore.MediaColumns.IS_PENDING, 1)
        }

        val collection = MediaStore.Downloads.EXTERNAL_CONTENT_URI

        val uri = resolver.insert(collection, values)
            ?: throw IllegalStateException(
                "Could not create CSV file in Downloads"
            )

        try {
            resolver.openOutputStream(uri)?.use { outputStream ->
                outputStream.write(content.toByteArray(Charsets.UTF_8))
                outputStream.flush()
            } ?: throw IllegalStateException(
                "Could not open CSV output stream"
            )

            val completedValues = ContentValues().apply {
                put(MediaStore.MediaColumns.IS_PENDING, 0)
            }

            resolver.update(uri, completedValues, null, null)

            return uri
        } catch (e: Exception) {
            resolver.delete(uri, null, null)
            throw e
        }
    }
}
