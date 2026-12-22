package com.rork.jackofalltrades

import android.content.res.Configuration
import android.os.Bundle
import android.os.LocaleList
import androidx.activity.ComponentActivity
import androidx.activity.compose.LocalActivityResultRegistryOwner
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.runtime.remember
import androidx.compose.ui.platform.LocalContext
import com.rork.jackofalltrades.ui.Language
import com.rork.jackofalltrades.ui.navigation.AppNavigation
import com.rork.jackofalltrades.ui.theme.AppTheme
import java.util.Locale

class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        enableEdgeToEdge()
        setContent {
            // Wrap the tree in a context using the in-app language so every
            // stringResource(...) and Toast is localized.
            val language = Language.current
            val localeContext = remember(language) {
                val config = Configuration(resources.configuration)
                config.setLocales(LocaleList(Locale.forLanguageTag(language)))
                createConfigurationContext(config)
            }
            // LocalActivityResultRegistryOwner must be provided explicitly:
            // overriding LocalContext above would otherwise break
            // rememberLauncherForActivityResult (e.g. photo picker on the
            // Become a Provider screen) and crash the app.
            CompositionLocalProvider(
                LocalContext provides localeContext,
                LocalActivityResultRegistryOwner provides this,
            ) {
                AppTheme {
                    AppNavigation()
                }
            }
        }
    }
}
