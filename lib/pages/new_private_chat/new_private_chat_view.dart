import 'package:flutter/material.dart';

import 'package:go_router/go_router.dart';
import 'package:matrix/matrix.dart';
import 'package:pretty_qr_code/pretty_qr_code.dart';

import 'package:fluffychat/config/app_config.dart';
import 'package:fluffychat/config/themes.dart';
import 'package:fluffychat/l10n/l10n.dart';
import 'package:fluffychat/pages/new_private_chat/new_private_chat.dart';
import 'package:fluffychat/utils/localized_exception_extension.dart';
import 'package:fluffychat/utils/platform_infos.dart';
import 'package:fluffychat/utils/url_launcher.dart';
import 'package:fluffychat/widgets/avatar.dart';
import 'package:fluffychat/widgets/layouts/max_width_body.dart';
import 'package:fluffychat/widgets/matrix.dart';
import '../../widgets/qr_code_viewer.dart';

class NewPrivateChatView extends StatelessWidget {
  final NewPrivateChatController controller;

  const NewPrivateChatView(this.controller, {super.key});

  // متد برای نمایش QR کد در BottomSheet
  void _showQrBottomSheet(
    BuildContext context,
    String userId,
    ThemeData theme,
  ) {
    final colorScheme = theme.colorScheme;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(24, 32, 24, 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 60,
              height: 5,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'QR کد من',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: colorScheme.primary,
              ),
            ),
            const SizedBox(height: 20),
            GestureDetector(
              onTap: () => showQrCodeViewer(context, userId),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: colorScheme.primary, width: 3),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 16,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: PrettyQrView.data(
                  data: 'https://matrix.to/#/$userId',
                  
                  decoration: PrettyQrDecoration(

                    shape: PrettyQrSmoothSymbol(
                      roundFactor: 1,
                      color: colorScheme.primary,
                    ),
                    background: Colors.white,
                  ),
                  errorCorrectLevel: QrErrorCorrectLevel.H,
                   // اندازه responsive
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'این QR کد را اسکن کنید تا با من چت کنید',
              style: TextStyle(
                fontSize: 14,
                color: colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                
                onPressed: () => Navigator.pop(context),
                child: const Text('بستن'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final userId = Matrix.of(context).client.userID!;

    final searchResponse = controller.searchResponse;

    // رنگ‌های پاستیلی ملایم
    const pastelBlue = Color(0xFFA0D8EF);
    const pastelGreen = Color(0xFFB8E6B8);
    const pastelPurple = Color(0xFFD7B8E6);

    // رنگ بوردر خاکستری روشن
    const lightBorder = Color(0xFFEEEEEE);

    return Scaffold(
      appBar: AppBar(
        title: Text(L10n.of(context).newChat),
        centerTitle: false,
        elevation: 0,
        backgroundColor: theme.scaffoldBackgroundColor,
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline),
            onPressed: UrlLauncher(
              context,
              AppConfig.startChatTutorial,
            ).launchUrl,
          ),
        ],
      ),
      body: Column(
        children: [
          // جستجو با پدینگ خیلی کم
          Container(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            color: theme.scaffoldBackgroundColor,
            child: TextField(
              controller: controller.controller,
              onChanged: controller.searchUsers,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: L10n.of(context).searchForUsers,
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(28),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                prefixIcon: searchResponse == null
                    ? const Icon(Icons.search_rounded)
                    : FutureBuilder(
                        future: searchResponse,
                        builder: (context, snapshot) {
                          if (snapshot.connectionState !=
                              ConnectionState.done) {
                            return const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            );
                          }
                          return const Icon(Icons.search_rounded);
                        },
                      ),
                suffixIcon: controller.controller.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded),
                        onPressed: () {
                          controller.controller.clear();
                          controller.searchUsers();
                        },
                      )
                    : null,
              ),
            ),
          ),

          Expanded(
            child: AnimatedSwitcher(
              duration: FluffyThemes.animationDuration,
              key: ValueKey(searchResponse),
              child: searchResponse == null
                  ? _buildCompactInitial(
                      context,
                      theme,
                      userId,
                      lightBorder,
                      pastelBlue,
                      pastelGreen,
                      pastelPurple,
                    )
                  : _buildCompactSearchResults(
                      context,
                      theme,
                      searchResponse,
                      lightBorder,
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompactInitial(
    BuildContext context,
    ThemeData theme,
    String userId,
    Color lightBorder,
    Color pastelBlue,
    Color pastelGreen,
    Color pastelPurple,
  ) {
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.all(15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 4),
            
          // کادر آیدی کاربر + دکمه نمایش QR (بدون نمایش مستقیم QR)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: lightBorder, width: 1),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  L10n.of(context).yourGlobalUserIdIs,
                  style: TextStyle(
                    color: colorScheme.onSurfaceVariant,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 4),
                SelectableText(
                  userId,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => _showQrBottomSheet(context, userId, theme),
                    icon: const Icon(Icons.visibility_rounded, size: 18),
                    label: const Text(
                      'نمایش QR کد من',
                      style: TextStyle(fontSize: 13),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: lightBorder, width: 1),
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
            
          const SizedBox(height: 12),
            
          // گزینه‌های سریع
          _pastelActionItem(
            icon: Icons.group_add_rounded,
            label: 'ساخت گروه / کانال',
            backgroundColor: pastelGreen,
            borderColor: lightBorder,
            onTap: () => context.go('/rooms/newgroup'),
          ),
          const SizedBox(height: 10),
          _pastelActionItem(
            icon: Icons.share_rounded,
            label: 'دعوت از دوستان',
            backgroundColor: pastelBlue,
            borderColor: lightBorder,
            onTap: controller.inviteAction,
          ),
          if (PlatformInfos.isMobile) ...[
            const SizedBox(height: 10),
            _pastelActionItem(
              icon: Icons.qr_code_scanner_rounded,
              label: 'پیدا کردن کاربر با QR کد',
              backgroundColor: pastelPurple,
              borderColor: lightBorder,
              onTap: controller.openScannerAction,
            ),
          ],
            
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _pastelActionItem({
    required IconData icon,
    required String label,
    required Color backgroundColor,
    required Color borderColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(25),
          border: Border.all(color: borderColor, width: 1),
        ),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: backgroundColor,
                borderRadius: BorderRadius.circular(25),
              ),
              child: Icon(icon, color: Colors.white, size: 26),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              size: 26,
              color: Colors.grey[600],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCompactSearchResults(
    BuildContext context,
    ThemeData theme,
    Future<dynamic>? searchResponse,
    Color lightBorder,
  ) {
    final colorScheme = theme.colorScheme;

    return FutureBuilder<dynamic>(
      future: searchResponse,
      builder: (context, snapshot) {
        final result = snapshot.data;
        final error = snapshot.error;

        if (error != null) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.error_outline, size: 48, color: colorScheme.error),
                const SizedBox(height: 12),
                Text(
                  error.toLocalizedString(context),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: controller.searchUsers,
                  icon: const Icon(Icons.refresh_rounded),
                  label: Text(L10n.of(context).tryAgain),
                ),
              ],
            ),
          );
        }

        if (result == null) {
          return const Center(child: CircularProgressIndicator());
        }

        if (result.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.search_off_rounded,
                  size: 64,
                  color: colorScheme.outline,
                ),
                const SizedBox(height: 12),
                Text(
                  L10n.of(
                    context,
                  ).noUsersFoundWithQuery(controller.controller.text),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          itemCount: result.length,
          itemBuilder: (context, i) {
            final contact = result[i];
            final displayname =
                contact.displayName ?? (contact.id?.localpart ?? contact.id);

            return Container(
              margin: const EdgeInsets.symmetric(vertical: 5),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: lightBorder, width: 1),
              ),
              child: ListTile(
                leading: Avatar(
                  mxContent: contact.avatarUrl,
                  name: displayname,
                  presenceUserId: contact.id,
                  size: 48,
                ),
                title: Text(
                  displayname,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  contact.id ?? '',
                  style: TextStyle(
                    fontSize: 13,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                onTap: () => controller.openUserModal(contact),
              ),
            );
          },
        );
      },
    );
  }
}
