package com.rork.jackofalltrades.ui

import android.content.Context
import android.content.SharedPreferences
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue

/**
 * In-app language choice, kept on the device. "en" follows English;
 * changing [current] recomposes the whole app with the new locale
 * (see MainActivity, which wraps the content in a localized context).
 */
object Language {
    private const val PREFS = "app_settings"
    private const val KEY = "app_language"

    const val EN = "en"
    const val ES = "es"
    const val FR = "fr"

    /** (code, display name) pairs; names stay in their own language by design. */
    val options = listOf(
        EN to "English",
        ES to "Español",
        FR to "Français",
    )

    var current: String by mutableStateOf(EN)
        private set

    private lateinit var prefs: SharedPreferences

    fun init(context: Context) {
        prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        current = prefs.getString(KEY, EN) ?: EN
    }

    fun set(code: String) {
        current = code
        prefs.edit().putString(KEY, code).apply()
    }
}
