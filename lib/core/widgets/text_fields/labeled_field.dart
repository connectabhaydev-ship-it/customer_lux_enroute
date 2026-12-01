import 'package:flutter/material.dart';

import '../../design_system/design_system.dart';
import '../../extensions/context_extensions.dart';

/// Optional label above a form control (design: "Email address" over the
/// field). Shared by `CustomFormField` and `AppSelectField`.
class LabeledField extends StatelessWidget {
  const LabeledField({required this.child, this.label, super.key});

  final String? label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (label == null) return child;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label!,
          style: context.text.bodyMedium?.copyWith(
            color: context.colors.onSurface,
          ),
        ),
        AppSpacing.vGapSm,
        child,
      ],
    );
  }
}
