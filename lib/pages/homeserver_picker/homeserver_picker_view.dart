import 'package:flutter/material.dart';

import 'package:fluffychat/widgets/layouts/login_scaffold.dart';
import 'package:fluffychat/widgets/matrix.dart';
import 'homeserver_picker.dart';

class HomeserverPickerView extends StatelessWidget {
  final HomeserverPickerController controller;

  const HomeserverPickerView(this.controller, {super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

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
        color: Colors.white, // بک‌گراند کاملاً سفید و ساده
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // لوگو با لودینگ گرد دور آن
              Stack(
                alignment: Alignment.center,
                children: [
                  // دایره لودینگ دور لوگو
                  SizedBox(
                    width: 180,
                    height: 180,
                    child: CircularProgressIndicator(
                      strokeWidth: 7,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        colorScheme.primary,
                      ),
                      backgroundColor: colorScheme.primary.withOpacity(0.15),
                    ),
                  ),
                  // لوگو در وسط
                  Image.asset(
                    'assets/favicon.png',
                    width: 130,
                    height: 130,
                    fit: BoxFit.contain,
                  ),
                ],
              ),
              const SizedBox(height: 80),
              // متن خیلی ساده و اختیاری (اگر نمی‌خوای حذف کن)
              // Text(
              //   'در حال بارگذاری...',
              //   style: TextStyle(
              //     fontSize: 16,
              //     color: Colors.grey[600],
              //   ),
              // ),
            ],
          ),
        ),
      ),
    );
  }
}
