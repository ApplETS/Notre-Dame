// Package imports:
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

// Project imports:
import 'package:notredame/data/models/quick_link.dart';
import 'package:notredame/data/models/quick_link_data.dart';
import 'package:notredame/data/repositories/quick_link_repository.dart';
import 'package:notredame/ui/ets/quick_links/view_model/quick_links_viewmodel.dart';
import '../../../../data/mocks/repositories/quick_links_repository_mock.dart';
import '../../../../helpers.dart';

void main() {
  late QuickLinkRepositoryMock quickLinkRepositoryMock;

  late QuickLinksViewModel viewModel;

  // Sample data for tests
  late QuickLinkData quickLinkDataSample;
  late QuickLink quickLinkSample;
  late QuickLink anotherQuickLink;

  group("QuickLinksViewModel - ", () {
    setUp(() async {
      // Setting up mocks
      quickLinkRepositoryMock = setupQuickLinkRepositoryMock();
      QuickLinkRepositoryMock.stubGetCachedQuickLinks(quickLinkRepositoryMock);

      viewModel = QuickLinksViewModel();
      quickLinkSample = QuickLink(id: 2, name: 'MonÉTS', image: const SizedBox(), link: 'https://portail.etsmtl.ca');
      anotherQuickLink = QuickLink(id: 21, name: 'BRP', image: const SizedBox(), link: 'https://www.etsmtl.ca');
      quickLinkDataSample = QuickLinkData(id: quickLinkSample.id, index: 0);
    });

    tearDown(() {
      unregister<QuickLinkRepository>();
    });

    group('getUserQuickLinks -', () {
      test('Should apply the saved order on the available links', () async {
        QuickLinkRepositoryMock.stubGetQuickLinks(
          quickLinkRepositoryMock,
          toReturn: [quickLinkSample, anotherQuickLink],
        );
        QuickLinkRepositoryMock.stubGetQuickLinkDataFromCache(
          quickLinkRepositoryMock,
          toReturn: [
            QuickLinkData(id: anotherQuickLink.id, index: 0),
            QuickLinkData(id: quickLinkSample.id, index: 1),
          ],
        );
        QuickLinkRepositoryMock.stubGetHiddenQuickLinkIdsFromCache(quickLinkRepositoryMock);

        final result = await viewModel.getUserQuickLinks();

        expect(result.visible, [anotherQuickLink, quickLinkSample]);
        expect(result.hidden, isEmpty);
      });

      test('Should return the available links if the user never customized them', () async {
        QuickLinkRepositoryMock.stubGetQuickLinks(quickLinkRepositoryMock, toReturn: [quickLinkSample]);
        QuickLinkRepositoryMock.stubGetQuickLinkDataFromCacheException(quickLinkRepositoryMock);
        QuickLinkRepositoryMock.stubGetHiddenQuickLinkIdsFromCacheException(quickLinkRepositoryMock);

        final result = await viewModel.getUserQuickLinks();

        expect(result.visible, [quickLinkSample]);
        expect(result.hidden, isEmpty);
      });
    });

    group('deleteQuickLink -', () {
      test('Should delete a quick link and update cache', () async {
        viewModel.quickLinkList = [quickLinkSample];

        await viewModel.deleteQuickLink(0);

        expect(viewModel.quickLinkList, isEmpty);
        expect(viewModel.deletedQuickLinks, [quickLinkSample]);
      });
    });

    group('restoreQuickLink -', () {
      test('Should restore a deleted quick link and update cache', () async {
        viewModel.deletedQuickLinks = [quickLinkSample];

        await viewModel.restoreQuickLink(0);

        expect(viewModel.deletedQuickLinks, isEmpty);
        expect(viewModel.quickLinkList, [quickLinkSample]);
      });
    });

    group('reorderQuickLinks -', () {
      test('Should reorder quick links and update cache', () async {
        viewModel.quickLinkList = [quickLinkSample, anotherQuickLink];

        await viewModel.reorderQuickLinks(0, 1);

        expect(viewModel.quickLinkList, [anotherQuickLink, quickLinkSample]);
      });
    });

    group('futureToRun -', () {
      test('Should fetch and set quick links', () async {
        QuickLinkRepositoryMock.stubGetQuickLinks(quickLinkRepositoryMock, toReturn: [quickLinkSample]);
        QuickLinkRepositoryMock.stubGetQuickLinkDataFromCache(quickLinkRepositoryMock, toReturn: [quickLinkDataSample]);
        QuickLinkRepositoryMock.stubGetHiddenQuickLinkIdsFromCache(quickLinkRepositoryMock);

        final result = await viewModel.futureToRun();

        expect(result, [quickLinkSample]);
        expect(viewModel.hasNoQuickLinks, isFalse);
      });

      test('Should have no links when Remote Config and the cache are both unavailable', () async {
        QuickLinkRepositoryMock.stubGetQuickLinks(quickLinkRepositoryMock);
        QuickLinkRepositoryMock.stubGetQuickLinkDataFromCacheException(quickLinkRepositoryMock);
        QuickLinkRepositoryMock.stubGetHiddenQuickLinkIdsFromCacheException(quickLinkRepositoryMock);

        final result = await viewModel.futureToRun();

        expect(result, isEmpty);
        expect(viewModel.hasNoQuickLinks, isTrue);
      });

      test('Should show the cached links first, then the latest ones from Remote Config', () async {
        QuickLinkRepositoryMock.stubGetCachedQuickLinks(quickLinkRepositoryMock, toReturn: [quickLinkSample]);
        QuickLinkRepositoryMock.stubGetQuickLinks(
          quickLinkRepositoryMock,
          toReturn: [quickLinkSample, anotherQuickLink],
        );
        QuickLinkRepositoryMock.stubGetQuickLinkDataFromCacheException(quickLinkRepositoryMock);
        QuickLinkRepositoryMock.stubGetHiddenQuickLinkIdsFromCacheException(quickLinkRepositoryMock);

        final shownLists = <List<int>>[];
        viewModel.addListener(() => shownLists.add(viewModel.quickLinkList.map((e) => e.id).toList()));

        final result = await viewModel.futureToRun();

        expect(shownLists.first, [quickLinkSample.id]);
        expect(result, [quickLinkSample, anotherQuickLink]);
      });

      test('Should not show the skeleton once cached links are loaded', () async {
        QuickLinkRepositoryMock.stubGetCachedQuickLinks(quickLinkRepositoryMock, toReturn: [quickLinkSample]);
        QuickLinkRepositoryMock.stubGetQuickLinks(quickLinkRepositoryMock, toReturn: [quickLinkSample]);
        QuickLinkRepositoryMock.stubGetQuickLinkDataFromCacheException(quickLinkRepositoryMock);
        QuickLinkRepositoryMock.stubGetHiddenQuickLinkIdsFromCacheException(quickLinkRepositoryMock);

        await viewModel.futureToRun();

        expect(viewModel.showSkeleton, isFalse);
      });
    });
  });
}
