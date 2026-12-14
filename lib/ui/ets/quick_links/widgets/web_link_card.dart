// Package imports:
import 'package:auto_size_text/auto_size_text.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stacked/stacked.dart';

// Project imports:
import 'package:notredame/data/models/quick_link.dart';
import 'package:notredame/ui/core/themes/app_palette.dart';
import 'package:notredame/ui/core/themes/app_theme.dart';
import 'package:notredame/ui/ets/quick_links/view_model/web_link_card_viewmodel.dart';

class WebLinkCard extends StatelessWidget {
  final QuickLink _links;
  final Color? backgroundColor;
  final Color headerColor;

  const WebLinkCard(this._links, {super.key, this.backgroundColor, this.headerColor = AppPalette.etsLightRed});

  static const double _cardElevation = 4.0;
  static const double _cardBorderRadius = 10.0;
  static const double _titleBorderRadius = 5.0;
  static const double _titleHeaderHeight = 38.0;
  static const double _titlePadding = 8.0;
  static const double _titleFontSize = 18.0;
  static const double _titleMinFontSize = 8.0;
  static const int _titleMaxLines = 1;
  static const int _splashAlpha = 50;
  static const double _imagePadding = 14.0;

  @override
  Widget build(BuildContext context) => ViewModelBuilder<WebLinkCardViewModel>.reactive(
    viewModelBuilder: () => WebLinkCardViewModel(),
    builder: (context, model, child) {
      return ConstrainedBox(
        constraints: const BoxConstraints.expand(),
        child: Card(
          color: backgroundColor,
          elevation: _cardElevation,
          child: InkWell(
            borderRadius: const BorderRadius.all(Radius.circular(_cardBorderRadius)),
            onTap: () => model.onLinkClicked(_links),
            splashColor: AppPalette.etsLightRed.withAlpha(_splashAlpha),
            child: Column(
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: headerColor,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(_titleBorderRadius),
                      topRight: Radius.circular(_titleBorderRadius),
                    ),
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    height: _titleHeaderHeight,
                    child: Padding(
                      padding: const EdgeInsets.all(_titlePadding),
                      child: Center(
                        child: AutoSizeText(
                          _links.name,
                          maxLines: _titleMaxLines,
                          minFontSize: _titleMinFontSize,
                          stepGranularity: 1,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: headerColor.computeLuminance() > 0.5
                                ? AppPalette.grey.black
                                : AppPalette.grey.white,
                            fontSize: _titleFontSize,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(_imagePadding),
                    child: ColorFiltered(
                      colorFilter: ColorFilter.mode(context.theme.appColors.quickLinksIcon, BlendMode.srcIn),
                      child: FittedBox(fit: BoxFit.contain, child: _links.image),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}
