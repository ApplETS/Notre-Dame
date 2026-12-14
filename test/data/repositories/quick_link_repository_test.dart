// Dart imports:
import 'dart:convert';

// Package imports:
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mockito/mockito.dart';

// Project imports:
import 'package:notredame/data/models/quick_link.dart';
import 'package:notredame/data/models/quick_link_data.dart';
import 'package:notredame/data/repositories/quick_link_repository.dart';
import 'package:notredame/data/repositories/settings_repository.dart';
import 'package:notredame/data/services/analytics_service.dart';
import 'package:notredame/data/services/cache_service.dart';
import 'package:notredame/data/services/remote_config_service.dart';
import '../../helpers.dart';
import '../mocks/repositories/settings_repository_mock.dart';
import '../mocks/services/cache_service_mock.dart';
import '../mocks/services/remote_config_service_mock.dart';

void main() {
  late CacheServiceMock cacheManagerMock;
  late RemoteConfigServiceMock remoteConfigServiceMock;
  late SettingsRepositoryMock settingsRepositoryMock;

  late QuickLinkRepository quickLinkRepository;

  group("QuickLinkRepository - ", () {
    setUp(() async {
      // Setup needed services and managers
      cacheManagerMock = setupCacheManagerMock();
      remoteConfigServiceMock = setupRemoteConfigServiceMock();
      setupAnalyticsServiceMock();
      settingsRepositoryMock = setupSettingsRepositoryMock();
      SettingsRepositoryMock.stubLocale(settingsRepositoryMock);

      quickLinkRepository = QuickLinkRepository();
    });

    tearDown(() {
      clearInteractions(cacheManagerMock);
      unregister<CacheService>();
      unregister<RemoteConfigService>();
      unregister<AnalyticsService>();
      unregister<SettingsRepository>();
    });

    group("getQuickLinkDataFromCache - ", () {
      test("QuickLinkData is loaded from cache.", () async {
        // Stub the cache to return some QuickLinkData
        final quickLinkData = QuickLinkData(id: 1, index: 0);
        CacheServiceMock.stubGet(cacheManagerMock, QuickLinkRepository.quickLinksCacheKey, jsonEncode([quickLinkData]));

        final List<QuickLinkData> results = await quickLinkRepository.getQuickLinkDataFromCache();

        expect(results, isInstanceOf<List<QuickLinkData>>());
        expect(results[0].id, quickLinkData.id);
        expect(results[0].index, quickLinkData.index);

        verify(cacheManagerMock.get(QuickLinkRepository.quickLinksCacheKey)).called(1);
      });

      test("Trying to recover QuickLinkData from cache but an exception is raised.", () async {
        // Stub the cache to throw an exception
        CacheServiceMock.stubGetException(cacheManagerMock, QuickLinkRepository.quickLinksCacheKey);

        expect(quickLinkRepository.getQuickLinkDataFromCache(), throwsA(isInstanceOf<Exception>()));
      });
    });

    group("updateQuickLinkDataToCache - ", () {
      test("Updating QuickLinkData to cache.", () async {
        // Prepare some QuickLinkData to be cached
        final quickLink = QuickLink(id: 1, image: const Text(""), name: 'name', link: 'url');
        final quickLinkData = QuickLinkData(id: quickLink.id, index: 0);

        await quickLinkRepository.updateQuickLinkDataToCache([quickLink]);

        verify(cacheManagerMock.update(QuickLinkRepository.quickLinksCacheKey, jsonEncode([quickLinkData]))).called(1);
      });

      test("Trying to update QuickLinkData to cache but an exception is raised.", () async {
        // Stub the cache to throw an exception
        CacheServiceMock.stubUpdateException(cacheManagerMock, QuickLinkRepository.quickLinksCacheKey);

        final quickLink = QuickLink(id: 1, image: const Text(""), name: 'name', link: 'url');

        expect(quickLinkRepository.updateQuickLinkDataToCache([quickLink]), throwsA(isInstanceOf<Exception>()));
      });
    });
    group("getQuickLinks - ", () {
      const remoteJson =
          '[{"id":"3","nameFr":"Bibliotech","nameEn":"Bibliotech","svg":"<svg xmlns=\\"http://www.w3.org/2000/svg\\" viewBox=\\"0 0 10 10\\"><rect width=\\"10\\" height=\\"10\\"/></svg>","link":"https://www.etsmtl.ca"},'
          '{"id":42,"nameFr":"Nouveau","nameEn":"New","link":"https://etsmtl.ca"}]';

      test("Uses Remote Config when valid and saves it to cache.", () async {
        RemoteConfigServiceMock.stubGetQuickLinksValues(remoteConfigServiceMock, toReturn: remoteJson);

        final results = await quickLinkRepository.getQuickLinks();

        expect(results.map((e) => e.id), [3, 42]);
        expect(results[1].link, "https://etsmtl.ca");
        verify(cacheManagerMock.update(QuickLinkRepository.remoteQuickLinksCacheKey, remoteJson)).called(1);
      });

      test("Uses the cached copy when Remote Config is empty.", () async {
        RemoteConfigServiceMock.stubGetQuickLinksValues(remoteConfigServiceMock);
        CacheServiceMock.stubGet(cacheManagerMock, QuickLinkRepository.remoteQuickLinksCacheKey, remoteJson);

        final results = await quickLinkRepository.getQuickLinks();

        expect(results.map((e) => e.id), [3, 42]);
      });

      test("Uses the cached copy when Remote Config is invalid JSON.", () async {
        RemoteConfigServiceMock.stubGetQuickLinksValues(remoteConfigServiceMock, toReturn: "[{not json");
        CacheServiceMock.stubGet(cacheManagerMock, QuickLinkRepository.remoteQuickLinksCacheKey, remoteJson);

        final results = await quickLinkRepository.getQuickLinks();

        expect(results.map((e) => e.id), [3, 42]);
        verifyNever(cacheManagerMock.update(QuickLinkRepository.remoteQuickLinksCacheKey, any));
      });

      test("Returns an empty list when Remote Config and the cache are both unavailable.", () async {
        RemoteConfigServiceMock.stubGetQuickLinksValues(remoteConfigServiceMock);
        CacheServiceMock.stubGetException(cacheManagerMock, QuickLinkRepository.remoteQuickLinksCacheKey);

        final results = await quickLinkRepository.getQuickLinks();

        expect(results, isEmpty);
      });

      test("Uses the French names when the app is in French.", () async {
        RemoteConfigServiceMock.stubGetQuickLinksValues(remoteConfigServiceMock, toReturn: remoteJson);

        final results = await quickLinkRepository.getQuickLinks();

        expect(results[1].name, "Nouveau");
      });

      test("Uses the English names when the app is in English.", () async {
        SettingsRepositoryMock.stubLocale(settingsRepositoryMock, toReturn: const Locale('en'));
        RemoteConfigServiceMock.stubGetQuickLinksValues(remoteConfigServiceMock, toReturn: remoteJson);

        final results = await quickLinkRepository.getQuickLinks();

        expect(results[1].name, "New");
      });
    });

    group("getCachedQuickLinks - ", () {
      const cachedJson = '[{"id":7,"nameFr":"Horaire","nameEn":"Schedule","link":"https://etsmtl.ca"}]';

      test("Returns the cached links without calling Remote Config.", () async {
        CacheServiceMock.stubGet(cacheManagerMock, QuickLinkRepository.remoteQuickLinksCacheKey, cachedJson);

        final results = await quickLinkRepository.getCachedQuickLinks();

        expect(results!.map((e) => e.id), [7]);
        verifyNever(remoteConfigServiceMock.quickLinksValues);
      });

      test("Returns null when nothing is cached.", () async {
        CacheServiceMock.stubGetException(cacheManagerMock, QuickLinkRepository.remoteQuickLinksCacheKey);

        expect(await quickLinkRepository.getCachedQuickLinks(), isNull);
      });
    });

    group("applyUserPreferences - ", () {
      QuickLink link(int id) => QuickLink(id: id, image: const Text(""), name: 'link $id', link: 'url');

      test("No saved order: everything visible in remote order.", () {
        final result = QuickLinkRepository.applyUserPreferences(
          available: [link(1), link(2), link(3)],
          savedOrder: null,
          hiddenIds: null,
          legacyKnownIds: {1, 2, 3},
        );

        expect(result.visible.map((e) => e.id), [1, 2, 3]);
        expect(result.hidden, isEmpty);
      });

      test("New remote link is appended without resetting the user's order.", () {
        final result = QuickLinkRepository.applyUserPreferences(
          available: [link(1), link(2), link(3), link(4)],
          savedOrder: [QuickLinkData(id: 3, index: 0), QuickLinkData(id: 1, index: 1)],
          hiddenIds: [2],
          legacyKnownIds: {1, 2, 3},
        );

        expect(result.visible.map((e) => e.id), [3, 1, 4]);
        expect(result.hidden.map((e) => e.id), [2]);
      });

      test("Link removed from Remote Config disappears from both lists.", () {
        final result = QuickLinkRepository.applyUserPreferences(
          available: [link(1), link(3)],
          savedOrder: [QuickLinkData(id: 2, index: 0), QuickLinkData(id: 1, index: 1)],
          hiddenIds: [3, 5],
          legacyKnownIds: {1, 2, 3},
        );

        expect(result.visible.map((e) => e.id), [1]);
        expect(result.hidden.map((e) => e.id), [3]);
      });

      test("Legacy cache (no hidden ids): old links missing from the order stay hidden, new ones are shown.", () {
        final result = QuickLinkRepository.applyUserPreferences(
          available: [link(1), link(2), link(3), link(22)],
          savedOrder: [QuickLinkData(id: 1, index: 0), QuickLinkData(id: 3, index: 1)],
          hiddenIds: null,
          legacyKnownIds: {1, 2, 3},
        );

        expect(result.visible.map((e) => e.id), [1, 3, 22]);
        expect(result.hidden.map((e) => e.id), [2]);
      });
    });

    group("hidden quick links - ", () {
      test("Hidden ids are saved and read from cache.", () async {
        await quickLinkRepository.updateHiddenQuickLinksToCache([
          QuickLink(id: 4, image: const Text(""), name: 'name', link: 'url'),
        ]);
        verify(cacheManagerMock.update(QuickLinkRepository.hiddenQuickLinksCacheKey, jsonEncode([4]))).called(1);

        CacheServiceMock.stubGet(cacheManagerMock, QuickLinkRepository.hiddenQuickLinksCacheKey, jsonEncode([4]));
        expect(await quickLinkRepository.getHiddenQuickLinkIdsFromCache(), [4]);
      });
    });
  });
}
