import 'package:flutter/widgets.dart';

extension SpaceX on num {
  /// Vertical gap: `16.height`.
  Widget get height => SizedBox(height: toDouble());

  /// Horizontal gap: `16.width`.
  Widget get width => SizedBox(width: toDouble());
}
