import 'dart:async';
import 'dart:convert';

import 'package:fluffychat/utils/error_codes.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'package:matrix/matrix.dart';

import 'package:fluffychat/l10n/l10n.dart';
import 'package:fluffychat/config/app_config.dart';
import 'package:fluffychat/widgets/adaptive_dialogs/show_ok_cancel_alert_dialog.dart';
import 'package:fluffychat/widgets/adaptive_dialogs/show_text_input_dialog.dart';
import 'package:fluffychat/widgets/future_loading_dialog.dart';
import 'package:fluffychat/widgets/matrix.dart';
import '../../utils/platform_infos.dart';
import 'login_view.dart';

class Login extends StatefulWidget {
  final Client client;
  const Login({required this.client, super.key});

  @override
  LoginController createState() => LoginController();
}

class LoginController extends State<Login> {
  // OTP-based login/register flow
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController otpController = TextEditingController();

  String? phoneError;
  String? otpError;
  bool loading = false;

  // After requestToken
  String? sid;
  String? submitUrl; // if server returns a custom submit_url

  // choose between login/register endpoints; default to login
  bool useRegister = false;

  // Resend cooldown (seconds). When > 0, disable resend.
  int resendCooldown = 0;
  Timer? _resendTimer;

  void _startResendCooldown([int seconds = 120]) {
    _resendTimer?.cancel();
    setState(() => resendCooldown = seconds);
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      if (resendCooldown <= 1) {
        setState(() => resendCooldown = 0);
        t.cancel();
        _showToast('کد تایید نیامد؟ می‌توانید دوباره ارسال کنید');
      } else {
        setState(() => resendCooldown -= 1);
      }
    });
  }

  void toggleMode() {
    _resendTimer?.cancel();
    setState(() {
      useRegister = !useRegister;
      sid = null;
      otpController.clear();
      otpError = null;
      resendCooldown = 0;
      phoneController.clear();
      phoneError = null;
    });
  }

  void _showToast(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> requestToken() async {
    final phone = phoneController.text.trim();
    if (phone.isEmpty) {
      setState(() => phoneError = 'شماره موبایل را وارد کنید');
      return;
    }
    // Basic validation for phone number format
    if (!phone.isPhoneNumber) {
      setState(() => phoneError = 'شماره تلفن اشتباه است');
      return;
    }
    setState(() {
      loading = true;
      phoneError = null;
      otpError = null;
    });

    final base = AppConfig.otpPhoneBase;
    final endpoint = useRegister ? 'register' : 'login';
    final url = Uri.parse('$base/$endpoint/requestToken');

    try {
      final resp = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'phone_number': phoneController.text.trim(),
        }),
      );

      if (resp.statusCode >= 200 && resp.statusCode < 300) {
        final json = jsonDecode(resp.body) as Map<String, dynamic>;
        if (json['isSuccess'] == true) {
          sid = json['sid'] as String?;
          submitUrl = '$base/$endpoint/submitToken';
          _showToast('کد تایید ارسال شد');
          _startResendCooldown(120);
        } else {
          final serverErr = ErrorCodes.messageFromBody(json);
          phoneError = serverErr;
          _showToast(serverErr);
        }
      } else {
        // Try to parse server error body for message
        try {
          final body = jsonDecode(resp.body) as Map<String, dynamic>;
          final err = ErrorCodes.messageFromBody(body);
          phoneError = err;
          _showToast(err);
        } catch (_) {
          phoneError = 'خطا: ${resp.statusCode}';
          _showToast(phoneError!);
        }
      }
    } catch (e) {
      phoneError = e.toString();
      _showToast(phoneError!);
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> submitToken() async {
    if (otpController.text.isEmpty) {
      setState(() => otpError = 'کد تایید را وارد کنید');
      return;
    }
    setState(() {
      loading = true;
      otpError = null;
    });

    final base = AppConfig.otpPhoneBase;
    final endpoint = useRegister ? 'register' : 'login';
    final url = Uri.parse('$base/$endpoint/submitToken');

    try {
      final resp = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'phone_number': phoneController.text.trim(),
          'token': otpController.text.trim(),
          // some backends might also expect sid; include if present
          if (sid != null) 'sid': sid,
        }),
      );

      if (resp.statusCode >= 200 && resp.statusCode < 300) {
        final json = jsonDecode(resp.body) as Map<String, dynamic>;
        // If server returns error text even with 2xx
        if (json['isSuccess'] == false) {
          final serverErr = ErrorCodes.messageFromBody(json);
          otpError = serverErr;
          _showToast(serverErr);
        }
        final accessToken = json['access_token'] as String?;
        final deviceId = json['device_id'] as String?;
        final userId = json['user_id'] as String?;
        if (accessToken != null && deviceId != null && userId != null) {
          // Initialize Matrix client with provided credentials
          final matrix = Matrix.of(context);
          final client = await matrix.getLoginClient();
          try {
            final hs = AppConfig.defaultHomeserverUri;
            // Set explicitly; do not call checkHomeserver to avoid precondition loops
            client.homeserver = hs;

            // Validate required fields to avoid precondition errors
            if (accessToken.isEmpty || deviceId.isEmpty || userId.isEmpty) {
              throw Exception(
                'Precondition failed: missing required credentials. accessToken: ${accessToken.isNotEmpty}, deviceId: ${deviceId.isNotEmpty}, userId: ${userId.isNotEmpty}',
              );
            }

            await client.init(
              newToken: accessToken,
              newDeviceID: deviceId,
              newUserID: userId,
              newHomeserver: hs,
              newDeviceName: PlatformInfos.clientName,
              waitForFirstSync: false,
              waitUntilLoadCompletedLoaded: false,
            );
            // On success, clear any previous error
            otpError = null;
          } on MatrixException catch (e) {
            otpError = e.errorMessage;
            _showToast(e.toString());
          } catch (e) {
            otpError = e.toString();
            _showToast('Init error: $e');
          }
        } else {
          final serverErr = (json['error'] as String?) ?? 'پاسخ نامعتبر از سرور';
          otpError = serverErr;
          _showToast(serverErr);
        }
      } else {
        // Try to show server error message
        try {
          final body = jsonDecode(resp.body) as Map<String, dynamic>;
          final err = ErrorCodes.messageFromBody(body);
          otpError = err;
          _showToast(err);
        } catch (_) {
          otpError = 'خطا: ${resp.statusCode}';
          _showToast(otpError!);
        }
      }
    } catch (e) {
      otpError = e.toString();
      _showToast(otpError!);
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  // For OTP flow, we don't need .well-known checks
  void checkWellKnownWithCoolDown(String _) {}

  void passwordForgotten() async {
    final input = await showTextInputDialog(
      useRootNavigator: false,
      context: context,
      title: L10n.of(context).passwordForgotten,
      message: L10n.of(context).enterAnEmailAddress,
      okLabel: L10n.of(context).ok,
      cancelLabel: L10n.of(context).cancel,
      hintText: 'شماره موبایل خودرا وارد کنید',
      keyboardType: TextInputType.phone,
    );
    if (input == null) return;
    final clientSecret = DateTime.now().millisecondsSinceEpoch.toString();
    final response = await showFutureLoadingDialog(
      context: context,
      future: () => widget.client.requestTokenToResetPasswordMSISDN(
        clientSecret,
        'IR',
        input,
        sendAttempt++,
      ),
    );
    if (response.error != null) return;
    final password = await showTextInputDialog(
      useRootNavigator: false,
      context: context,
      title: L10n.of(context).passwordForgotten,
      message: L10n.of(context).chooseAStrongPassword,
      okLabel: L10n.of(context).ok,
      cancelLabel: L10n.of(context).cancel,
      hintText: '******',
      obscureText: true,
      minLines: 1,
      maxLines: 1,
    );
    if (password == null) return;
    final ok = await showOkAlertDialog(
      useRootNavigator: false,
      context: context,
      title: L10n.of(context).weSentYouAnEmail,
      message: L10n.of(context).pleaseClickOnLink,
      okLabel: L10n.of(context).iHaveClickedOnLink,
    );
    if (ok != OkCancelResult.ok) return;
    final data = <String, dynamic>{
      'new_password': password,
      'logout_devices': false,
      "auth": AuthenticationThreePidCreds(
        type: AuthenticationTypes.emailIdentity,
        threepidCreds: ThreepidCreds(
          sid: response.result!.sid,
          clientSecret: clientSecret,
        ),
      ).toJson(),
    };
    final success = await showFutureLoadingDialog(
      context: context,
      future: () => widget.client.request(
        RequestType.POST,
        '/client/v3/account/password',
        data: data,
      ),
    );
    if (success.error == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(L10n.of(context).passwordHasBeenChanged)),
      );
      phoneController.text = input;
    }
  }

  static int sendAttempt = 0;

  @override
  void dispose() {
    _resendTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LoginView(this);
}

extension on String {
  static final RegExp _phoneRegex =
      RegExp(r'^[+]*[(]{0,1}[0-9]{1,4}[)]{0,1}[-\s\./0-9]*$');

  bool get isPhoneNumber => _phoneRegex.hasMatch(this);
}
