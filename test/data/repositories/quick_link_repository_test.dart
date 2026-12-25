// Dart imports:
import 'dart:convert';

// Package imports:
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mockito/mockito.dart';

// Project imports:
import 'package:notredame/data/models/quick_link.dart';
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

    group("quick links order - ", () {
      test("The order is saved and read from cache by link.", () async {
        final first = QuickLink(image: const Text(""), name: 'first', link: 'https://a.ca');
        final second = QuickLink(image: const Text(""), name: 'second', link: 'https://b.ca');

        await quickLinkRepository.updateQuickLinksOrderToCache([second, first]);
        verify(
          cacheManagerMock.update(
            QuickLinkRepository.quickLinksOrderCacheKey,
            jsonEncode(['https://b.ca', 'https://a.ca']),
          ),
        ).called(1);

        CacheServiceMock.stubGet(
          cacheManagerMock,
          QuickLinkRepository.quickLinksOrderCacheKey,
          jsonEncode(['https://b.ca', 'https://a.ca']),
        );
        expect(await quickLinkRepository.getQuickLinksOrderFromCache(), ['https://b.ca', 'https://a.ca']);
      });

      test("Trying to read the order from cache but an exception is raised.", () async {
        CacheServiceMock.stubGetException(cacheManagerMock, QuickLinkRepository.quickLinksOrderCacheKey);

        expect(quickLinkRepository.getQuickLinksOrderFromCache(), throwsA(isInstanceOf<Exception>()));
      });
    });

    group("getQuickLinks - ", () {
      const remoteJson =
          '[{"nameFr":"Bibliotech","nameEn":"Bibliotech","svg":"<svg xmlns=\\"http://www.w3.org/2000/svg\\" viewBox=\\"0 0 10 10\\"><rect width=\\"10\\" height=\\"10\\"/></svg>","link":"https://www.etsmtl.ca"},'
          '{"nameFr":"Nouveau","nameEn":"New","link":"https://etsmtl.ca"}]';

      test("Uses Remote Config when valid and saves it to cache.", () async {
        RemoteConfigServiceMock.stubGetQuickLinksValues(remoteConfigServiceMock, toReturn: remoteJson);

        final results = await quickLinkRepository.getQuickLinks();

        expect(results.map((e) => e.link), ['https://www.etsmtl.ca', 'https://etsmtl.ca']);
        expect(results[1].link, "https://etsmtl.ca");
        verify(cacheManagerMock.update(QuickLinkRepository.remoteQuickLinksCacheKey, remoteJson)).called(1);
      });

      test("Uses the cached copy when Remote Config is empty.", () async {
        RemoteConfigServiceMock.stubGetQuickLinksValues(remoteConfigServiceMock);
        CacheServiceMock.stubGet(cacheManagerMock, QuickLinkRepository.remoteQuickLinksCacheKey, remoteJson);

        final results = await quickLinkRepository.getQuickLinks();

        expect(results.map((e) => e.link), ['https://www.etsmtl.ca', 'https://etsmtl.ca']);
      });

      test("Uses the cached copy when Remote Config is invalid JSON.", () async {
        RemoteConfigServiceMock.stubGetQuickLinksValues(remoteConfigServiceMock, toReturn: "[{not json");
        CacheServiceMock.stubGet(cacheManagerMock, QuickLinkRepository.remoteQuickLinksCacheKey, remoteJson);

        final results = await quickLinkRepository.getQuickLinks();

        expect(results.map((e) => e.link), ['https://www.etsmtl.ca', 'https://etsmtl.ca']);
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
      const cachedJson = '[{"nameFr":"Horaire","nameEn":"Schedule","link":"https://etsmtl.ca/horaire"}]';

      test("Returns the cached links without calling Remote Config.", () async {
        CacheServiceMock.stubGet(cacheManagerMock, QuickLinkRepository.remoteQuickLinksCacheKey, cachedJson);

        final results = await quickLinkRepository.getCachedQuickLinks();

        expect(results!.map((e) => e.link), ['https://etsmtl.ca/horaire']);
        verifyNever(remoteConfigServiceMock.quickLinksValues);
      });

      test("Returns null when nothing is cached.", () async {
        CacheServiceMock.stubGetException(cacheManagerMock, QuickLinkRepository.remoteQuickLinksCacheKey);

        expect(await quickLinkRepository.getCachedQuickLinks(), isNull);
      });
    });

    group("applyUserPreferences - ", () {
      QuickLink link(String url) => QuickLink(image: const Text(""), name: url, link: url);
      List<String> urls(List<QuickLink> links) => links.map((e) => e.link).toList();

      test("No saved order: everything visible in remote order.", () {
        final result = QuickLinkRepository.applyUserPreferences(
          available: [link('a'), link('b'), link('c')],
          savedOrder: null,
          hiddenLinks: null,
        );

        expect(urls(result.visible), ['a', 'b', 'c']);
        expect(result.hidden, isEmpty);
      });

      test("New remote link is appended without resetting the user's order.", () {
        final result = QuickLinkRepository.applyUserPreferences(
          available: [link('a'), link('b'), link('c'), link('d')],
          savedOrder: ['c', 'a'],
          hiddenLinks: ['b'],
        );

        expect(urls(result.visible), ['c', 'a', 'd']);
        expect(urls(result.hidden), ['b']);
      });

      test("Link removed from Remote Config disappears from both lists.", () {
        final result = QuickLinkRepository.applyUserPreferences(
          available: [link('a'), link('c')],
          savedOrder: ['b', 'a'],
          hiddenLinks: ['c', 'e'],
        );

        expect(urls(result.visible), ['a']);
        expect(urls(result.hidden), ['c']);
      });

      test("Hidden links stay hidden even without a saved order.", () {
        final result = QuickLinkRepository.applyUserPreferences(
          available: [link('a'), link('b')],
          savedOrder: null,
          hiddenLinks: ['b'],
        );

        expect(urls(result.visible), ['a']);
        expect(urls(result.hidden), ['b']);
      });
    });

    group("hidden quick links - ", () {
      test("Hidden links are saved and read from cache.", () async {
        await quickLinkRepository.updateHiddenQuickLinksToCache([
          QuickLink(image: const Text(""), name: 'name', link: 'https://a.ca'),
        ]);
        verify(
          cacheManagerMock.update(QuickLinkRepository.hiddenQuickLinksCacheKey, jsonEncode(['https://a.ca'])),
        ).called(1);

        CacheServiceMock.stubGet(
          cacheManagerMock,
          QuickLinkRepository.hiddenQuickLinksCacheKey,
          jsonEncode(['https://a.ca']),
        );
        expect(await quickLinkRepository.getHiddenQuickLinksFromCache(), ['https://a.ca']);
      });
    });
  });
}
