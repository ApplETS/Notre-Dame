// Dart imports:
import 'dart:async';

// Package imports:
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mockito/mockito.dart';
import 'package:skeletonizer/skeletonizer.dart';

// Project imports:
import 'package:notredame/data/models/quick_link.dart';
import 'package:notredame/data/repositories/quick_link_repository.dart';
import 'package:notredame/data/services/launch_url_service.dart';
import 'package:notredame/data/services/networking_service.dart';
import 'package:notredame/l10n/app_localizations.dart';
import 'package:notredame/ui/ets/quick_links/widgets/quick_links_view.dart';
import 'package:notredame/ui/ets/quick_links/widgets/web_link_card.dart';
import '../../../../data/mocks/repositories/quick_links_repository_mock.dart';
import '../../../../data/mocks/services/analytics_service_mock.dart';
import '../../../../data/mocks/services/navigation_service_mock.dart';
import '../../../../helpers.dart';

void main() {
  late AppIntl intl;

  late QuickLinkRepositoryMock quickLinkRepositoryMock;

  final links = [
    QuickLink(name: 'MonÉTS', image: const SizedBox(), link: 'https://portail.etsmtl.ca'),
    QuickLink(name: 'Bibliotech', image: const SizedBox(), link: 'https://www.etsmtl.ca/Bibliotheque'),
    QuickLink(name: 'BRP', image: const SizedBox(), link: 'https://www.etsmtl.ca'),
  ];

  group('QuickLinksView - ', () {
    setUp(() async {
      intl = await setupAppIntl();
      setupNavigationServiceMock();
      setupAnalyticsServiceMock();
      setupNetworkingServiceMock();
      setupLaunchUrlServiceMock();
      quickLinkRepositoryMock = setupQuickLinkRepositoryMock();
      QuickLinkRepositoryMock.stubGetCachedQuickLinks(quickLinkRepositoryMock);

      QuickLinkRepositoryMock.stubGetQuickLinksOrderFromCacheException(quickLinkRepositoryMock);
      QuickLinkRepositoryMock.stubGetHiddenQuickLinksFromCacheException(quickLinkRepositoryMock);
    });

    tearDown(() {
      unregister<NavigationServiceMock>();
      unregister<AnalyticsServiceMock>();
      unregister<NetworkingService>();
      unregister<LaunchUrlService>();
      unregister<QuickLinkRepository>();
    });

    group('UI - ', () {
      testWidgets('has one card per link', (WidgetTester tester) async {
        QuickLinkRepositoryMock.stubGetQuickLinks(quickLinkRepositoryMock, toReturn: links);

        await tester.pumpWidget(localizedWidget(child: const QuickLinksView(), useScaffold: false));
        await tester.pumpAndSettle();

        expect(find.byType(WebLinkCard, skipOffstage: false), findsNWidgets(links.length));
        expect(find.text(intl.error_no_internet_connection), findsNothing);
      });

      testWidgets('shows an error when no link could be loaded', (WidgetTester tester) async {
        QuickLinkRepositoryMock.stubGetQuickLinks(quickLinkRepositoryMock);

        await tester.pumpWidget(localizedWidget(child: const QuickLinksView(), useScaffold: false));
        await tester.pumpAndSettle();

        expect(find.byType(WebLinkCard, skipOffstage: false), findsNothing);
        expect(find.text(intl.error_no_internet_connection), findsOneWidget);
        expect(find.text(intl.retry), findsOneWidget);
      });

      testWidgets('shows a skeleton during the first load (nothing cached)', (WidgetTester tester) async {
        final remote = Completer<List<QuickLink>>();
        when(quickLinkRepositoryMock.getQuickLinks()).thenAnswer((_) => remote.future);

        await tester.pumpWidget(localizedWidget(child: const QuickLinksView(), useScaffold: false));
        await tester.pump();

        expect(find.byWidgetPredicate((widget) => widget is Skeletonizer), findsOneWidget);
        // placeholder cards only: no WebLinkCard, so the skeleton needs no navigation/launch-url service
        expect(find.byType(WebLinkCardBody), findsWidgets);
        expect(find.byType(WebLinkCard), findsNothing);

        remote.complete(links);
        await tester.pumpAndSettle();

        expect(find.byWidgetPredicate((widget) => widget is Skeletonizer), findsNothing);
        expect(find.byType(WebLinkCard, skipOffstage: false), findsNWidgets(links.length));
      });

      testWidgets('shows the cached links without a skeleton while refreshing', (WidgetTester tester) async {
        final remote = Completer<List<QuickLink>>();
        QuickLinkRepositoryMock.stubGetCachedQuickLinks(quickLinkRepositoryMock, toReturn: links);
        when(quickLinkRepositoryMock.getQuickLinks()).thenAnswer((_) => remote.future);

        await tester.pumpWidget(localizedWidget(child: const QuickLinksView(), useScaffold: false));
        await tester.pump(const Duration(milliseconds: 200));

        expect(find.byWidgetPredicate((widget) => widget is Skeletonizer), findsNothing);
        expect(find.byType(WebLinkCard, skipOffstage: false), findsNWidgets(links.length));

        remote.complete(links);
        await tester.pumpAndSettle();
      });
    });
  });
}
