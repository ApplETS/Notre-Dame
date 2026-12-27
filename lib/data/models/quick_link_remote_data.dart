// Dart imports:
import 'dart:convert';

/// A quick link as described in the `quicklinks_values` Firebase Remote Config parameter.
///
/// Expected JSON for one link:
/// ```json
/// {
///   "nameFr": "Bibliotech",
///   "nameEn": "Bibliotech",
///   "svg": "<svg ...>...</svg>",    // raw monochrome SVG, tinted by the app (see quick_link_icons.dart)
///   "link": "https://www.etsmtl.ca/Bibliotheque/Accueil"  // opened in the browser
/// }
/// ```
/// If `svg` is missing or unusable, a placeholder icon is displayed.
///
/// There is no id: `link` identifies the link, so adding, removing or reordering entries in Firebase
/// never needs any bookkeeping. The order of the list is the default order shown to users.
class QuickLinkRemoteData {
  final String nameFr;
  final String nameEn;
  final String? svg;
  final String link;

  QuickLinkRemoteData({required this.nameFr, required this.nameEn, required this.link, this.svg});

  factory QuickLinkRemoteData.fromJson(Map<String, dynamic> json) {
    final nameFr = json['nameFr'];
    final nameEn = json['nameEn'];
    final link = json['link'];

    if (nameFr is! String || nameEn is! String || link is! String || link.isEmpty) {
      throw FormatException('Invalid quick link entry: $json');
    }

    String? nonEmpty(dynamic value) => value is String && value.trim().isNotEmpty ? value.trim() : null;

    return QuickLinkRemoteData(nameFr: nameFr, nameEn: nameEn, link: link, svg: nonEmpty(json['svg']));
  }

  Map<String, dynamic> toJson() => {'nameFr': nameFr, 'nameEn': nameEn, if (svg != null) 'svg': svg, 'link': link};

  /// Parse the whole Remote Config value.
  ///
  /// Throws a [FormatException] if the value is not a JSON list.
  /// Invalid entries and duplicated links are skipped so one bad entry does not break every link.
  static List<QuickLinkRemoteData> listFromJsonString(String value) {
    final decoded = jsonDecode(value);
    if (decoded is! List) {
      throw const FormatException('quicklinks_values must be a JSON list');
    }

    final result = <QuickLinkRemoteData>[];
    final seenLinks = <String>{};
    for (final entry in decoded) {
      if (entry is! Map<String, dynamic>) continue;
      try {
        final data = QuickLinkRemoteData.fromJson(entry);
        if (seenLinks.add(data.link)) result.add(data);
      } on FormatException {
        continue;
      }
    }
    return result;
  }
}
