package com.rork.jackofalltrades.ui.screens

import android.content.Intent
import android.net.Uri
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.statusBarsPadding
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.outlined.ArrowBack
import androidx.compose.material.icons.outlined.AlternateEmail
import androidx.compose.material.icons.outlined.Language
import androidx.compose.material3.Card
import androidx.compose.material3.CardDefaults
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.navigation.NavController
import com.rork.jackofalltrades.R
import com.rork.jackofalltrades.ui.theme.Cyan
import com.rork.jackofalltrades.ui.theme.TextDark
import com.rork.jackofalltrades.ui.theme.TextMuted

@Composable
fun PrivacyScreen(navController: NavController) {
    val context = LocalContext.current
    val sections = listOf(
        R.string.data_we_collect to R.string.we_collect_your_name_email_address_phone_number_and_booking_history_service_providers_who_register_also_submit_verification_documents_photo_id_or_passport_and_business_license_or_work_permit_which_are_used_only_for_identity_verification,
        R.string.how_we_use_your_data to R.string.your_data_is_used_to_connect_you_with_local_service_providers_process_bookings_and_verify_provider_identities_we_never_sell_your_personal_information_to_third_parties,
        R.string.location_areas to R.string.the_app_shows_providers_by_the_st_maarten_areas_you_select_we_do_not_track_your_location_in_the_background,
        R.string.data_storage_offline_use to R.string.bookings_and_preferences_are_stored_on_your_device_so_the_app_works_offline_changes_made_offline_are_marked_as_pending_and_synced_when_you_reconnect,
        R.string.account_data_deletion to R.string.you_may_request_permanent_deletion_of_your_account_and_all_associated_data_at_any_time_by_emailing_us_requests_are_processed_within_30_days,
    )

    Column(
        modifier = Modifier
            .fillMaxSize()
            .background(Color(0xFFF8FAFC))
    ) {
        Row(
            verticalAlignment = Alignment.CenterVertically,
            modifier = Modifier
                .fillMaxWidth()
                .background(Color.White)
                .statusBarsPadding()
        ) {
            IconButton(onClick = { navController.popBackStack() }) {
                Icon(Icons.AutoMirrored.Outlined.ArrowBack, contentDescription = stringResource(R.string.back), tint = TextDark)
            }
            Text(stringResource(R.string.privacy_policy), fontSize = 18.sp, fontWeight = FontWeight.Bold, color = TextDark)
        }

        Column(
            modifier = Modifier
                .fillMaxSize()
                .verticalScroll(rememberScrollState())
                .padding(16.dp)
        ) {
            Text(
                stringResource(R.string.last_updated_september_2026),
                fontSize = 12.sp,
                color = TextMuted,
            )
            Spacer(Modifier.height(16.dp))
            sections.forEach { (title, body) ->
                val titleText = stringResource(title)
                val bodyText = stringResource(body)
                Card(
                    shape = RoundedCornerShape(16.dp),
                    colors = CardDefaults.cardColors(containerColor = Color.White),
                    elevation = CardDefaults.cardElevation(defaultElevation = 1.dp),
                    modifier = Modifier.fillMaxWidth(),
                ) {
                    Column(Modifier.padding(16.dp)) {
                        Text(titleText, fontSize = 16.sp, fontWeight = FontWeight.Bold, color = TextDark)
                        Spacer(Modifier.height(8.dp))
                        Text(bodyText, fontSize = 14.sp, color = TextMuted, lineHeight = 20.sp)
                    }
                }
                Spacer(Modifier.height(12.dp))
            }

            // Deletion request link
            Card(
                onClick = {
                    runCatching {
                        context.startActivity(
                            Intent(
                                Intent.ACTION_SENDTO,
                                Uri.parse("mailto:privacy@jumpstartsxm.com?subject=${Uri.encode(context.getString(R.string.account_data_deletion_request))}")
                            )
                        )
                    }.onFailure {
                        android.widget.Toast.makeText(
                            context,
                            context.getString(R.string.please_email_privacy_jumpstartsxm_com),
                            android.widget.Toast.LENGTH_LONG,
                        ).show()
                    }
                },
                shape = RoundedCornerShape(16.dp),
                colors = CardDefaults.cardColors(containerColor = Color(0xFFE0F2FE)),
                elevation = CardDefaults.cardElevation(defaultElevation = 0.dp),
                modifier = Modifier.fillMaxWidth(),
            ) {
                Row(
                    verticalAlignment = Alignment.CenterVertically,
                    modifier = Modifier.padding(16.dp)
                ) {
                    Icon(Icons.Outlined.AlternateEmail, contentDescription = null, tint = Cyan, modifier = Modifier.size(20.dp))
                    Spacer(Modifier.width(12.dp))
                    Text(
                        stringResource(R.string.request_account_data_deletion),
                        fontSize = 14.sp,
                        fontWeight = FontWeight.SemiBold,
                        color = Cyan,
                        modifier = Modifier.weight(1f),
                    )
                }
            }

            Spacer(Modifier.height(12.dp))

            // View policy online
            Card(
                onClick = {
                    runCatching {
                        context.startActivity(
                            Intent(Intent.ACTION_VIEW, Uri.parse("https://jack-of-all-trades.rork.app"))
                        )
                    }.onFailure {
                        android.widget.Toast.makeText(
                            context,
                            "jack-of-all-trades.rork.app",
                            android.widget.Toast.LENGTH_LONG,
                        ).show()
                    }
                },
                shape = RoundedCornerShape(16.dp),
                colors = CardDefaults.cardColors(containerColor = Color(0xFFE0F7FA)),
                elevation = CardDefaults.cardElevation(defaultElevation = 0.dp),
                modifier = Modifier.fillMaxWidth(),
            ) {
                Row(
                    verticalAlignment = Alignment.CenterVertically,
                    modifier = Modifier.padding(16.dp)
                ) {
                    Icon(Icons.Outlined.Language, contentDescription = null, tint = Cyan, modifier = Modifier.size(20.dp))
                    Spacer(Modifier.width(12.dp))
                    Text(
                        stringResource(R.string.view_privacy_policy_online),
                        fontSize = 14.sp,
                        fontWeight = FontWeight.SemiBold,
                        color = Cyan,
                        modifier = Modifier.weight(1f),
                    )
                }
            }

            Spacer(Modifier.height(12.dp))
            Text(
                stringResource(R.string.questions_contact_privacy_jumpstartsxm_com),
                fontSize = 13.sp,
                color = TextMuted,
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(bottom = 32.dp),
                textAlign = androidx.compose.ui.text.style.TextAlign.Center,
            )
        }
    }
}
