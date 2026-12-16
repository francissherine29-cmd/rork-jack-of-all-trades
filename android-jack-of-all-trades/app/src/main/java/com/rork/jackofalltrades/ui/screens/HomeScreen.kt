package com.rork.jackofalltrades.ui.screens

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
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
import androidx.compose.foundation.lazy.LazyRow
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.foundation.text.BasicTextField
import androidx.compose.foundation.text.KeyboardActions
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.material.icons.automirrored.outlined.KeyboardArrowRight
import androidx.compose.material.icons.outlined.Close
import androidx.compose.material.icons.outlined.Schedule
import androidx.compose.material.icons.outlined.SearchOff
import androidx.compose.material.icons.outlined.Search
import androidx.compose.material.icons.outlined.Star
import androidx.compose.material.icons.outlined.WifiOff
import androidx.compose.material.icons.outlined.Place
import androidx.compose.material3.Card
import androidx.compose.material3.CardDefaults
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.SolidColor
import androidx.compose.ui.platform.LocalFocusManager
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.input.ImeAction
import androidx.compose.ui.text.input.KeyboardCapitalization
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import androidx.navigation.NavController
import com.rork.jackofalltrades.R
import com.rork.jackofalltrades.data.MockData
import com.rork.jackofalltrades.network.NetworkMonitor
import com.rork.jackofalltrades.ui.arrivalTimeName
import com.rork.jackofalltrades.ui.categoryDescription
import com.rork.jackofalltrades.ui.categoryName
import com.rork.jackofalltrades.ui.iconFor
import com.rork.jackofalltrades.ui.navigation.Routes
import com.rork.jackofalltrades.ui.parseHex
import com.rork.jackofalltrades.ui.theme.AccentAmber
import com.rork.jackofalltrades.ui.theme.Cyan
import com.rork.jackofalltrades.ui.theme.DangerRed
import com.rork.jackofalltrades.ui.theme.TextDark
import com.rork.jackofalltrades.ui.theme.TextMuted

/** Hero search chips: localized label -> term typed into the search index. */
private val searchSuggestions = listOf(
    R.string.massage to "Massage",
    R.string.plumber to "Plumber",
    R.string.taxi to "Taxi",
    R.string.nails to "Nails",
    R.string.mechanic to "Mechanic",
    R.string.cleaning to "Cleaning",
)

@Composable
fun HomeScreen(navController: NavController) {
    val isOnline by NetworkMonitor.isOnline.collectAsStateWithLifecycle()
    var selectedArea by remember { mutableStateOf("") }
    var selectedTime by remember { mutableStateOf("") }
    var query by remember { mutableStateOf("") }

    Column(
        modifier = Modifier
            .fillMaxSize()
            .background(MaterialTheme.colorScheme.background)
            .verticalScroll(rememberScrollState())
    ) {
        HeroSection(isOnline = isOnline, query = query, onQueryChange = { query = it })

        if (query.isNotBlank()) {
            SearchResults(
                query = query,
                navController = navController,
                onSuggestion = { query = it },
            )
            Spacer(Modifier.height(24.dp))
            return@Column
        }

        FiltersSection(
            selectedArea = selectedArea,
            onAreaSelected = { selectedArea = it },
            selectedTime = selectedTime,
            onTimeSelected = { selectedTime = it },
        )

        CategoriesSection(
            selectedArea = selectedArea,
            selectedTime = selectedTime,
            navController = navController,
        )

        TopRatedSection(navController = navController)

        Spacer(Modifier.height(24.dp))
    }
}

