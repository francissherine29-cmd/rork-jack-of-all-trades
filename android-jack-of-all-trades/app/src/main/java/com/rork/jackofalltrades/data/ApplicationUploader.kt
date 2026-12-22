package com.rork.jackofalltrades.data

import android.content.Context
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Matrix
import android.media.ExifInterface
import android.net.Uri
import android.util.Base64
import com.rork.jackofalltrades.BuildConfig
import io.ktor.client.HttpClient
import io.ktor.client.engine.android.Android
import io.ktor.client.plugins.contentnegotiation.ContentNegotiation
import io.ktor.client.request.post
import io.ktor.client.request.setBody
import io.ktor.client.statement.HttpResponse
import io.ktor.http.ContentType
import io.ktor.http.contentType
import io.ktor.http.isSuccess
import io.ktor.serialization.kotlinx.json.json
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import kotlinx.serialization.json.Json
import kotlinx.serialization.json.buildJsonObject
import kotlinx.serialization.json.put
import kotlinx.serialization.json.putJsonObject
import java.io.ByteArrayOutputStream

/**
 * Sends a provider application — details plus the three document photos —
 * to the app's inbox, which stores it and emails the owner. Debug builds
 * talk to the preview inbox; release builds use the published one.
 */
object ApplicationUploader {

    private val baseUrl: String
        get() = if (BuildConfig.DEBUG) {
            "https://ccf0yozyn1v7lawctjjg9-web-jack-of-all-trades-api.rork.live"
        } else {
            "https://jack-of-all-trades-api.rork.app"
        }

    private val client = HttpClient(Android) {
        install(ContentNegotiation) {
            json(Json { ignoreUnknownKeys = true })
        }
    }

    /** Returns true when the inbox accepted the application. */
    suspend fun send(
        context: Context,
        form: ProviderApplication,
        photoUri: Uri?,
        idUri: Uri?,
        licenseUri: Uri?,
    ): Boolean = withContext(Dispatchers.IO) {
        val photo = photoUri?.let { context.loadDocumentImage(it) } ?: return@withContext false
        val id = idUri?.let { context.loadDocumentImage(it) } ?: return@withContext false
        val license = licenseUri?.let { context.loadDocumentImage(it) } ?: return@withContext false

        val payload = buildJsonObject {
            put("businessName", form.businessName)
            put("category", MockData.categoryById(form.category)?.name ?: form.category)
            put("area", MockData.areas.find { it.id == form.area }?.name ?: form.area)
            put("phone", form.phone)
            put("email", form.email)
            put("description", form.description)
            put("idType", if (form.idType == IdType.PASSPORT) "Passport" else "ID card")
            putJsonObject("documents") {
                putJsonObject("photo") {
                    put("mime", photo.mime)
                    put("dataBase64", photo.dataBase64)
                }
                putJsonObject("id") {
                    put("mime", id.mime)
                    put("dataBase64", id.dataBase64)
                }
                putJsonObject("license") {
                    put("mime", license.mime)
                    put("dataBase64", license.dataBase64)
                }
            }
        }

        val response: HttpResponse = client.post("$baseUrl/provider-applications") {
            contentType(ContentType.Application.Json)
            setBody(payload)
        }
        response.status.isSuccess()
    }

    private data class DocumentImage(val mime: String, val dataBase64: String)

    /** Downscales a picked image to a JPEG (max 1400px) encoded as base64. */
    private fun Context.loadDocumentImage(uri: Uri): DocumentImage? {
        val stream = contentResolver.openInputStream(uri) ?: return null
        val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
        BitmapFactory.decodeStream(stream, null, bounds)
        stream.close()
        if (bounds.outWidth <= 0 || bounds.outHeight <= 0) return null

        var sample = 1
        var w = bounds.outWidth
        var h = bounds.outHeight
        while (w / 2 >= 1400 || h / 2 >= 1400) {
            w /= 2
            h /= 2
            sample *= 2
        }
        val options = BitmapFactory.Options().apply { inSampleSize = sample }
        val decoded = contentResolver.openInputStream(uri)?.use { BitmapFactory.decodeStream(it, null, options) }
            ?: return null

        // Rotate according to EXIF so ID photos are not sideways.
        var bitmap = decoded
        val exifStream = contentResolver.openInputStream(uri)
        if (exifStream != null) {
            val orientation = exifStream.use {
                ExifInterface(it).getAttributeInt(ExifInterface.TAG_ORIENTATION, ExifInterface.ORIENTATION_NORMAL)
            }
            val matrix = Matrix()
            if (orientation == ExifInterface.ORIENTATION_ROTATE_90) matrix.postRotate(90f)
            else if (orientation == ExifInterface.ORIENTATION_ROTATE_180) matrix.postRotate(180f)
            else if (orientation == ExifInterface.ORIENTATION_ROTATE_270) matrix.postRotate(270f)
            if (!matrix.isIdentity) {
                bitmap = Bitmap.createBitmap(decoded, 0, 0, decoded.width, decoded.height, matrix, true)
                if (bitmap !== decoded) decoded.recycle()
            }
        }

        val scaled = if (bitmap.width > 1400 || bitmap.height > 1400) {
            val scale = 1400f / maxOf(bitmap.width, bitmap.height)
            val nw = (bitmap.width * scale).toInt().coerceAtLeast(1)
            val nh = (bitmap.height * scale).toInt().coerceAtLeast(1)
            Bitmap.createScaledBitmap(bitmap, nw, nh, true)
        } else {
            bitmap
        }

        val out = ByteArrayOutputStream()
        scaled.compress(Bitmap.CompressFormat.JPEG, 82, out)
        if (scaled !== bitmap) scaled.recycle()
        if (bitmap !== decoded) bitmap.recycle()
        decoded.recycle()
        return DocumentImage("image/jpeg", Base64.encodeToString(out.toByteArray(), Base64.NO_WRAP))
    }
}
