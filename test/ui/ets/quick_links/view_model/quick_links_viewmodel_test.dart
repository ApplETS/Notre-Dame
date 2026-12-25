// Package imports:
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

// Project imports:
import 'package:notredame/data/models/quick_link.dart';
import 'package:notredame/data/repositories/quick_link_repository.dart';
import 'package:notredame/ui/ets/quick_links/view_model/quick_links_viewmodel.dart';
import '../../../../data/mocks/repositories/quick_links_repository_mock.dart';
import '../../../../helpers.dart';

void main() {
  late QuickLinkRepositoryMock quickLinkRepositoryMock;

  late QuickLinksViewModel viewModel;

  // Sample data for tests
  late QuickLink quickLinkSample;
  late QuickLink anotherQuickLink;

  group("QuickLinksViewModel - ", () {
    setUp(() async {
      // Setting up mocks
      quickLinkRepositoryMock = setupQuickLinkRepositoryMock();
      QuickLinkRepositoryMock.stubGetCachedQuickLinks(quickLinkRepositoryMock);

      viewModel = QuickLinksViewModel();
      quickLinkSample = QuickLink(name: 'MonÉTS', image: const SizedBox(), link: 'https://portail.etsmtl.ca');
      anotherQuickLink = QuickLink(name: 'BRP', image: const SizedBox(), link: 'https://www.etsmtl.ca');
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
        QuickLinkRepositoryMock.stubGetQuickLinksOrderFromCache(
          quickLinkRepositoryMock,
          toReturn: [anotherQuickLink.link, quickLinkSample.link],
        );
        QuickLinkRepositoryMock.stubGetHiddenQuickLinksFromCache(quickLinkRepositoryMock);

        final result = await viewModel.getUserQuickLinks();

        expect(result.visible, [anotherQuickLink, quickLinkSample]);
        expect(result.hidden, isEmpty);
      });

      test('Should return the available links if the user never customized them', () async {
        QuickLinkRepositoryMock.stubGetQuickLinks(quickLinkRepositoryMock, toReturn: [quickLinkSample]);
        QuickLinkRepositoryMock.stubGetQuickLinksOrderFromCacheException(quickLinkRepositoryMock);
        QuickLinkRepositoryMock.stubGetHiddenQuickLinksFromCacheException(quickLinkRepositoryMock);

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
        QuickLinkRepositoryMock.stubGetQuickLinksOrderFromCache(
          quickLinkRepositoryMock,
          toReturn: [quickLinkSample.link],
        );
        QuickLinkRepositoryMock.stubGetHiddenQuickLinksFromCache(quickLinkRepositoryMock);

        final result = await viewModel.futureToRun();

        expect(result, [quickLinkSample]);
        expect(viewModel.hasNoQuickLinks, isFalse);
      });

      test('Should have no links when Remote Config and the cache are both unavailable', () async {
        QuickLinkRepositoryMock.stubGetQuickLinks(quickLinkRepositoryMock);
        QuickLinkRepositoryMock.stubGetQuickLinksOrderFromCacheException(quickLinkRepositoryMock);
        QuickLinkRepositoryMock.stubGetHiddenQuickLinksFromCacheException(quickLinkRepositoryMock);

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
        QuickLinkRepositoryMock.stubGetQuickLinksOrderFromCacheException(quickLinkRepositoryMock);
        QuickLinkRepositoryMock.stubGetHiddenQuickLinksFromCacheException(quickLinkRepositoryMock);

        final shownLists = <List<String>>[];
        viewModel.addListener(() => shownLists.add(viewModel.quickLinkList.map((e) => e.link).toList()));

        final result = await viewModel.futureToRun();

        expect(shownLists.first, [quickLinkSample.link]);
        expect(result, [quickLinkSample, anotherQuickLink]);
      });

      test('Should not show the skeleton once cached links are loaded', () async {
        QuickLinkRepositoryMock.stubGetCachedQuickLinks(quickLinkRepositoryMock, toReturn: [quickLinkSample]);
        QuickLinkRepositoryMock.stubGetQuickLinks(quickLinkRepositoryMock, toReturn: [quickLinkSample]);
        QuickLinkRepositoryMock.stubGetQuickLinksOrderFromCacheException(quickLinkRepositoryMock);
        QuickLinkRepositoryMock.stubGetHiddenQuickLinksFromCacheException(quickLinkRepositoryMock);

        await viewModel.futureToRun();

        expect(viewModel.showSkeleton, isFalse);
      });
    });
  });
}
