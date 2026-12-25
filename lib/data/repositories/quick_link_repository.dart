// Dart imports:
import 'dart:convert';

// Project imports:
import 'package:notredame/data/models/quick_link.dart';
import 'package:notredame/data/models/quick_link_icons.dart';
import 'package:notredame/data/models/quick_link_remote_data.dart';
import 'package:notredame/data/repositories/settings_repository.dart';
import 'package:notredame/data/services/analytics_service.dart';
import 'package:notredame/data/services/cache_service.dart';
import 'package:notredame/data/services/remote_config_service.dart';
import 'package:notredame/locator.dart';

/// Result of merging the available links with what the user customized.
class UserQuickLinks {
  final List<QuickLink> visible;
  final List<QuickLink> hidden;

  const UserQuickLinks({required this.visible, required this.hidden});
}

class QuickLinkRepository {
  static const String tag = "QuickLinkRepository";

  final CacheService _cacheManager = locator<CacheService>();
  final RemoteConfigService _remoteConfigService = locator<RemoteConfigService>();
  final AnalyticsService _analyticsService = locator<AnalyticsService>();
  final SettingsRepository _settingsRepository = locator<SettingsRepository>();

  /// Links (URLs) of the visible links, in the order chosen by the user.
  ///
  /// New key: the old caches were keyed by id, so the user's order/hidden links reset once after the update.
  static const String quickLinksOrderCacheKey = "quickLinksOrderCache";

  /// Links (URLs) the user hid.
  static const String hiddenQuickLinksCacheKey = "hiddenQuickLinksByLinkCache";

  /// Last valid `quicklinks_values` received from Remote Config, used when Firebase is unavailable.
  static const String remoteQuickLinksCacheKey = "remoteQuickLinksCache";

  /// Links saved from the last valid Remote Config value, without waiting on the network.
  ///
  /// Returns null when nothing was cached yet, so the UI knows it has to wait (skeleton) for [getQuickLinks].
  Future<List<QuickLink>?> getCachedQuickLinks() async {
    final cachedData = await _getCachedQuickLinkData();
    return cachedData == null ? null : _toQuickLinks(cachedData);
  }

  /// Every link that can be displayed, in the order defined in Remote Config.
  ///
  /// Source priority:
  ///   1. Remote Config `quicklinks_values` (saved to cache when valid)
  ///   2. last valid value saved in cache
  ///
  /// Nothing is bundled in the app: returns an empty list when both are unavailable
  /// (only possible offline before the first successful fetch, since logging in requires a connection).
  Future<List<QuickLink>> getQuickLinks() async {
    final data = await _getRemoteQuickLinkData() ?? await _getCachedQuickLinkData();
    return data == null ? [] : _toQuickLinks(data);
  }

  List<QuickLink> _toQuickLinks(List<QuickLinkRemoteData> data) {
    final isFrench = _settingsRepository.locale.languageCode == 'fr';
    return data
        .map(
          (link) => QuickLink(
            name: isFrench ? link.nameFr : link.nameEn,
            image: buildQuickLinkImage(svg: link.svg),
            link: link.link,
          ),
        )
        .toList();
  }

  Future<List<QuickLinkRemoteData>?> _getRemoteQuickLinkData() async {
    final remoteValue = await _remoteConfigService.quickLinksValues;
    if (remoteValue.isEmpty) return null;

    try {
      final parsed = QuickLinkRemoteData.listFromJsonString(remoteValue);
      if (parsed.isNotEmpty) {
        await _cacheManager.update(remoteQuickLinksCacheKey, remoteValue);
        return parsed;
      }
    } on Exception catch (e) {
      _analyticsService.logError(tag, "Invalid quicklinks_values from Remote Config: $e", e);
    }
    return null;
  }

  Future<List<QuickLinkRemoteData>?> _getCachedQuickLinkData() async {
    try {
      final cachedValue = await _cacheManager.get(remoteQuickLinksCacheKey);
      final parsed = QuickLinkRemoteData.listFromJsonString(cachedValue);
      if (parsed.isNotEmpty) return parsed;
    } on Exception {
      // Nothing cached yet (first launch offline) or corrupted cache.
    }
    return null;
  }

  Future<List<String>> getQuickLinksOrderFromCache() async {
    final cacheData = await _cacheManager.get(quickLinksOrderCacheKey);
    return (jsonDecode(cacheData) as List<dynamic>).cast<String>();
  }

  Future<void> updateQuickLinksOrderToCache(List<QuickLink> quickLinkList) async {
    await _cacheManager.update(quickLinksOrderCacheKey, jsonEncode(quickLinkList.map((e) => e.link).toList()));
  }

  Future<List<String>> getHiddenQuickLinksFromCache() async {
    final cacheData = await _cacheManager.get(hiddenQuickLinksCacheKey);
    return (jsonDecode(cacheData) as List<dynamic>).cast<String>();
  }

  Future<void> updateHiddenQuickLinksToCache(List<QuickLink> hiddenQuickLinks) async {
    await _cacheManager.update(hiddenQuickLinksCacheKey, jsonEncode(hiddenQuickLinks.map((e) => e.link).toList()));
  }

  /// Apply the user's order and hidden links on top of [available] (links are matched by URL).
  ///
  /// - links in [savedOrder] keep the user's order (links removed from Remote Config are dropped)
  /// - links in [hiddenLinks] go to the hidden list
  /// - any other link is NEW: appended at the end of the visible list, so adding a link never resets the order
  static UserQuickLinks applyUserPreferences({
    required List<QuickLink> available,
    required List<String>? savedOrder,
    required List<String>? hiddenLinks,
  }) {
    if (savedOrder == null) {
      final hidden = (hiddenLinks ?? []).toSet();
      return UserQuickLinks(
        visible: [
          for (final link in available)
            if (!hidden.contains(link.link)) link,
        ],
        hidden: [
          for (final link in available)
            if (hidden.contains(link.link)) link,
        ],
      );
    }

    final byLink = {for (final link in available) link.link: link};
    final orderedSet = savedOrder.toSet();
    final hiddenSet = (hiddenLinks ?? []).toSet();

    final visible = <QuickLink>[
      for (final url in savedOrder)
        if (byLink.containsKey(url) && !hiddenSet.contains(url)) byLink[url]!,
      for (final link in available)
        if (!orderedSet.contains(link.link) && !hiddenSet.contains(link.link)) link,
    ];
    final hidden = <QuickLink>[
      for (final link in available)
        if (hiddenSet.contains(link.link)) link,
    ];

    return UserQuickLinks(visible: visible, hidden: hidden);
  }
}