@Composable
private fun HeroSection(isOnline: Boolean, query: String, onQueryChange: (String) -> Unit) {
    val focusManager = LocalFocusManager.current
    Column(
        modifier = Modifier
            .fillMaxWidth()
            .background(Cyan)
            .statusBarsPadding()
            .padding(horizontal = 20.dp, vertical = 24.dp)
    ) {
        Row(verticalAlignment = Alignment.CenterVertically) {
            Text(
                text = "Jack of all Trades",
                color = Color.White,
                fontSize = 28.sp,
                fontWeight = FontWeight.ExtraBold,
                modifier = Modifier.weight(1f),
            )
            if (!isOnline) {
                Row(
                    verticalAlignment = Alignment.CenterVertically,
                    modifier = Modifier
                        .background(DangerRed.copy(alpha = 0.85f), RoundedCornerShape(12.dp))
                        .padding(horizontal = 10.dp, vertical = 4.dp)
                ) {
                    Icon(
                        Icons.Outlined.WifiOff,
                        contentDescription = "Offline",
                        tint = Color.White,
                        modifier = Modifier.size(12.dp),
                    )
                    Spacer(Modifier.width(4.dp))
                    Text(stringResource(R.string.offline), color = Color.White, fontSize = 11.sp, fontWeight = FontWeight.SemiBold)
                }
            }
        }
        Spacer(Modifier.height(4.dp))
        Text(
            text = if (isOnline) stringResource(R.string.your_one_stop_app_for_every_service_in_st_maarten)
            else stringResource(R.string.browsing_cached_data_some_features_limited),
            color = Color.White.copy(alpha = 0.85f),
            fontSize = 15.sp,
            fontWeight = FontWeight.Medium,
        )
        Spacer(Modifier.height(20.dp))
        Row(
            verticalAlignment = Alignment.CenterVertically,
            modifier = Modifier
                .fillMaxWidth()
                .background(Color.White, RoundedCornerShape(12.dp))
                .padding(horizontal = 16.dp, vertical = 14.dp)
        ) {
            Icon(Icons.Outlined.Search, contentDescription = null, tint = TextMuted, modifier = Modifier.size(20.dp))
            Spacer(Modifier.width(12.dp))
            BasicTextField(
                value = query,
                onValueChange = onQueryChange,
                singleLine = true,
                textStyle = TextStyle(color = TextDark, fontSize = 15.sp, fontWeight = FontWeight.Medium),
                cursorBrush = SolidColor(Cyan),
                keyboardOptions = KeyboardOptions(
                    imeAction = ImeAction.Search,
                    capitalization = KeyboardCapitalization.None,
                ),
                keyboardActions = KeyboardActions(onSearch = { focusManager.clearFocus() }),
                modifier = Modifier.weight(1f),
                decorationBox = { inner ->
                    Box {
                        if (query.isEmpty()) {
                            Text(
                                stringResource(R.string.what_service_do_you_need),
                                color = Color(0xFF94A3B8),
                                fontSize = 15.sp,
                                fontWeight = FontWeight.Medium,
                            )
                        }
                        inner()
                    }
                },
            )
            if (query.isNotEmpty()) {
                Icon(
                    Icons.Outlined.Close,
                    contentDescription = stringResource(R.string.clear_search),
                    tint = TextMuted,
                    modifier = Modifier
                        .size(20.dp)
                        .clickable {
                            onQueryChange("")
                            focusManager.clearFocus()
                        },
                )
            }
        }
        if (query.isEmpty()) {
            Spacer(Modifier.height(12.dp))
            LazyRow {
                items(searchSuggestions) { (labelRes, term) ->
                    Box(
                        modifier = Modifier
                            .padding(end = 8.dp)
                            .background(Color.White.copy(alpha = 0.18f), RoundedCornerShape(16.dp))
                            .clickable { onQueryChange(term) }
                            .padding(horizontal = 12.dp, vertical = 6.dp)
                    ) {
                        Text(stringResource(labelRes), color = Color.White, fontSize = 13.sp, fontWeight = FontWeight.SemiBold)
                    }
                }
            }
        }
    }
}

