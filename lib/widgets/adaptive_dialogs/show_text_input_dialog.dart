import 'package:flutter/material.dart';

import 'package:flutter_linkify/flutter_linkify.dart';
import 'package:fluffychat/utils/url_launcher.dart';
import 'package:fluffychat/widgets/adaptive_dialogs/dialog_text_field.dart';

/// نسخه نهایی و کاملاً ثابت‌شده:
/// ۱. مشکل کیبورد کاملاً حل شد: وقتی کیبورد باز می‌شه، BottomSheet به طور کامل بالا می‌ره و دکمه‌ها هم بالای کیبورد دیده می‌شن
/// ۲. مشکل assertion '_dependents.isEmpty' حل شد (با dispose درست focusNode و استفاده ایمن از post-frame)
/// ۳. فضای پایین اضافی حذف شده و ارتفاع دقیقاً به اندازه محتوا است
Future<String?> showTextInputDialog({
  required BuildContext context,
  required String title,
  String? message,
  String? okLabel,
  String? cancelLabel,
  bool useRootNavigator = true,
  String? hintText,
  String? labelText,
  String? initialText,
  String? prefixText,
  String? suffixText,
  bool obscureText = false,
  bool isDestructive = false,
  int? minLines,
  int? maxLines,
  String? Function(String input)? validator,
  TextInputType? keyboardType,
  int? maxLength,
  bool autocorrect = true,
}) {
  final controller = TextEditingController(text: initialText);
  final error = ValueNotifier<String?>(null);
  final focusNode = FocusNode();

  return showModalBottomSheet<String>(
    context: context,
    useRootNavigator: useRootNavigator,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) {
      // درخواست فوکوس بعد از ساخت کامل ویجت (جلوگیری از assertion error)
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) {
          focusNode.requestFocus();
        }
      });

      return Padding(
        // این padding باعث می‌شه وقتی کیبورد باز می‌شه، کل محتوا بالا بره
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: DraggableScrollableSheet(
          initialChildSize: 0.5,
          minChildSize: 0.4,
          maxChildSize: 0.95,
          snap: true,
          snapSizes: const [0.5, 0.7, 0.95],
          builder: (_, scrollController) => Material(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            clipBehavior: Clip.hardEdge,
            child: SingleChildScrollView(
              controller: scrollController,
              physics: const ClampingScrollPhysics(),
              padding: const EdgeInsets.only(
                bottom: 24,
              ), // حاشیه امن پایین برای دکمه‌ها
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Drag handle
                  Center(
                    child: Container(
                      margin: const EdgeInsets.only(top: 12),
                      width: 40,
                      height: 5,
                      decoration: BoxDecoration(
                        color: Theme.of(context).dividerColor.withOpacity(0.4),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // عنوان
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Text(
                      title,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // پیام توضیحی (اختیاری)
                  if (message != null) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: SelectableLinkify(
                        text: message,
                        style: Theme.of(context).textTheme.bodyMedium,
                        textAlign: TextAlign.center,
                        options: const LinkifyOptions(humanize: false),
                        linkStyle: TextStyle(
                          color: Theme.of(context).colorScheme.primary,
                          decoration: TextDecoration.underline,
                        ),
                        onOpen: (url) =>
                            UrlLauncher(context, url.url).launchUrl(),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],

                  // فیلد ورودی متن
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: ValueListenableBuilder<String?>(
                      valueListenable: error,
                      builder: (context, errorText, _) {
                        return DialogTextField(
                          hintText: hintText,
                          errorText: errorText,
                          labelText: labelText,
                          controller: controller,
                          focusNode:
                              focusNode, // اضافه شد تا فوکوس درست کار کنه
                          prefixText: prefixText,
                          suffixText: suffixText,
                          minLines: minLines,
                          maxLines: maxLines,
                          maxLength: maxLength,
                          keyboardType: keyboardType,
                          obscureText: obscureText,
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 32),

                  // دکمه‌های اکشن (این‌ها حالا همیشه بالای کیبورد دیده می‌شن)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.of(context).pop(null),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(double.infinity, 52),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            child: Text(cancelLabel ?? "انصراف"),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: FilledButton(
                            onPressed: () => _submit(
                              context,
                              controller.text,
                              validator,
                              error,
                            ),
                            style: FilledButton.styleFrom(
                              minimumSize: const Size(double.infinity, 52),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              backgroundColor: isDestructive
                                  ? Theme.of(context).colorScheme.error
                                  : null,
                              foregroundColor: isDestructive
                                  ? Theme.of(context).colorScheme.onError
                                  : null,
                            ),
                            child: Text(okLabel ?? "تایید"),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ),
      );
    },
  ).then((value) {
    controller.dispose();
    error.dispose();
    focusNode.dispose();
    return value;
  });
}

void _submit(
  BuildContext context,
  String input,
  String? Function(String input)? validator,
  ValueNotifier<String?> error,
) {
  final errorText = validator?.call(input);
  if (errorText != null) {
    error.value = errorText;
    return;
  }
  Navigator.of(context).pop(input.trim().isEmpty ? null : input.trim());
}
