import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/utils/utils.dart';
import '../../../../core/validators/validators.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';

/// The terminal and flight number chosen in [AirportDetailsSheet].
typedef AirportDetails = ({String terminal, String flightNumber});

/// Ride Summary: edit an airport pickup's terminal and flight number
/// (same fields and rules as Where to?). Returns them on Save, or null
/// when dismissed.
class AirportDetailsSheet extends StatefulWidget {
  const AirportDetailsSheet({
    required this.terminal,
    required this.flightNumber,
    super.key,
  });

  final String terminal;
  final String flightNumber;

  static Future<AirportDetails?> show(
    BuildContext context, {
    required String terminal,
    required String flightNumber,
  }) => showModalBottomSheet<AirportDetails>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => AirportDetailsSheet(
      key: BookingWidgetKeys.airportSheet,
      terminal: terminal,
      flightNumber: flightNumber,
    ),
  );

  @override
  State<AirportDetailsSheet> createState() => _AirportDetailsSheetState();
}

class _AirportDetailsSheetState extends State<AirportDetailsSheet> {
  final _formKey = GlobalKey<FormState>();
  late final _terminalController = TextEditingController(text: widget.terminal);
  late final _flightController = TextEditingController(
    text: widget.flightNumber,
  );
  final _flightFocus = FocusNode();

  @override
  void dispose() {
    _terminalController.dispose();
    _flightController.dispose();
    _flightFocus.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.of(context).pop((
      terminal: _terminalController.text.trim(),
      flightNumber: _flightController.text.trim(),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      // Keeps the fields and button above the keyboard.
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // The modal sheet theme draws the drag handle above.
            Text(
              l10n.kAirportDetails,
              style: context.text.titleMedium,
            ).withPadding(AppSpacing.screen),
            AppSpacing.vGapMd,
            Flexible(
              child: SingleChildScrollView(
                padding: AppSpacing.screen,
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      FieldTitle(l10n.kTerminalNumber),
                      CustomFormField(
                        key: BookingWidgetKeys.airportSheetTerminalField,
                        controller: _terminalController,
                        nextFocusNode: _flightFocus,
                        hintText: l10n.kEnterTerminalNumber,
                        textCapitalization: TextCapitalization.characters,
                        inputFormatters: const [UpperCaseFormatter()],
                        textInputAction: TextInputAction.next,
                        validator: AppValidators.airportTerminal,
                      ),
                      AppSpacing.vGapMd,
                      FieldTitle(l10n.kFlightNumber),
                      CustomFormField(
                        key: BookingWidgetKeys.airportSheetFlightNumberField,
                        controller: _flightController,
                        focusNode: _flightFocus,
                        hintText: l10n.kEnterFlightNumber,
                        textCapitalization: TextCapitalization.characters,
                        inputFormatters: const [UpperCaseFormatter()],
                        textInputAction: TextInputAction.done,
                        validator: AppValidators.flightNumber,
                        onFieldSubmitted: (_) => _save(),
                      ),
                      AppSpacing.vGapLg,
                    ],
                  ),
                ),
              ),
            ),
            AppButton.primary(
              key: BookingWidgetKeys.airportSheetSaveButton,
              label: l10n.kSaveChanges,
              onPressed: _save,
            ).withPadding(AppSpacing.screen),
            AppSpacing.vGapMd,
          ],
        ),
      ),
    );
  }
}
