import 'package:flutter/widgets.dart';

abstract final class SvgUtils {
  /// Tints an SVG: `SvgPicture.asset(path, colorFilter: SvgUtils.colorFilter(c))`.
  static ColorFilter colorFilter(
    Color color, [
    BlendMode blendMode = BlendMode.srcIn,
  ]) => ColorFilter.mode(color, blendMode);
}