@Composable
private fun FiltersSection(
    selectedArea: String,
    onAreaSelected: (String) -> Unit,
    selectedTime: String,
    onTimeSelected: (String) -> Unit,
) {
    Column(
        modifier = Modifier
            .fillMaxWidth()
            .background(Color.White)
            .padding(vertical = 16.dp)
    ) {
        Row(
            verticalAlignment = Alignment.CenterVertically,
            modifier = Modifier.padding(horizontal = 16.dp)
        ) {
            Icon(Icons.Outlined.Place, contentDescription = null, tint = Cyan, modifier = Modifier.size(18.dp))
            Spacer(Modifier.width(8.dp))
            Text(stringResource(R.string.select_area), fontSize = 14.sp, fontWeight = FontWeight.SemiBold, color = TextDark)
        }
        Spacer(Modifier.height(10.dp))
        LazyRow(contentPadding = androidx.compose.foundation.layout.PaddingValues(horizontal = 16.dp)) {
            item { FilterChip(label = stringResource(R.string.all_areas), selected = selectedArea.isEmpty(), activeColor = Cyan) { onAreaSelected("") } }
            items(MockData.areas) { area ->
                FilterChip(label = area.name, selected = selectedArea == area.id, activeColor = Cyan) {
                    onAreaSelected(area.id)
                }
            }
        }
        Spacer(Modifier.height(16.dp))
        Row(
            verticalAlignment = Alignment.CenterVertically,
            modifier = Modifier.padding(horizontal = 16.dp)
        ) {
            Icon(Icons.Outlined.Schedule, contentDescription = null, tint = Cyan, modifier = Modifier.size(18.dp))
            Spacer(Modifier.width(8.dp))
            Text(stringResource(R.string.when_do_you_need_it), fontSize = 14.sp, fontWeight = FontWeight.SemiBold, color = TextDark)
        }
        Spacer(Modifier.height(10.dp))
        LazyRow(contentPadding = androidx.compose.foundation.layout.PaddingValues(horizontal = 16.dp)) {
            item { FilterChip(label = stringResource(R.string.anytime), selected = selectedTime.isEmpty(), activeColor = Cyan) { onTimeSelected("") } }
            items(MockData.arrivalTimes) { time ->
                FilterChip(label = arrivalTimeName(time.id), selected = selectedTime == time.id, activeColor = Cyan) {
                    onTimeSelected(time.id)
                }
            }
        }
    }
}

