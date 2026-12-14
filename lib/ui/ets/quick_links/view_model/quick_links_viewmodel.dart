// Package imports:
import 'package:stacked/stacked.dart';

// Project imports:
import 'package:notredame/data/models/quick_link.dart';
import 'package:notredame/data/models/quick_link_data.dart';
import 'package:notredame/data/repositories/quick_link_repository.dart';
import 'package:notredame/locator.dart';

class QuickLinksViewModel extends FutureViewModel<List<QuickLink>> {
  /// used to get all links for ETS page
  List<QuickLink> quickLinkList = [];

  List<QuickLink> deletedQuickLinks = [];

  final QuickLinkRepository _quickLinkRepository = locator<QuickLinkRepository>();

  /// True when no link is loaded (nothing cached yet, or offline before the first fetch).
  bool get hasNoQuickLinks => quickLinkList.isEmpty && deletedQuickLinks.isEmpty;

  /// Skeleton only on the very first load: once links are cached they are shown right away
  /// while Remote Config refreshes in the background.
  bool get showSkeleton => isBusy && hasNoQuickLinks;

  /// Load the links (Remote Config / cache) and apply the user's order and hidden links.
  Future<UserQuickLinks> getUserQuickLinks() async {
    return _applyUserPreferences(await _quickLinkRepository.getQuickLinks());
  }

  Future<UserQuickLinks> _applyUserPreferences(List<QuickLink> available) async {
    List<QuickLinkData>? savedOrder;
    try {
      savedOrder = await _quickLinkRepository.getQuickLinkDataFromCache();
    } catch (_) {
      // user never customized the links
    }

    List<int>? hiddenIds;
    try {
      hiddenIds = await _quickLinkRepository.getHiddenQuickLinkIdsFromCache();
    } catch (_) {
      // saved by an older version of the app, see applyUserPreferences
    }

    return QuickLinkRepository.applyUserPreferences(
      available: available,
      savedOrder: savedOrder,
      hiddenIds: hiddenIds,
      legacyKnownIds: QuickLinkRepository.legacyQuickLinkIds,
    );
  }

  Future<void> _saveToCache() async {
    await _quickLinkRepository.updateQuickLinkDataToCache(quickLinkList);
    await _quickLinkRepository.updateHiddenQuickLinksToCache(deletedQuickLinks);
  }

  Future deleteQuickLink(int index) async {
    final deletedQuickLink = quickLinkList.removeAt(index);
    deletedQuickLinks.add(deletedQuickLink);
    await _saveToCache();
    notifyListeners();
  }

  Future restoreQuickLink(int index) async {
    final deletedQuickLink = deletedQuickLinks.removeAt(index);
    quickLinkList.add(deletedQuickLink);
    await _saveToCache();
    notifyListeners();
  }

  Future reorderQuickLinks(int oldIndex, int newIndex) async {
    final QuickLink item = quickLinkList.removeAt(oldIndex);
    quickLinkList.insert(newIndex, item);
    await _saveToCache();
    notifyListeners();
  }

  void _setUserQuickLinks(UserQuickLinks userQuickLinks) {
    quickLinkList = userQuickLinks.visible;
    deletedQuickLinks = userQuickLinks.hidden;
  }

  @override
  Future<List<QuickLink>> futureToRun() async {
    // 1. cached links right away (no skeleton when the cache is filled)
    final cached = await _quickLinkRepository.getCachedQuickLinks();
    if (cached != null && cached.isNotEmpty) {
      _setUserQuickLinks(await _applyUserPreferences(cached));
      notifyListeners();
    }

    // 2. then the latest links from Remote Config (falls back to the cache)
    _setUserQuickLinks(await getUserQuickLinks());
    return quickLinkList;
  }
}
