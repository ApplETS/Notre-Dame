// Package imports:
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

// Project imports:
import 'package:notredame/data/models/quick_link.dart';
import 'package:notredame/data/repositories/quick_link_repository.dart';
import 'package:notredame/utils/api_exception.dart';
import 'quick_links_repository_mock.mocks.dart';

@GenerateNiceMocks([MockSpec<QuickLinkRepository>()])
class QuickLinkRepositoryMock extends MockQuickLinkRepository {
  /// Stub the function [getQuickLinks] of [mock] when called will return [toReturn].
  static void stubGetQuickLinks(QuickLinkRepositoryMock mock, {List<QuickLink> toReturn = const []}) {
    when(mock.getQuickLinks()).thenAnswer((_) async => toReturn);
  }

  /// Stub the function [getCachedQuickLinks] of [mock] when called will return [toReturn] (null = nothing cached).
  static void stubGetCachedQuickLinks(QuickLinkRepositoryMock mock, {List<QuickLink>? toReturn}) {
    when(mock.getCachedQuickLinks()).thenAnswer((_) async => toReturn);
  }

  /// Stub the function [getHiddenQuickLinksFromCache] of [mock] when called will return [toReturn].
  static void stubGetHiddenQuickLinksFromCache(QuickLinkRepositoryMock mock, {List<String> toReturn = const []}) {
    when(mock.getHiddenQuickLinksFromCache()).thenAnswer((_) async => toReturn);
  }

  /// Stub the function [getHiddenQuickLinksFromCache] of [mock] when called will throw [toThrow].
  static void stubGetHiddenQuickLinksFromCacheException(
    QuickLinkRepositoryMock mock, {
    Exception toThrow = const ApiException(prefix: 'ApiException'),
  }) {
    when(mock.getHiddenQuickLinksFromCache()).thenAnswer((_) async => throw toThrow);
  }

  /// Stub the function [getQuickLinksOrderFromCache] of [mock] when called will return [toReturn].
  static void stubGetQuickLinksOrderFromCache(QuickLinkRepositoryMock mock, {List<String> toReturn = const []}) {
    when(mock.getQuickLinksOrderFromCache()).thenAnswer((_) async => toReturn);
  }

  /// Stub the function [getQuickLinksOrderFromCache] of [mock] when called will throw [toThrow].
  static void stubGetQuickLinksOrderFromCacheException(
    QuickLinkRepositoryMock mock, {
    Exception toThrow = const ApiException(prefix: 'ApiException'),
  }) {
    when(
      mock.getQuickLinksOrderFromCache(),
    ).thenAnswer((_) => Future.delayed(const Duration(milliseconds: 50)).then((value) => throw toThrow));
  }

  /// Stub the function [updateQuickLinksOrderToCache] of [mock] when called will complete without errors.
  static void stubUpdateQuickLinksOrderToCache(QuickLinkRepositoryMock mock) {
    when(mock.updateQuickLinksOrderToCache(any)).thenAnswer((_) async => {});
  }

  /// Stub the function [updateQuickLinksOrderToCache] of [mock] when called will throw [toThrow].
  static void stubUpdateQuickLinksOrderToCacheException(
    QuickLinkRepositoryMock mock, {
    Exception toThrow = const ApiException(prefix: 'ApiException'),
  }) {
    when(
      mock.updateQuickLinksOrderToCache(any),
    ).thenAnswer((_) => Future.delayed(const Duration(milliseconds: 50)).then((value) => throw toThrow));
  }
}
