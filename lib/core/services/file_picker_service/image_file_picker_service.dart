import 'package:flutter/services.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';

import '../../enums/enums.dart';
import '../../extensions/context_extensions.dart';
import '../../localization/app_l10n.dart';
import '../../widgets/dialogs/image_source_dialog.dart';
import '../logger_service/logger_service.dart';
import '../navigation_service/navigation_service.dart';
import '../permission_service.dart';
import 'base_file_picker_service.dart';
import 'image_crop_options.dart';
import 'picked_image.dart';

/// [BaseFilePickerService] on `image_picker` + `image_cropper`.
///
/// Access is requested by the OS when the camera / gallery opens (iOS
/// prompt; Android needs no runtime permission for either). A denial
/// surfaces as a [PlatformException] and shows the "Open Settings" dialog.
class ImageFilePickerService implements BaseFilePickerService {
  ImageFilePickerService(this._navigationService, this._permissionService);

  final BaseNavigationService _navigationService;
  final PermissionService _permissionService;
  final ImagePicker _picker = ImagePicker();
  final ImageCropper _cropper = ImageCropper();

  static const String _tag = 'FilePicker';
  static const Set<String> _accessDeniedCodes = {
    'camera_access_denied',
    'photo_access_denied',
  };

  /// Blocks a second picker while one is open (double tap).
  bool _isPicking = false;

  @override
  Future<PickedImage?> pickImage({
    ImagePickSource? source,
    ImageCropOptions crop = const ImageCropOptions(),
  }) async {
    if (_isPicking) return null;
    _isPicking = true;
    try {
      final chosen = source ?? await _askSource();
      if (chosen == null) return null;

      final picked = await _pick(chosen, crop);
      if (picked == null) return null;

      final croppedPath = await _crop(picked.path, crop);
      if (croppedPath == null) return null;
      return PickedImage(path: croppedPath, name: picked.name);
    } finally {
      _isPicking = false;
    }
  }

  Future<ImagePickSource?> _askSource() async {
    final context = _navigationService.navigatorStateKey.currentContext;
    if (context == null) return null;
    return ImageSourceDialog.show(context);
  }

  Future<XFile?> _pick(ImagePickSource source, ImageCropOptions crop) async {
    try {
      return await _picker.pickImage(
        source: source.isCamera ? ImageSource.camera : ImageSource.gallery,
        maxWidth: crop.maxDimension.toDouble(),
        maxHeight: crop.maxDimension.toDouble(),
        imageQuality: crop.quality,
      );
    } on PlatformException catch (e, s) {
      if (_accessDeniedCodes.contains(e.code)) {
        await _permissionService.showOpenSettingsDialog(
          message: source.deniedMessage(appL10n),
        );
        return null;
      }
      AppLogger.error('Pick failed', tag: _tag, error: e, stackTrace: s);
      return null;
    }
  }

  Future<String?> _crop(String path, ImageCropOptions crop) async {
    final context = _navigationService.navigatorStateKey.currentContext;
    if (context == null) return null;
    final colors = context.colors;
    final title = appL10n.kCropImage;
    final style = crop.shape.isCircle ? CropStyle.circle : CropStyle.rectangle;
    try {
      final cropped = await _cropper.cropImage(
        sourcePath: path,
        aspectRatio: crop.isAspectLocked
            ? CropAspectRatio(
                ratioX: crop.aspectRatioX!,
                ratioY: crop.aspectRatioY!,
              )
            : null,
        maxWidth: crop.maxDimension,
        maxHeight: crop.maxDimension,
        compressQuality: crop.quality,
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: title,
            toolbarColor: colors.primary,
            toolbarWidgetColor: colors.onPrimary,
            activeControlsWidgetColor: colors.primary,
            cropStyle: style,
            lockAspectRatio: crop.isAspectLocked,
          ),
          IOSUiSettings(
            title: title,
            cropStyle: style,
            aspectRatioLockEnabled: crop.isAspectLocked,
            resetAspectRatioEnabled: !crop.isAspectLocked,
          ),
        ],
      );
      return cropped?.path;
    } on PlatformException catch (e, s) {
      AppLogger.error('Crop failed', tag: _tag, error: e, stackTrace: s);
      return null;
    }
  }
}
