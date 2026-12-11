import 'package:customer_lux_enroute/core/constants/precache_assets.dart';
import 'package:customer_lux_enroute/core/utils/ui_utils.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('precacheAssets caches every listed asset', (tester) async {
    svg.cache.clear();
    await tester.runAsync(() => UiUtils.precacheAssets(PrecacheAssets.paths));

    final svgs = PrecacheAssets.paths.where((p) => p.endsWith('.svg'));
    expect(svg.cache.count, svgs.length);
    for (final path in PrecacheAssets.paths.where((p) => !p.endsWith('.svg'))) {
      final key = AssetBundleImageKey(bundle: rootBundle, name: path, scale: 1);
      expect(imageCache.containsKey(key), isTrue, reason: path);
    }
  });

  testWidgets('a missing asset is logged, never thrown', (tester) async {
    await tester.runAsync(
      () => UiUtils.precacheAssets(['assets/none.png', 'assets/none.svg']),
    );
    expect(tester.takeException(), isNull);
  });
}
