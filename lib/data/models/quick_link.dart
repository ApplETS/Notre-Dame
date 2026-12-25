// Package imports:
import 'package:material_ui/material_ui.dart';

class QuickLink {
  final Widget image;
  final String name;

  /// URL opened when tapped. Also identifies the link (user order, hidden links), so it must be unique.
  final String link;

  QuickLink({required this.image, required this.name, required this.link});
}
