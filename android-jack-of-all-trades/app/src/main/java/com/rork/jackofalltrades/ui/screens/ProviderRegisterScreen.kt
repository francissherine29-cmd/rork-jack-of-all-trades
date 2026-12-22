package com.rork.jackofalltrades.ui.screens

import android.net.Uri
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.PickVisualMediaRequest
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ExperimentalLayoutApi
import androidx.compose.foundation.layout.FlowRow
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
import androidx.compose.material.icons.outlined.Badge
import androidx.compose.material.icons.outlined.CheckCircle
import androidx.compose.material.icons.outlined.CloudUpload
import androidx.compose.material.icons.outlined.Face
import androidx.compose.material.icons.outlined.Work
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.Button
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.Card
import androidx.compose.material3.CardDefaults
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.LinearProgressIndicator
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.setValue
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
import com.rork.jackofalltrades.data.IdType
import com.rork.jackofalltrades.data.MockData
import com.rork.jackofalltrades.data.ProviderApplication
import com.rork.jackofalltrades.data.ApplicationUploader
import com.rork.jackofalltrades.data.ProviderStore
import kotlinx.coroutines.launch
import com.rork.jackofalltrades.ui.categoryName
import com.rork.jackofalltrades.ui.parseHex
import com.rork.jackofalltrades.ui.theme.Cyan
import com.rork.jackofalltrades.ui.theme.TextDark
import com.rork.jackofalltrades.ui.theme.TextMuted

private const val SIGNUP_FEE_USD = 25

