import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class DialogTextField extends StatelessWidget {
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? hintText;
  final String? labelText;
  final String? initialText;
  final String? counterText;
  final String? prefixText;
  final String? suffixText;
  final String? errorText;
  final bool obscureText;
  final int? minLines;
  final int? maxLines;
  final TextInputType? keyboardType;
  final int? maxLength;
  final bool autocorrect;
  final VoidCallback? onTap;
  final Function(String)? onSubmitted;

  const DialogTextField({
    super.key,
    this.controller,
    this.focusNode,
    this.hintText,
    this.labelText,
    this.initialText,
    this.prefixText,
    this.suffixText,
    this.minLines,
    this.maxLines,
    this.keyboardType,
    this.maxLength,
    this.counterText,
    this.errorText,
    this.obscureText = false,
    this.autocorrect = true,
    this.onTap,
    this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // اگر controller نباشد و initialText داشته باشیم، کنترلر محلی بسازیم
    final effectiveController =
        controller ?? TextEditingController(text: initialText ?? '');

    // برای جلوگیری از خطای non-promotable (prefixText و suffixText nullable هستند)
    // مستقیم از this.prefixText و this.suffixText استفاده می‌کنیم یا با ?? '' مدیریت می‌کنیم
    final effectivePrefixText = prefixText;
    final effectiveSuffixText = suffixText;
    final effectiveErrorText = errorText;

    switch (theme.platform) {
      case TargetPlatform.android:
      case TargetPlatform.fuchsia:
      case TargetPlatform.linux:
      case TargetPlatform.windows:
        return TextField(
          controller: effectiveController,
          focusNode: focusNode,
          obscureText: obscureText,
          minLines: minLines,
          maxLines: maxLines ?? (minLines == null ? 1 : null),
          maxLength: maxLength,
          keyboardType: keyboardType,
          autocorrect: autocorrect,
          onTap: onTap,
          onSubmitted: onSubmitted,
          decoration: InputDecoration(
            errorText: effectiveErrorText,
            hintText: hintText,
            labelText: labelText,
            prefixText: effectivePrefixText,
            suffixText: effectiveSuffixText,
            counterText: counterText ?? (maxLength != null ? '' : null),
          ),
        );

      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
        final placeholder = labelText ?? hintText;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: placeholder == null
                  ? null
                  : ((maxLines ?? minLines ?? 1) + 1) * 20.0,
              child: CupertinoTextField(
                controller: effectiveController,
                focusNode: focusNode,
                obscureText: obscureText,
                minLines: minLines,
                maxLines: maxLines,
                maxLength: maxLength,
                keyboardType: keyboardType,
                autocorrect: autocorrect,
                onTap: onTap,
                onSubmitted: onSubmitted,
                prefix: effectivePrefixText != null
                    ? Padding(
                        padding: const EdgeInsets.only(left: 8),
                        child: Text(effectivePrefixText),
                      )
                    : null,
                suffix: effectiveSuffixText != null
                    ? Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: Text(effectiveSuffixText),
                      )
                    : null,
                placeholder: placeholder,
                placeholderStyle: const TextStyle(
                  color: CupertinoColors.placeholderText,
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  border: Border.all(color: CupertinoColors.separator),
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            if (effectiveErrorText != null) ...[
              const SizedBox(height: 4),
              Padding(
                padding: const EdgeInsets.only(left: 12),
                child: Text(
                  effectiveErrorText,
                  style: TextStyle(
                    fontSize: 11,
                    color: theme.colorScheme.error,
                  ),
                  textAlign: TextAlign.start,
                ),
              ),
            ],
            if (maxLength != null)
              Padding(
                padding: const EdgeInsets.only(left: 12, top: 4),
                child: Text(
                  '${effectiveController.text.length}/$maxLength',
                  style: const TextStyle(
                    fontSize: 11,
                    color: CupertinoColors.secondaryLabel,
                  ),
                  textAlign: TextAlign.start,
                ),
              ),
          ],
        );
    }
  }
}
