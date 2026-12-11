import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../design_system/design_system.dart';
import '../../extensions/extensions.dart';
import '../../widget_keys/widget_keys.dart';
import '../buttons/app_circle_button.dart';
import '../universal_image.dart';
import 'image_viewer_args.dart';

/// Full-screen photo on a dark background: pinch to zoom, drag to pan, ✕ to
/// close. Shown with [UniversalImage], so a network photo comes from the
/// disk cache.
class ImageViewerScreen extends StatelessWidget {
  const ImageViewerScreen({required this.args, super.key});

  final ImageViewerArgs args;

  static const String routeName = '/image-viewer';

  @override
  Widget build(BuildContext context) {
    // Light system bar icons over the dark background.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppSystemUi.light,
      child: Scaffold(
        key: CommonWidgetKeys.imageViewerPage,
        backgroundColor: context.colors.scrim,
        body: SafeArea(
          child: Stack(
            children: [
              Positioned.fill(
                child: InteractiveViewer(
                  key: CommonWidgetKeys.imageViewerImage,
                  maxScale: AppSizes.imageViewerMaxScale,
                  child: Center(
                    child: UniversalImage(
                      path: args.path,
                      sourceType: args.sourceType,
                      fit: BoxFit.contain,
                      semanticLabel: args.semanticLabel,
                    ),
                  ),
                ),
              ),
              PositionedDirectional(
                top: AppSpacing.md,
                end: AppSpacing.screenHorizontal,
                child: AppCircleButton.close(
                  key: CommonWidgetKeys.imageViewerCloseButton,
                  onTap: () => context.pop(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
