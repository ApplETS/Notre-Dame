// Package imports:
import 'package:material_ui/material_ui.dart';
import 'package:stacked/stacked.dart';

// Project imports:
import 'package:notredame/data/models/quick_link.dart';
import 'package:notredame/ui/core/themes/app_palette.dart';
import 'package:notredame/ui/ets/quick_links/view_model/web_link_card_viewmodel.dart';

class WebLinkCard extends StatelessWidget {
  final QuickLink _links;

  const WebLinkCard(this._links, {super.key});

  @override
  Widget build(BuildContext context) => ViewModelBuilder<WebLinkCardViewModel>.reactive(
    viewModelBuilder: () => WebLinkCardViewModel(),
    builder: (context, model, child) {
      return ConstrainedBox(
        constraints: const BoxConstraints.expand(),
        child: Card(
          elevation: 4.0,
          child: InkWell(
            borderRadius: const BorderRadius.all(Radius.circular(10)),
            onTap: () => model.onLinkClicked(_links),
            splashColor: AppPalette.etsLightRed.withAlpha(50),
            child: Column(
              children: [
                SizedBox(
                  width: double.infinity,
                  child: ColoredBox(
                    color: AppPalette.etsLightRed,
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(
                        _links.name,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.white, fontSize: 18.0, overflow: TextOverflow.ellipsis),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: FittedBox(fit: BoxFit.contain, child: _links.image),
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
