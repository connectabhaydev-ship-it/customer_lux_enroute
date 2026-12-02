import 'package:flutter/widgets.dart';

import '../../enums/enums.dart';
import '../../extensions/extensions.dart';
import '../../widget_keys/widget_keys.dart';
import 'app_dialog.dart';

/// "Upload Photo" dialog: take a photo or choose one from the gallery.
/// Returns the chosen [ImagePickSource], or null when dismissed.
@immutable
abstract final class ImageSourceDialog {
  const ImageSourceDialog._();

  static Future<ImagePickSource?> show(BuildContext context) async {
    final l10n = context.l10n;
    final result = await AppDialog.choose(
      context,
      key: CommonWidgetKeys.imageSourceDialog,
      // TODO(icon): camera / photo icon for the dialog badge.
      title: l10n.kUploadPhoto,
      confirmLabel: ImagePickSource.camera.label(l10n),
      secondaryLabel: ImagePickSource.gallery.label(l10n),
      confirmKey: CommonWidgetKeys.imageSourceCameraButton,
      secondaryKey: CommonWidgetKeys.imageSourceGalleryButton,
    );
    return switch (result) {
      AppDialogResult.confirm => ImagePickSource.camera,
      AppDialogResult.secondary => ImagePickSource.gallery,
      null => null,
    };
  }
}
