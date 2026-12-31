import 'package:aayuemployeetracking/utils/app_theme.dart';
import 'package:flutter/material.dart';

class CustomDateField extends StatelessWidget {
  final String labelText;
  final String hintText;
  final DateTime? value;
  final ValueChanged<DateTime>? onChanged;
  final TextEditingController? controller;
  final IconData? prefixIcon;
  final DateTime? firstDate;
  final DateTime? lastDate;
  final String? Function(String?)? validator;
  final String Function(DateTime date)? formatter;

  const CustomDateField({
    super.key,
    required this.labelText,
    required this.hintText,
    this.value,
    this.onChanged,
    this.controller,
    this.prefixIcon,
    this.firstDate,
    this.lastDate,
    this.validator,
    this.formatter,
  });

  String _defaultFormat(DateTime date) {
    final mm = date.month.toString().padLeft(2, '0');
    final dd = date.day.toString().padLeft(2, '0');
    final yyyy = date.year.toString().padLeft(4, '0');
    return '$mm/$dd/$yyyy';
  }

  Future<void> _selectDate(BuildContext context) async {
    final c = context.colors;
    final minDate = firstDate ?? DateTime(2020);
    final maxDate = lastDate ?? DateTime(2035);
    final initial = value ?? DateTime.now();

    final picked = await showDatePicker(
      context: context,
      initialDate: initial.isBefore(minDate)
          ? minDate
          : (initial.isAfter(maxDate) ? maxDate : initial),
      firstDate: minDate,
      lastDate: maxDate,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
              primary: c.primaryStrong,
              onPrimary: Colors.white,
              surface: c.surface,
              onSurface: c.text,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked == null) return;

    final formatted = (formatter ?? _defaultFormat)(picked);
    if (controller != null) {
      controller!.text = formatted;
    }
    onChanged?.call(picked);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final displayText = controller != null
        ? null
        : (value != null ? (formatter ?? _defaultFormat)(value!) : '');

    return TextFormField(
      key: controller == null ? ValueKey(displayText) : null,
      controller: controller,
      initialValue: displayText,
      readOnly: true,
      validator: validator,
      onTap: () => _selectDate(context),
      decoration: InputDecoration(
        labelText: labelText,
        hintText: hintText,
        prefixIcon: prefixIcon != null ? Icon(prefixIcon) : null,
        suffixIcon: Icon(
          Icons.calendar_today_outlined,
          size: 18,
          color: c.textMuted,
        ),
        filled: true,
        fillColor: c.surfaceAlt,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: c.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: c.primaryStrong, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: c.dangerBg),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: c.dangerBg, width: 1.5),
        ),
      ),
    );
  }
}
