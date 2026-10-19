import 'package:bluty/core/theme/bluty_colors.dart';
import 'package:bluty/features/auth/domain/phone_country.dart';
import 'package:bluty/l10n/app_localizations.dart';
import 'package:country_picker/country_picker.dart';
import 'package:flutter/material.dart';

/// A phone number with its country code ("+58 ⌄" opens the country picker),
/// as the login and "Agregar usuario" ask for it.
class PhoneField extends StatelessWidget {
  const PhoneField({
    required this.controller,
    required this.country,
    required this.onCountryChanged,
    this.enabled = true,
    this.onChanged,
    this.onSubmitted,
    this.error,
    super.key,
  });

  final TextEditingController controller;
  final PhoneCountry country;
  final ValueChanged<PhoneCountry> onCountryChanged;
  final bool enabled;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  /// Shown under the field (e.g. the login's error).
  final Widget? error;

  void _pickCountry(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = BlutyColors.of(context);
    final text = Theme.of(context).textTheme;
    showCountryPicker(
      context: context,
      showPhoneCode: true,
      favorite: [PhoneCountry.fallback.isoCode],
      countryListTheme: CountryListThemeData(
        backgroundColor: c.background,
        textStyle: text.bodyLarge,
        searchTextStyle: text.bodyLarge,
        bottomSheetHeight: MediaQuery.sizeOf(context).height * 0.8,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        inputDecoration: InputDecoration(
          hintText: l10n.countrySearch,
          prefixIcon: Icon(Icons.search_rounded, color: c.inkMuted),
        ),
      ),
      onSelect: (picked) => onCountryChanged(
        PhoneCountry(isoCode: picked.countryCode, dialCode: picked.phoneCode),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return TextField(
      controller: controller,
      keyboardType: TextInputType.phone,
      autofillHints: const [AutofillHints.telephoneNumber],
      textInputAction: TextInputAction.done,
      enabled: enabled,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      style: Theme.of(context).textTheme.bodyLarge,
      decoration: InputDecoration(
        hintText: l10n.phoneHint,
        prefixIcon: _CountryCodeButton(
          dialCode: country.dialCode,
          tooltip: l10n.countryCode,
          onPressed: enabled ? () => _pickCountry(context) : null,
        ),
        error: error,
      ),
    );
  }
}

/// "+58 ⌄" at the start of the phone field; opens the country picker.
class _CountryCodeButton extends StatelessWidget {
  const _CountryCodeButton({
    required this.dialCode,
    required this.tooltip,
    required this.onPressed,
  });

  final String dialCode;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final c = BlutyColors.of(context);

    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onPressed,
        borderRadius: const BorderRadius.horizontal(left: Radius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.only(left: 16, right: 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('+$dialCode', style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(width: 4),
              Icon(Icons.expand_more_rounded, size: 18, color: c.inkMuted),
              const SizedBox(width: 12),
              Container(width: 1, height: 24, color: c.line),
            ],
          ),
        ),
      ),
    );
  }
}
