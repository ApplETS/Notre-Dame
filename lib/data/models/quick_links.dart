// Project imports:
import 'package:notredame/data/models/quick_link.dart';
import 'package:notredame/data/models/quick_link_icons.dart';
import 'package:notredame/l10n/app_localizations.dart';

/// Links bundled in the app, used when Remote Config and its cached copy are both unavailable.
/// Keep in sync with the `quicklinks_values` Remote Config parameter.
List<QuickLink> quickLinks(AppIntl intl) => [
  QuickLink(
    id: 2,
    name: intl.ets_monets_title,
    image: quickLinkAssetImage('ic_monets.svg'),
    link: 'https://portail.etsmtl.ca/home',
  ),
  QuickLink(
    id: 3,
    name: intl.ets_bibliotech_title,
    image: quickLinkAssetImage('ic_bibliotech.svg'),
    link: 'https://www.etsmtl.ca/Bibliotheque/Accueil',
  ),
  QuickLink(
    id: 4,
    name: intl.ets_news_title,
    image: quickLinkAssetImage('ic_news.svg'),
    link: 'https://www.etsmtl.ca/nouvelles',
  ),
  QuickLink(
    id: 5,
    name: intl.ets_directory_title,
    image: quickLinkAssetImage('ic_staff_directory.svg'),
    link: 'https://www.etsmtl.ca/bottin',
  ),
  QuickLink(
    id: 6,
    name: intl.ets_moodle_title,
    image: quickLinkAssetImage('ic_moodle.svg'),
    link: 'https://ena.etsmtl.ca/',
  ),
  QuickLink(
    id: 7,
    name: intl.ets_schedule_generator,
    image: quickLinkAssetImage('ic_horairets.svg'),
    link: 'https://horairets.emmanuelcoulombe.dev/',
  ),
  QuickLink(
    id: 8,
    name: intl.ets_gus,
    image: quickLinkAssetImage('ic_gus.svg'),
    link: 'https://gus.etsmtl.ca/c2atom/mobile/login',
  ),
  QuickLink(
    id: 9,
    name: intl.ets_papercut_title,
    image: quickLinkAssetImage('ic_papercut.svg'),
    link: 'https://cls.etsmtl.ca/user',
  ),
  QuickLink(
    id: 10,
    name: intl.ets_aeets_title,
    image: quickLinkAssetImage('ic_aeets.svg'),
    link: 'https://www.aeets.com/',
  ),
  QuickLink(
    id: 11,
    name: intl.ets_100genies_title,
    image: quickLinkAssetImage('ic_100genies.svg'),
    link: 'https://www.pub100genies.ca/',
  ),
  QuickLink(
    id: 12,
    name: intl.ets_stages_et_emplois_title,
    image: quickLinkAssetImage('ic_stages_et_emplois.svg'),
    link: 'https://see.etsmtl.ca/Accueil',
  ),
  QuickLink(
    id: 13,
    name: intl.ets_eportfolio_title,
    image: quickLinkAssetImage('ic_eportfolio.svg'),
    link: 'https://eportfolio.etsmtl.ca/Etudiant',
  ),
  QuickLink(
    id: 14,
    name: intl.ets_ebourses_title,
    image: quickLinkAssetImage('ic_ebourses.svg'),
    link: 'https://ebourses.etsmtl.ca/',
  ),
  QuickLink(
    id: 15,
    name: intl.ets_appui_reussite_title,
    image: quickLinkAssetImage('ic_support_success.svg'),
    link: 'https://www.etsmtl.ca/experience-etudiante/appui-a-la-reussite',
  ),
  QuickLink(
    id: 16,
    name: intl.ets_nimbus_title,
    image: quickLinkAssetImage('ic_nimbus.svg'),
    link: 'https://www.etsmtl.ca/experience-etudiante/appui-a-la-reussite/tutorat-par-les-pairs-nimbus',
  ),
  QuickLink(
    id: 17,
    name: intl.ets_centre_sportif_title,
    image: quickLinkAssetImage('ic_centre_sportif.svg'),
    link: 'https://www.etsmtl.ca/satellite/centre-sportif',
  ),
  QuickLink(
    id: 18,
    name: intl.ets_etudiants_actuels_title,
    image: quickLinkAssetImage('ic_current_students.svg'),
    link: 'https://www.etsmtl.ca/etudiants-actuels',
  ),
  QuickLink(
    id: 20,
    name: intl.ets_fablab_title,
    image: quickLinkAssetImage('ic_fablab.svg'),
    link: 'https://fablab.etsmtl.ca/',
  ),
  QuickLink(
    id: 21,
    name: intl.ets_bureau_respect_personne_title,
    image: quickLinkAssetImage('ic_brp.svg'),
    link: 'https://www.etsmtl.ca/a-propos/bureau-du-respect-de-la-personne',
  ),
];