@OptIn(ExperimentalLayoutApi::class)
@Composable
fun ProviderRegisterScreen(navController: NavController) {
    var step by remember { mutableStateOf(1) }
    var form by remember { mutableStateOf(ProviderApplication()) }
    var showSuccess by remember { mutableStateOf(false) }
    var showSendError by remember { mutableStateOf(false) }
    var submitting by remember { mutableStateOf(false) }
    var photoUri by remember { mutableStateOf<Uri?>(null) }
    var idUri by remember { mutableStateOf<Uri?>(null) }
    var licenseUri by remember { mutableStateOf<Uri?>(null) }
    val context = LocalContext.current
    val scope = rememberCoroutineScope()

    val pickPhoto = rememberLauncherForActivityResult(ActivityResultContracts.PickVisualMedia()) { uri ->
        if (uri != null) {
            photoUri = uri
            form = form.copy(photoAttached = true)
        }
    }
    val pickId = rememberLauncherForActivityResult(ActivityResultContracts.PickVisualMedia()) { uri ->
        if (uri != null) {
            idUri = uri
            form = form.copy(idAttached = true)
        }
    }
    val pickLicense = rememberLauncherForActivityResult(ActivityResultContracts.PickVisualMedia()) { uri ->
        if (uri != null) {
            licenseUri = uri
            form = form.copy(licenseAttached = true)
        }
    }

    val canContinue = when (step) {
        1 -> form.businessName.isNotBlank() && form.category.isNotBlank() && form.area.isNotBlank() &&
            form.phone.isNotBlank() && form.email.contains("@")
        2 -> form.photoAttached && form.idAttached && form.licenseAttached
        3 -> form.cardName.isNotBlank() && form.cardNumber.filter { it.isDigit() }.length >= 15 &&
            form.expiry.length == 5 && form.cvc.length >= 3
        else -> true
    }

    Column(
        modifier = Modifier
            .fillMaxSize()
            .background(Color(0xFFF8FAFC))
    ) {
        // Header
        Row(
            verticalAlignment = Alignment.CenterVertically,
            modifier = Modifier
                .fillMaxWidth()
                .background(Cyan)
                .statusBarsPadding()
        ) {
            IconButton(onClick = {
                if (step > 1) step-- else navController.popBackStack()
            }) {
                Icon(Icons.AutoMirrored.Outlined.ArrowBack, contentDescription = "Back", tint = Color.White)
            }
            Text(
                stringResource(R.string.become_a_provider),
                fontSize = 18.sp,
                fontWeight = FontWeight.Bold,
                color = Color.White,
                modifier = Modifier.weight(1f),
            )
            Text(
                stringResource(R.string.step_arg_d_of_4, step),
                fontSize = 13.sp,
                color = Color.White.copy(alpha = 0.85f),
                modifier = Modifier.padding(end = 16.dp),
            )
        }
        LinearProgressIndicator(
            progress = { step / 4f },
            modifier = Modifier.fillMaxWidth(),
            color = Color.White,
            trackColor = Cyan.copy(alpha = 0.4f),
        )

        Column(
            modifier = Modifier
                .fillMaxSize()
                .verticalScroll(rememberScrollState())
                .padding(16.dp)
        ) {
            when (step) {
                1 -> BusinessInfoStep(form) { form = it }
                2 -> DocumentsStep(
                    form = form,
                    onPickPhoto = { pickPhoto.launch(PickVisualMediaRequest(ActivityResultContracts.PickVisualMedia.ImageOnly)) },
                    onPickId = { pickId.launch(PickVisualMediaRequest(ActivityResultContracts.PickVisualMedia.ImageOnly)) },
                    onPickLicense = { pickLicense.launch(PickVisualMediaRequest(ActivityResultContracts.PickVisualMedia.ImageOnly)) },
                    onIdTypeChange = { form = form.copy(idType = it) },
                )
                3 -> PaymentStep(form) { form = it }
                4 -> FeeStep()
            }

            Spacer(Modifier.height(24.dp))

            Button(
                onClick = {
                    if (step < 4) {
                        step++
                    } else {
                        val submittedForm = form
                        submitting = true
                        scope.launch {
                            val sent = runCatching {
                                ApplicationUploader.send(context, submittedForm, photoUri, idUri, licenseUri)
                            }.getOrDefault(false)
                            submitting = false
                            if (sent) {
                                ProviderStore.submit(submittedForm)
                                showSuccess = true
                            } else {
                                showSendError = true
                            }
                        }
                    }
                },
                enabled = canContinue && !submitting,
                shape = RoundedCornerShape(12.dp),
                colors = ButtonDefaults.buttonColors(containerColor = Cyan),
                modifier = Modifier
                    .fillMaxWidth()
                    .height(52.dp),
            ) {
                if (submitting) {
                    CircularProgressIndicator(color = Color.White, modifier = Modifier.size(22.dp))
                } else {
                    Text(
                        if (step < 4) stringResource(R.string.continue_)
                        else stringResource(R.string.pay_arg_d_submit, SIGNUP_FEE_USD),
                        fontSize = 16.sp,
                        fontWeight = FontWeight.Bold,
                    )
                }
            }
            Spacer(Modifier.height(32.dp))
        }
    }

    if (showSendError) {
        AlertDialog(
            onDismissRequest = { showSendError = false },
            text = {
                Text(stringResource(R.string.couldn_t_send_your_application_please_check_your_connection_and_try_again))
            },
            confirmButton = {
                TextButton(onClick = { showSendError = false }) {
                    Text(stringResource(R.string.done), color = Cyan, fontWeight = FontWeight.Bold)
                }
            },
        )
    }

    if (showSuccess) {
        AlertDialog(
            onDismissRequest = {},
            title = { Text(stringResource(R.string.application_submitted), fontWeight = FontWeight.Bold) },
            text = {
                Text(
                    stringResource(
                        R.string.thanks_for_applying_your_application_and_arg_d_signup_fee_have_been_received_we_ll_review_your_verification_documents_and_notify_you_once_approved,
                        SIGNUP_FEE_USD,
                    )
                )
            },
            confirmButton = {
                TextButton(onClick = {
                    showSuccess = false
                    navController.popBackStack()
                }) {
                    Text(stringResource(R.string.done), color = Cyan, fontWeight = FontWeight.Bold)
                }
            },
        )
    }
}

@Composable
private fun StepCard(title: String, content: @Composable () -> Unit) {
    Card(
        shape = RoundedCornerShape(16.dp),
        colors = CardDefaults.cardColors(containerColor = Color.White),
        elevation = CardDefaults.cardElevation(defaultElevation = 1.dp),
        modifier = Modifier.fillMaxWidth(),
    ) {
        Column(Modifier.padding(16.dp)) {
            Text(title, fontSize = 16.sp, fontWeight = FontWeight.Bold, color = TextDark)
            Spacer(Modifier.height(16.dp))
            content()
        }
    }
}

