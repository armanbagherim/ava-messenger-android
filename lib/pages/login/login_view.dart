import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:fluffychat/l10n/l10n.dart';
import 'package:fluffychat/widgets/layouts/login_scaffold.dart';
import 'package:fluffychat/widgets/matrix.dart';
import 'login.dart';

class LoginView extends StatefulWidget {
  final LoginController controller;

  const LoginView(this.controller, {super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  bool _otpRequested = false;

  final List<FocusNode> _otpFocusNodes = List.generate(6, (_) => FocusNode());
  final List<TextEditingController> _otpControllers = List.generate(
    6,
    (_) => TextEditingController(),
  );

  @override
  void dispose() {
    for (final node in _otpFocusNodes) {
      node.dispose();
    }
    for (final controller in _otpControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  String _formatCooldown(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  Future<void> _requestOtp() async {
    if (widget.controller.loading) return;

    await widget.controller.requestToken();

    if (mounted) {
      setState(() => _otpRequested = true);
      for (final c in _otpControllers) {
        c.clear();
      }
      FocusScope.of(context).requestFocus(_otpFocusNodes[0]);
    }
  }

  void _backToPhone() {
    if (widget.controller.loading) return;
    setState(() => _otpRequested = false);
    for (final c in _otpControllers) {
      c.clear();
    }
  }

  String _getOtpCode() => _otpControllers.map((c) => c.text).join();

  void _checkAndSubmit() {
    final code = _getOtpCode();
    if (code.length == 6) {
      widget.controller.otpController.text = code;
      widget.controller.submitToken();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return LoginScaffold(
      enforceMobileMode: Matrix.of(
        context,
      ).widget.clients.any((client) => client.isLogged()),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        color: Colors.white,
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(32, 60, 32, 20),
                  child: Directionality(
                    textDirection: TextDirection.rtl,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (!_otpRequested) ...[
                          Text(
                            'به اپ خوش آمدید',
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: colorScheme.onSurface,
                            ),
                            textAlign: TextAlign.right,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'برای ادامه، شماره موبایل خود را وارد کنید',
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: colorScheme.onSurface.withOpacity(0.8),
                            ),
                            textAlign: TextAlign.right,
                          ),
                          const SizedBox(height: 40),
                          _buildPhoneField(context),
                        ] else ...[
                          Text(
                            'کد تأیید را وارد کنید',
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: colorScheme.onSurface,
                            ),
                            textAlign: TextAlign.right,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'کد ۶ رقمی به شماره ${widget.controller.phoneController.text} ارسال شد',
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: colorScheme.onSurface.withOpacity(0.8),
                            ),
                            textAlign: TextAlign.right,
                          ),
                          const SizedBox(height: 50),

                          // OTP
                          Directionality(
                            textDirection: TextDirection.ltr,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: List.generate(6, (index) {
                                return SizedBox(
                                  width: 48,
                                  height: 48,
                                  child: TextFormField(
                                    controller: _otpControllers[index],
                                    focusNode: _otpFocusNodes[index],
                                    keyboardType: TextInputType.number,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                      color: colorScheme.onSurface,
                                    ),
                                    maxLength: 1,
                                    decoration: InputDecoration(
                                      counterText: '',
                                      filled: true,
                                      fillColor: colorScheme
                                          .surfaceContainerHighest
                                          .withOpacity(0.5),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(14),
                                        borderSide: BorderSide.none,
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(14),
                                        borderSide: BorderSide(
                                          color: colorScheme.primary,
                                          width: 2.5,
                                        ),
                                      ),
                                      contentPadding: EdgeInsets.zero,
                                    ),
                                    onChanged: (value) {
                                      if (value.isNotEmpty) {
                                        // وارد کردن رقم
                                        if (index < 5) {
                                          FocusScope.of(context).requestFocus(
                                            _otpFocusNodes[index + 1],
                                          );
                                        } else {
                                          _otpFocusNodes[index].unfocus();
                                          _checkAndSubmit();
                                        }
                                      } else {
                                        // حذف (Backspace) – خانه خالی شد
                                        if (index > 0) {
                                          // پاک کردن مقدار خانه فعلی (اگر چیزی مونده بود)
                                          _otpControllers[index].clear();
                                          // رفتن به خانه قبلی و پاک کردن مقدار آن هم
                                          FocusScope.of(context).requestFocus(
                                            _otpFocusNodes[index - 1],
                                          );
                                          _otpControllers[index - 1].clear();
                                          // فوکوس روی خانه قبلی بمونه تا کاربر بتونه ادامه بده
                                        }
                                      }
                                    },
                                  ),
                                );
                              }),
                            ),
                          ),

                          const SizedBox(height: 40),

                          Row(
                            children: [
                              Expanded(
                                flex: 3,
                                child: _buildResendButton(context),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                flex: 2,
                                child: _buildBackButton(context),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(32, 20, 32, 40),
                color: Colors.white,
                child: SafeArea(
                  top: false,
                  child: _otpRequested
                      ? _buildSubmitButton(context)
                      : _buildContinueButton(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPhoneField(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return TextFormField(
      controller: widget.controller.phoneController,
      readOnly: widget.controller.loading,
      onChanged: widget.controller.checkWellKnownWithCoolDown,
      keyboardType: TextInputType.phone,
      textAlign: TextAlign.start,
      textDirection: TextDirection.ltr,
      style: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: colorScheme.onSurface,
      ),
      autofillHints: widget.controller.loading
          ? null
          : [AutofillHints.telephoneNumber],
      decoration: InputDecoration(
        prefixIcon: Icon(
          Icons.phone_iphone,
          color: colorScheme.primary,
          size: 26,
        ),
        hintText: '۰۹۱۲ ۳۴۵ ۶۷۸۹',
        hintStyle: TextStyle(
          color: colorScheme.onSurface.withOpacity(0.5),
          fontSize: 18,
        ),
        errorText: widget.controller.phoneError,
        filled: true,
        fillColor: colorScheme.surfaceContainerHighest.withOpacity(0.6),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(24),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(24),
          borderSide: BorderSide(color: colorScheme.primary, width: 2.5),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 24,
          vertical: 22,
        ),
      ),
    );
  }

  Widget _buildContinueButton(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return SizedBox(
      height: 62,
      child: ElevatedButton(
        onPressed: widget.controller.loading ? null : _requestOtp,
        style: ElevatedButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          elevation: 4,
        ),
        child: widget.controller.loading
            ? SizedBox(
                width: 30,
                height: 30,
                child: CircularProgressIndicator(
                  strokeWidth: 3.5,
                  color: colorScheme.onPrimary,
                ),
              )
            : const Text(
                'ادامه',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
      ),
    );
  }

  Widget _buildSubmitButton(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return SizedBox(
      height: 62,
      child: ElevatedButton(
        onPressed: widget.controller.loading
            ? null
            : () {
                final code = _getOtpCode();
                if (code.length == 6) {
                  widget.controller.otpController.text = code;
                  widget.controller.submitToken();
                }
              },
        style: ElevatedButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          elevation: 4,
        ),
        child: widget.controller.loading
            ? SizedBox(
                width: 30,
                height: 30,
                child: CircularProgressIndicator(
                  strokeWidth: 3.5,
                  color: colorScheme.onPrimary,
                ),
              )
            : Text(
                widget.controller.useRegister
                    ? 'ثبت نام'
                    : L10n.of(context).login,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
      ),
    );
  }

  Widget _buildResendButton(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return OutlinedButton(
      onPressed:
          (widget.controller.loading || widget.controller.resendCooldown > 0)
          ? null
          : _requestOtp,
      style: OutlinedButton.styleFrom(
        side: BorderSide(
          color: colorScheme.primary.withOpacity(0.8),
          width: 2.2,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        padding: const EdgeInsets.symmetric(vertical: 16),
        backgroundColor: colorScheme.primary.withOpacity(0.05),
      ),
      child: widget.controller.resendCooldown > 0
          ? Text(
              'ارسال مجدد (${_formatCooldown(widget.controller.resendCooldown)})',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: colorScheme.onSurface.withOpacity(0.85),
              ),
            )
          : Text(
              'ارسال مجدد کد',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: colorScheme.primary,
              ),
            ),
    );
  }

  Widget _buildBackButton(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return OutlinedButton(
      onPressed: widget.controller.loading ? null : _backToPhone,
      style: OutlinedButton.styleFrom(
        side: BorderSide(color: colorScheme.outline.withOpacity(0.6), width: 2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        padding: const EdgeInsets.symmetric(vertical: 16),
        backgroundColor: colorScheme.surface.withOpacity(0.4),
      ),
      child: Text(
        'ویرایش شماره',
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: colorScheme.onSurface.withOpacity(0.9),
        ),
      ),
    );
  }
}
