import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Rule: `assets/images/` holds raster images only; every SVG lives in
/// `assets/svgs/`, and `assets/svgs/` holds nothing but SVGs.
void main() {
  List<String> files(String dir) =>
      Directory(dir)
          .listSync(recursive: true)
          .whereType<File>()
          .map((f) => f.path.replaceAll(r'\', '/'))
          .where((p) => !p.split('/').last.startsWith('.'))
          .toList();

  test('assets/images has no SVGs', () {
    final svgs = files('assets/images').where((p) => p.endsWith('.svg'));
    expect(
      svgs,
      isEmpty,
      reason: 'Move SVGs to assets/svgs/:\n${svgs.join('\n')}',
    );
  });

  test('assets/svgs has only SVGs', () {
    final others = files('assets/svgs').where((p) => !p.endsWith('.svg'));
    expect(
      others,
      isEmpty,
      reason: 'Raster images go in assets/images/:\n${others.join('\n')}',
    );
  });
}
