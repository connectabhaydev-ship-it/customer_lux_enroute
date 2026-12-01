import 'package:flutter/material.dart';

import '../../../generated/assets.gen.dart';
import '../../design_system/design_system.dart';
import '../../extensions/context_extensions.dart';
import '../pressable_container.dart';
import 'labeled_field.dart';

/// A field you tap to choose a value (date / time, hours, any list): looks
/// like the text fields, shows [value] (or [hintText]) with a ⌄ on the right,
/// and calls [onTap] to open the picker. The screen / bloc holds the value.
///
/// ```dart
/// AppSelectField(
///   hintText: l10n.kSelectHours,
///   value: state.hours?.label,
///   onTap: () => _pickHours(context),
/// )
/// ```
/// Inside a [Form], [validator] receives [value].
class AppSelectField extends StatelessWidget {
  const AppSelectField({
    required this.onTap,
    this.value,
    this.hintText,
    this.label,
    this.prefixIcon,
    this.validator,
    this.enabled = true,
    super.key,
  });

  final VoidCallback? onTap;

  /// Text of the chosen value; null shows [hintText].
  final String? value;
  final String? hintText;
  final String? label;

  /// Optional leading icon (a provided asset widget).
  final Widget? prefixIcon;
  final FormFieldValidator<String>? validator;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tint = ColorFilter.mode(colors.onSurfaceVariant, BlendMode.srcIn);
    Widget icon(Widget child, EdgeInsetsGeometry padding) => Padding(
      padding: padding,
      child: SizedBox.square(dimension: AppSizes.iconMd, child: child),
    );

    return FormField<String>(
      // Re-validate against the current value, not a stale copy.
      validator: validator == null ? null : (_) => validator!(value),
      builder: (state) => LabeledField(
        label: label,
        child: Opacity(
          opacity: enabled ? 1 : AppOpacity.disabledContent,
          child: PressableContainer(
            onTap: enabled ? onTap : null,
            child: InputDecorator(
              isEmpty: value == null,
              decoration: InputDecoration(
                hintText: hintText,
                errorText: state.errorText,
                enabled: enabled,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.mlg,
                  vertical: AppSpacing.md,
                ),
                prefixIcon: prefixIcon == null
                    ? null
                    : icon(
                        prefixIcon!,
                        const EdgeInsetsDirectional.only(
                          start: AppSpacing.mlg,
                          end: AppSpacing.smd,
                        ),
                      ),
                suffixIcon: icon(
                  Assets.svgs.arrowDown.svg(colorFilter: tint),
                  const EdgeInsetsDirectional.only(
                    start: AppSpacing.smd,
                    end: AppSpacing.mlg,
                  ),
                ),
              ),
              child: Text(
                value ?? '',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.bodyMedium?.copyWith(
                  color: colors.onSurface,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
