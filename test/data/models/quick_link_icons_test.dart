// Package imports:
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

// Project imports:
import 'package:notredame/data/models/quick_link_icons.dart';

void main() {
  const rawSvg = '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 10 10"><rect width="10" height="10"/></svg>';

  group("buildQuickLinkImage - ", () {
    test("uses the svg tinted with the app color, with a fallback for malformed markup.", () {
      final image = buildQuickLinkImage(svg: rawSvg);

      expect(image, isA<SvgPicture>());
      expect((image as SvgPicture).colorFilter, quickLinkColorFilter);
      expect(image.errorBuilder, isNotNull);
    });

    test("falls back to the placeholder when there is no svg.", () {
      expect(buildQuickLinkImage(), isA<FittedBox>());
    });
  });
}