@OptIn(ExperimentalLayoutApi::class)
@Composable
private fun BusinessInfoStep(form: ProviderApplication, onChange: (ProviderApplication) -> Unit) {
    StepCard(title = stringResource(R.string.business_information)) {
        Column(verticalArrangement = Arrangement.spacedBy(12.dp)) {
            // Fee badge so providers know upfront
            Row(
                verticalAlignment = Alignment.CenterVertically,
                modifier = Modifier
                    .fillMaxWidth()
                    .background(Color(0xFFFEF3C7), RoundedCornerShape(10.dp))
                    .padding(12.dp)
            ) {
                Text(
                    stringResource(R.string.annual_arg_d_usd_signup_fee_required_at_the_end_of_this_application, SIGNUP_FEE_USD),
                    fontSize = 13.sp,
                    fontWeight = FontWeight.Medium,
                    color = Color(0xFF92400E),
                )
            }

            OutlinedTextField(
                value = form.businessName,
                onValueChange = { onChange(form.copy(businessName = it)) },
                label = { Text(stringResource(R.string.business_name)) },
                singleLine = true,
                modifier = Modifier.fillMaxWidth(),
            )
            Text(stringResource(R.string.service_category), fontSize = 14.sp, fontWeight = FontWeight.SemiBold, color = TextDark)
            FlowRow(horizontalArrangement = Arrangement.spacedBy(8.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                MockData.categories.forEach { category ->
                    SelectableChip(
                        label = categoryName(category.id),
                        selected = form.category == category.id,
                        selectedColor = parseHex(category.color),
                    ) { onChange(form.copy(category = category.id)) }
                }
            }
            Text(stringResource(R.string.primary_area), fontSize = 14.sp, fontWeight = FontWeight.SemiBold, color = TextDark)
            FlowRow(horizontalArrangement = Arrangement.spacedBy(8.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                MockData.areas.forEach { area ->
                    SelectableChip(
                        label = area.name,
                        selected = form.area == area.id,
                        selectedColor = Cyan,
                    ) { onChange(form.copy(area = area.id)) }
                }
            }
            OutlinedTextField(
                value = form.phone,
                onValueChange = { onChange(form.copy(phone = it)) },
                label = { Text(stringResource(R.string.phone_number)) },
                singleLine = true,
                modifier = Modifier.fillMaxWidth(),
            )
            OutlinedTextField(
                value = form.email,
                onValueChange = { onChange(form.copy(email = it)) },
                label = { Text(stringResource(R.string.email_address)) },
                singleLine = true,
                modifier = Modifier.fillMaxWidth(),
            )
            OutlinedTextField(
                value = form.description,
                onValueChange = { onChange(form.copy(description = it)) },
                label = { Text(stringResource(R.string.describe_your_services)) },
                minLines = 3,
                modifier = Modifier.fillMaxWidth(),
            )
        }
    }
}

@Composable
private fun DocumentsStep(
    form: ProviderApplication,
    onPickPhoto: () -> Unit,
    onPickId: () -> Unit,
    onPickLicense: () -> Unit,
    onIdTypeChange: (IdType) -> Unit,
) {
    StepCard(title = stringResource(R.string.verify_your_identity)) {
        Column(verticalArrangement = Arrangement.spacedBy(12.dp)) {
            Text(
                stringResource(R.string.upload_clear_photos_of_each_document_applications_are_reviewed_within_2_business_days),
                fontSize = 13.sp,
                color = TextMuted,
            )
            DocumentSlot(
                icon = Icons.Outlined.Face,
                label = stringResource(R.string.profile_photo),
                attached = form.photoAttached,
                onClick = onPickPhoto,
            )
            Text(stringResource(R.string.id_type), fontSize = 14.sp, fontWeight = FontWeight.SemiBold, color = TextDark)
            Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                SelectableChip(
                    label = stringResource(R.string.id_card),
                    selected = form.idType == IdType.ID_CARD,
                    selectedColor = Cyan,
                    modifier = Modifier.weight(1f),
                ) { onIdTypeChange(IdType.ID_CARD) }
                SelectableChip(
                    label = stringResource(R.string.passport),
                    selected = form.idType == IdType.PASSPORT,
                    selectedColor = Cyan,
                    modifier = Modifier.weight(1f),
                ) { onIdTypeChange(IdType.PASSPORT) }
            }
            DocumentSlot(
                icon = Icons.Outlined.Badge,
                label = if (form.idType == IdType.ID_CARD) stringResource(R.string.id_card_2) else stringResource(R.string.passport),
                attached = form.idAttached,
                onClick = onPickId,
            )
            DocumentSlot(
                icon = Icons.Outlined.Work,
                label = stringResource(R.string.business_license_work_permit),
                attached = form.licenseAttached,
                onClick = onPickLicense,
            )
        }
    }
}

@Composable
private fun DocumentSlot(icon: androidx.compose.ui.graphics.vector.ImageVector, label: String, attached: Boolean, onClick: () -> Unit) {
    Row(
        verticalAlignment = Alignment.CenterVertically,
        modifier = Modifier
            .fillMaxWidth()
            .background(
                if (attached) Color(0xFFF0FDF4) else Color(0xFFF8FAFC),
                RoundedCornerShape(12.dp),
            )
            .border(
                1.dp,
                if (attached) Color(0xFF22C55E) else Color(0xFFE2E8F0),
                RoundedCornerShape(12.dp),
            )
            .clickable(onClick = onClick)
            .padding(14.dp)
    ) {
        Icon(
            if (attached) Icons.Outlined.CheckCircle else icon,
            contentDescription = null,
            tint = if (attached) Color(0xFF22C55E) else Cyan,
            modifier = Modifier.size(24.dp),
        )
        Spacer(Modifier.width(12.dp))
        Text(
            if (attached) stringResource(R.string.arg_s_attached, label) else label,
            fontSize = 14.sp,
            fontWeight = FontWeight.Medium,
            color = if (attached) Color(0xFF15803D) else TextDark,
            modifier = Modifier.weight(1f),
        )
        if (!attached) {
            Icon(Icons.Outlined.CloudUpload, contentDescription = null, tint = TextMuted, modifier = Modifier.size(20.dp))
        }
    }
}

@Composable
private fun PaymentStep(form: ProviderApplication, onChange: (ProviderApplication) -> Unit) {
    StepCard(title = stringResource(R.string.payment_method)) {
        Column(verticalArrangement = Arrangement.spacedBy(12.dp)) {
            Text(
                stringResource(R.string.your_card_will_be_charged_the_arg_d_signup_fee_when_you_submit_your_application, SIGNUP_FEE_USD),
                fontSize = 13.sp,
                color = TextMuted,
            )
            OutlinedTextField(
                value = form.cardName,
                onValueChange = { onChange(form.copy(cardName = it)) },
                label = { Text(stringResource(R.string.cardholder_name)) },
                singleLine = true,
                modifier = Modifier.fillMaxWidth(),
            )
            OutlinedTextField(
                value = form.cardNumber,
                onValueChange = { onChange(form.copy(cardNumber = it)) },
                label = { Text(stringResource(R.string.card_number)) },
                singleLine = true,
                modifier = Modifier.fillMaxWidth(),
            )
            Row(horizontalArrangement = Arrangement.spacedBy(12.dp)) {
                OutlinedTextField(
                    value = form.expiry,
                    onValueChange = { onChange(form.copy(expiry = it)) },
                    label = { Text("MM/YY") },
                    singleLine = true,
                    modifier = Modifier.weight(1f),
                )
                OutlinedTextField(
                    value = form.cvc,
                    onValueChange = { onChange(form.copy(cvc = it)) },
                    label = { Text("CVC") },
                    singleLine = true,
                    modifier = Modifier.weight(1f),
                )
            }
        }
    }
}

@Composable
private fun FeeStep() {
    Card(
        shape = RoundedCornerShape(16.dp),
        colors = CardDefaults.cardColors(containerColor = Color.White),
        elevation = CardDefaults.cardElevation(defaultElevation = 1.dp),
        modifier = Modifier.fillMaxWidth(),
    ) {
        Column(
            horizontalAlignment = Alignment.CenterHorizontally,
            modifier = Modifier
                .fillMaxWidth()
                .padding(24.dp)
        ) {
            Text(
                "$$SIGNUP_FEE_USD",
                fontSize = 48.sp,
                fontWeight = FontWeight.ExtraBold,
                color = Cyan,
            )
            Text(
                stringResource(R.string.annual_provider_signup_fee),
                fontSize = 16.sp,
                fontWeight = FontWeight.Bold,
                color = TextDark,
            )
            Spacer(Modifier.height(12.dp))
            Text(
                stringResource(R.string.this_fee_keeps_the_marketplace_trusted_and_verified_it_covers_identity_checks_document_review_and_your_listing_for_one_full_year_you_ll_be_charged_when_you_tap_pay_submit_below),
                fontSize = 14.sp,
                color = TextMuted,
                lineHeight = 20.sp,
            )
        }
    }
}

@Composable
private fun SelectableChip(
    label: String,
    selected: Boolean,
    selectedColor: Color,
    modifier: Modifier = Modifier,
    onClick: () -> Unit,
) {
    val bg = if (selected) selectedColor else Color(0xFFF1F5F9)
    val border = if (selected) selectedColor else Color(0xFFE2E8F0)
    Box(
        contentAlignment = Alignment.Center,
        modifier = modifier
            .background(bg, RoundedCornerShape(20.dp))
            .border(1.dp, border, RoundedCornerShape(20.dp))
            .clickable(onClick = onClick)
            .padding(horizontal = 14.dp, vertical = 8.dp)
    ) {
        Text(
            label,
            fontSize = 13.sp,
            fontWeight = FontWeight.Medium,
            color = if (selected) Color.White else TextMuted,
        )
    }
}