@Composable
private fun FilterChip(label: String, selected: Boolean, activeColor: Color, onClick: () -> Unit) {
    val bg = if (selected) activeColor else Color(0xFFF1F5F9)
    val border = if (selected) activeColor else Color(0xFFE2E8F0)
    Box(
        modifier = Modifier
            .padding(end = 8.dp)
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

@Composable
private fun CategoriesSection(
    selectedArea: String,
    selectedTime: String,
    navController: NavController,
) {
    Column(modifier = Modifier.padding(16.dp)) {
        SectionHeader(
            title = stringResource(R.string.browse_services),
            action = stringResource(R.string.see_all),
            onAction = { navController.navigate(Routes.ALL_SERVICES) },
        )
        Spacer(Modifier.height(12.dp))
        MockData.categories.take(6).chunked(2).forEach { rowCategories ->
            Row(
                horizontalArrangement = Arrangement.spacedBy(12.dp),
                modifier = Modifier.fillMaxWidth()
            ) {
                rowCategories.forEach { category ->
                    ServiceCategoryCard(category = category, modifier = Modifier.weight(1f)) {
                        navController.navigate(Routes.category(category.id))
                    }
                }
                if (rowCategories.size == 1) Spacer(Modifier.weight(1f))
            }
            Spacer(Modifier.height(12.dp))
        }
    }
}

@Composable
private fun TopRatedSection(navController: NavController) {
    val featured = MockData.providers.filter { it.rating >= 4.8 }.take(3)
    Column {
        SectionHeader(title = stringResource(R.string.top_rated), action = stringResource(R.string.view_all), modifier = Modifier.padding(horizontal = 16.dp))
        Spacer(Modifier.height(12.dp))
        LazyRow(contentPadding = androidx.compose.foundation.layout.PaddingValues(horizontal = 16.dp)) {
            items(featured, key = { it.id }) { provider ->
                Card(
                    onClick = { navController.navigate(Routes.provider(provider.id)) },
                    shape = RoundedCornerShape(16.dp),
                    colors = CardDefaults.cardColors(containerColor = Color.White),
                    border = androidx.compose.foundation.BorderStroke(1.dp, Color(0xFFF1F5F9)),
                    elevation = CardDefaults.cardElevation(defaultElevation = 1.dp),
                    modifier = Modifier
                        .width(170.dp)
                        .padding(end = 12.dp),
                ) {
                    Column(modifier = Modifier.padding(12.dp)) {
                        Box(
                            contentAlignment = Alignment.Center,
                            modifier = Modifier
                                .fillMaxWidth()
                                .height(80.dp)
                                .background(Color(0xFFE0F2FE), RoundedCornerShape(12.dp))
                        ) {
                            Text(provider.name.first().toString(), fontSize = 32.sp, fontWeight = FontWeight.Bold, color = Cyan)
                        }
                        Spacer(Modifier.height(12.dp))
                        Text(provider.name, fontSize = 14.sp, fontWeight = FontWeight.Bold, color = TextDark, maxLines = 1, overflow = TextOverflow.Ellipsis)
                        Spacer(Modifier.height(4.dp))
                        Row(verticalAlignment = Alignment.CenterVertically) {
                            Icon(Icons.Outlined.Star, contentDescription = null, tint = AccentAmber, modifier = Modifier.size(14.dp))
                            Spacer(Modifier.width(4.dp))
                            Text("${provider.rating}", fontSize = 13.sp, fontWeight = FontWeight.SemiBold, color = TextDark)
                            Spacer(Modifier.width(4.dp))
                            Text(stringResource(R.string.arg_d_reviews, provider.reviews), fontSize = 12.sp, color = TextMuted)
                        }
                        Spacer(Modifier.height(4.dp))
                        Text(provider.priceRange, fontSize = 13.sp, fontWeight = FontWeight.SemiBold, color = Cyan)
                        if (provider.isAvailable) {
                            Spacer(Modifier.height(8.dp))
                            Text(
                                stringResource(R.string.available_arg_s, provider.eta.orEmpty()),
                                fontSize = 11.sp,
                                fontWeight = FontWeight.Medium,
                                color = Cyan,
                            )
                        }
                    }
                }
            }
        }
    }
}

@Composable
private fun SearchResults(    query: String,
    navController: NavController,
    onSuggestion: (String) -> Unit,
) {
    val categories = MockData.searchCategories(query)
    val providers = MockData.searchProviders(query)

    Column(modifier = Modifier.padding(16.dp)) {
        if (categories.isEmpty() && providers.isEmpty()) {
            Column(
                horizontalAlignment = Alignment.CenterHorizontally,
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(vertical = 40.dp)
            ) {
                Icon(Icons.Outlined.SearchOff, contentDescription = null, tint = TextMuted, modifier = Modifier.size(40.dp))
                Spacer(Modifier.height(12.dp))
                Text(stringResource(R.string.no_results_for_arg_s, query), fontSize = 16.sp, fontWeight = FontWeight.Bold, color = TextDark)
                Spacer(Modifier.height(4.dp))
                Text(stringResource(R.string.try_a_simpler_word_like), fontSize = 14.sp, color = TextMuted)
                Spacer(Modifier.height(12.dp))
                Row {
                    searchSuggestions.take(3).forEach { (labelRes, term) ->
                        FilterChip(label = stringResource(labelRes), selected = false, activeColor = Cyan) { onSuggestion(term) }
                    }
                }
            }
            return@Column
        }

        if (categories.isNotEmpty()) {
            Text(stringResource(R.string.services), fontSize = 18.sp, fontWeight = FontWeight.Bold, color = TextDark)
            Spacer(Modifier.height(10.dp))
            categories.forEach { category ->
                ResultRow(
                    iconKey = category.icon,
                    color = category.color,
                    bgLight = category.bgLight,
                    title = categoryName(category.id),
                    subtitle = categoryDescription(category.id),
                ) { navController.navigate(Routes.category(category.id)) }
            }
            Spacer(Modifier.height(12.dp))
        }

        if (providers.isNotEmpty()) {
            Text(stringResource(R.string.providers), fontSize = 18.sp, fontWeight = FontWeight.Bold, color = TextDark)
            Spacer(Modifier.height(10.dp))
            providers.forEach { provider ->
                val category = MockData.categoryById(provider.category)
                ResultRow(
                    iconKey = category?.icon ?: "home",
                    color = category?.color ?: "#0891B2",
                    bgLight = category?.bgLight ?: "#E0F2FE",
                    title = provider.name,
                    subtitle = "${categoryName(provider.category)} • ★ ${provider.rating} • ${provider.priceRange}",
                ) { navController.navigate(Routes.provider(provider.id)) }
            }
        }
    }
}

@Composable
private fun ResultRow(
    iconKey: String,
    color: String,
    bgLight: String,
    title: String,
    subtitle: String,
    onClick: () -> Unit,
) {
    Card(
        onClick = onClick,
        shape = RoundedCornerShape(14.dp),
        colors = CardDefaults.cardColors(containerColor = Color.White),
        border = androidx.compose.foundation.BorderStroke(1.dp, Color(0xFFF1F5F9)),
        modifier = Modifier
            .fillMaxWidth()
            .padding(bottom = 8.dp),
    ) {
        Row(verticalAlignment = Alignment.CenterVertically, modifier = Modifier.padding(12.dp)) {
            Box(
                contentAlignment = Alignment.Center,
                modifier = Modifier
                    .size(40.dp)
                    .background(parseHex(bgLight), RoundedCornerShape(10.dp))
            ) {
                Icon(iconFor(iconKey), contentDescription = null, tint = parseHex(color), modifier = Modifier.size(20.dp))
            }
            Spacer(Modifier.width(12.dp))
            Column(Modifier.weight(1f)) {
                Text(title, fontSize = 15.sp, fontWeight = FontWeight.Bold, color = TextDark, maxLines = 1, overflow = TextOverflow.Ellipsis)
                Text(subtitle, fontSize = 12.sp, color = TextMuted, maxLines = 1, overflow = TextOverflow.Ellipsis)
            }
            Icon(Icons.AutoMirrored.Outlined.KeyboardArrowRight, contentDescription = null, tint = TextMuted)
        }
    }
}

@Composable
private fun SectionHeader(title: String, action: String, modifier: Modifier = Modifier, onAction: (() -> Unit)? = null) {
    Row(
        verticalAlignment = Alignment.CenterVertically,
        modifier = modifier.fillMaxWidth()
    ) {
        Text(title, fontSize = 18.sp, fontWeight = FontWeight.Bold, color = TextDark, modifier = Modifier.weight(1f))
        Text(
            action,
            fontSize = 14.sp,
            fontWeight = FontWeight.SemiBold,
            color = Cyan,
            modifier = Modifier.clickable(enabled = onAction != null) { onAction?.invoke() },
        )
    }
}

/** Tappable service-category tile shared by the home grid and the All Services screen. */
@Composable
internal fun ServiceCategoryCard(
    category: com.rork.jackofalltrades.data.ServiceCategory,
    modifier: Modifier = Modifier,
    onClick: () -> Unit,
) {
    Card(
        onClick = onClick,
        shape = RoundedCornerShape(16.dp),
        colors = CardDefaults.cardColors(containerColor = Color.White),
        border = androidx.compose.foundation.BorderStroke(1.dp, Color(0xFFF1F5F9)),
        elevation = CardDefaults.cardElevation(defaultElevation = 1.dp),
        modifier = modifier,
    ) {
        Column(modifier = Modifier.padding(16.dp)) {
            Box(
                contentAlignment = Alignment.Center,
                modifier = Modifier
                    .size(48.dp)
                    .background(parseHex(category.bgLight), RoundedCornerShape(12.dp))
            ) {
                Icon(
                    iconFor(category.icon),
                    contentDescription = categoryName(category.id),
                    tint = parseHex(category.color),
                    modifier = Modifier.size(24.dp),
                )
            }
            Spacer(Modifier.height(12.dp))
            Text(categoryName(category.id), fontSize = 15.sp, fontWeight = FontWeight.Bold, color = TextDark)
            Spacer(Modifier.height(4.dp))
            Text(
                categoryDescription(category.id),
                fontSize = 12.sp,
                color = TextMuted,
                maxLines = 1,
                overflow = TextOverflow.Ellipsis,
            )
        }
    }
}
