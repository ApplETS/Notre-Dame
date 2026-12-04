// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_svg/flutter_svg.dart';

// Project imports:
import 'package:notredame/ui/core/themes/app_palette.dart';

/// Every quick link icon is a monochrome SVG tinted with [AppPalette.etsLightRed],
/// so the color stays controlled by the app (not by the SVG markup in Remote Config).
const ColorFilter quickLinkColorFilter = ColorFilter.mode(AppPalette.etsLightRed, BlendMode.srcIn);

/// Icon displayed when a link has no usable svg (missing or broken svg).
Widget quickLinkPlaceholderIcon() => const FittedBox(child: Icon(Icons.link, color: AppPalette.etsLightRed));

/// Build the image of a quick link bundled in the app (`assets/images/quick_links/`).
Widget quickLinkAssetImage(String assetName) => SvgPicture.asset(
  'assets/images/quick_links/$assetName',
  colorFilter: quickLinkColorFilter,
  errorBuilder: (context, error, stackTrace) => quickLinkPlaceholderIcon(),
);

/// Build the image of a quick link from the raw SVG received in Remote Config, or the placeholder.
Widget buildQuickLinkImage({String? svg}) {
  if (svg == null) return quickLinkPlaceholderIcon();

  try {
    return SvgPicture.string(
      validateQuickLinkSvg(svg),
      colorFilter: quickLinkColorFilter,
      // The SVG markup itself is parsed when rendered, so a malformed SVG is handled here, not by the catch.
      errorBuilder: (context, error, stackTrace) => quickLinkPlaceholderIcon(),
    );
  } on FormatException {
    return quickLinkPlaceholderIcon();
  }
}

/// Return the trimmed SVG markup of [svg].
///
/// Throws a [FormatException] if [svg] does not contain an `<svg>` element.
String validateQuickLinkSvg(String svg) {
  final value = svg.trim();
  if (!value.contains('<svg')) {
    throw const FormatException('Quick link svg does not contain an <svg> element');
  }
  return value;
}
