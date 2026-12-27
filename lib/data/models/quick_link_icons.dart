// Package imports:
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

// Project imports:
import 'package:notredame/ui/core/themes/app_palette.dart';

/// Every quick link icon is a monochrome SVG received in Remote Config, tinted with [AppPalette.etsLightRed]
/// so the color stays controlled by the app (not by the SVG markup).
const ColorFilter quickLinkColorFilter = ColorFilter.mode(AppPalette.etsLightRed, BlendMode.srcIn);

/// Icon displayed when a link has no usable svg (missing or broken svg).
Widget quickLinkPlaceholderIcon() => const FittedBox(child: Icon(Icons.link, color: AppPalette.etsLightRed));

/// Build the image of a quick link from the raw SVG received in Remote Config, or the placeholder.
///
/// [SvgPicture.string] doesn't throw on malformed markup: it parses when rendered and calls [errorBuilder].
Widget buildQuickLinkImage({String? svg}) {
  if (svg == null) return quickLinkPlaceholderIcon();

  return SvgPicture.string(
    svg,
    colorFilter: quickLinkColorFilter,
    errorBuilder: (context, error, stackTrace) => quickLinkPlaceholderIcon(),
  );
}
