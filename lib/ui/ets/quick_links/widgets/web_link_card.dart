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

  const WebLinkCard(this._links, {super.key});

  @override
  Widget build(BuildContext context) => ViewModelBuilder<WebLinkCardViewModel>.reactive(
    viewModelBuilder: () => WebLinkCardViewModel(),
    builder: (context, model, child) => WebLinkCardBody(_links, onTap: () => model.onLinkClicked(_links)),
  );
}

/// Visual part of [WebLinkCard], without any service, so it can also be drawn as a loading skeleton.
class WebLinkCardBody extends StatelessWidget {
  final QuickLink _links;
  final VoidCallback? onTap;

  const WebLinkCardBody(this._links, {super.key, this.onTap});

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
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints.expand(),
      child: Card(
        elevation: _cardElevation,
        child: InkWell(
          borderRadius: const BorderRadius.all(Radius.circular(_cardBorderRadius)),
          onTap: onTap,
          splashColor: AppPalette.etsLightRed.withAlpha(_splashAlpha),
          child: Column(
            children: [
              DecoratedBox(
                decoration: const BoxDecoration(
                  color: AppPalette.etsLightRed,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(_titleBorderRadius),
                    topRight: Radius.circular(_titleBorderRadius),
                  ),
                ),
                child: SizedBox(
                  width: double.infinity,
                  height: _titleHeaderHeight,
                  child: Padding(
                    padding: const EdgeInsets.all(_titlePadding),
                    child: AutoSizeText(
                      _links.name,
                      maxLines: _titleMaxLines,
                      minFontSize: _titleMinFontSize,
                      stepGranularity: 1,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: _titleFontSize,
                        fontWeight: FontWeight.w700,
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
  }
}
