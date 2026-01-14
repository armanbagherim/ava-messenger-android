import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:matrix/matrix.dart';
import 'package:url_launcher/url_launcher_string.dart';

import 'package:fluffychat/config/app_config.dart';
import 'package:fluffychat/l10n/l10n.dart';
import 'package:fluffychat/widgets/adaptive_dialogs/show_ok_cancel_alert_dialog.dart';
import 'package:fluffychat/widgets/avatar.dart';
import 'package:fluffychat/widgets/matrix.dart';
import '../../utils/fluffy_share.dart';
import 'chat_list.dart';

class ClientChooserButton extends StatelessWidget {
  final ChatListController controller;

  const ClientChooserButton(this.controller, {super.key});

  void _showAccountBottomSheet(BuildContext context) {
    final matrix = Matrix.of(context);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        minChildSize: 0.4,
        maxChildSize: 0.95,
        builder: (_, scrollController) => Material(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          child: SafeArea(
            child: Column(
              children: [
                // Drag handle
                Container(
                  margin: const EdgeInsets.only(top: 12),
                  width: 40,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Theme.of(context).dividerColor.withOpacity(0.4),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
                const SizedBox(height: 12),

                // Title
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Text(
                    "حساب‌ها",
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                Expanded(
                  child: ListView(
                    controller: scrollController,
                    padding: EdgeInsets.zero, // حذف پدینگ اضافی ListView
                    
                    children: [
                      // Main actions - فاصله‌ها خیلی کم شده (حداکثر ۸-۱۰ پیکسل)
                      _buildMainActionTile(
                        context: context,
                        icon: Icons.group_add_outlined,
                        title: "ساخت گروه جدید",
                        onTap: () => context.go('/rooms/newgroup'),
                      ),
                      _buildMainActionTile(
                        context: context,
                        icon: Icons.edit_outlined,
                        title: "تنظیم وضعیت",
                        onTap: () => controller.setStatus(),
                      ),
                      _buildMainActionTile(
                        context: context,
                        icon: Icons.adaptive.share_outlined,
                        title: "دعوت از مخاطب",
                        onTap: () => FluffyShare.shareInviteLink(context),
                      ),
                      _buildMainActionTile(
                        context: context,
                        icon: Icons.archive_outlined,
                        title: "آرشیو",
                        onTap: () => context.go('/rooms/archive'),
                      ),
                      _buildMainActionTile(
                        context: context,
                        icon: Icons.settings_outlined,
                        title: "تنظیمات",
                        onTap: () => context.go('/rooms/settings'),
                      ),

                      const SizedBox(height: 8), // فاصله خیلی کم قبل از دیوایدر
                      const Divider(
                        height: 1,
                        thickness: 0.5,
                        indent: 0,
                        endIndent: 0,
                      ),

                      // Account bundles section
                      ..._buildAccountBundlesSection(context, matrix),

                      const SizedBox(height: 12),

                      // Add account button
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: FilledButton.icon(
                          onPressed: () async {
                            final consent = await showOkCancelAlertDialog(
                              context: context,
                              title: "افزودن حساب",
                              message: "چند حسابی را فعال کنید",
                              okLabel: "بعدی",
                              cancelLabel: "انصراف",
                            );
                            if (consent == OkCancelResult.ok) {
                              Navigator.of(context).pop();
                              context.go('/rooms/settings/addaccount');
                            }
                          },
                          icon: const Icon(Icons.person_add_outlined),
                          label: const Text("افزودن حساب"),
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(double.infinity, 52),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 12),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildAccountBundlesSection(
    BuildContext context,
    MatrixState matrix,
  ) {
    final bundles = matrix.accountBundles.keys.toList()
      ..sort(
        (a, b) => a!.isValidMatrixId == b!.isValidMatrixId
            ? 0
            : a.isValidMatrixId && !b.isValidMatrixId
            ? -1
            : 1,
      );

    var widgets = <Widget>[];

    for (final bundle in bundles) {
      final clients = matrix.accountBundles[bundle]!
          .whereType<Client>()
          .where((client) => client.isLogged())
          .toList();

      if (clients.isEmpty) continue;

      // Bundle header با فاصله خیلی کم
      if (matrix.accountBundles[bundle]!.length != 1 ||
          matrix.accountBundles[bundle]!.single!.userID != bundle) {
        widgets.add(
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Text(
              bundle!,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        );
      }

      // Account items
      for (final client in clients) {
        widgets.add(
          FutureBuilder<Profile?>(
            future: client.fetchOwnProfile(),
            builder: (context, snapshot) {
              final profile = snapshot.data;
              final displayName =
                  profile?.displayName ?? client.userID!.localpart!;
              final avatarUri = profile?.avatarUrl;

              final isActive = matrix.client.clientName == client.clientName;

              return ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 0, // کاملاً حذف فاصله عمودی داخلی
                ),
                minLeadingWidth: 40,
                horizontalTitleGap: 12,
                leading: Avatar(
                  mxContent: avatarUri,
                  name: displayName,
                  size: 40,
                ),
                title: Text(
                  displayName,
                  style: TextStyle(
                    fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                    color: isActive
                        ? Theme.of(context).colorScheme.primary
                        : null,
                  ),
                ),
                subtitle: Text(
                  client.userID!,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                trailing: isActive
                    ? Icon(
                        Icons.check_circle,
                        color: Theme.of(context).colorScheme.primary,
                      )
                    : IconButton(
                        icon: const Icon(Icons.edit_outlined, size: 20),
                        onPressed: () => controller.editBundlesForAccount(
                          client.userID,
                          bundle,
                        ),
                      ),
                onTap: () {
                  if (!isActive) {
                    controller.setActiveClient(client);
                  }
                  Navigator.of(context).pop();
                },
              );
            },
          ),
        );
      }
    }

    return widgets;
  }

  Widget _buildMainActionTile({
    required BuildContext context,
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 24,
        vertical: 0,
      ), // حذف کامل فاصله عمودی
      minLeadingWidth: 40,
      horizontalTitleGap: 10,
      minTileHeight: 10,
      leading: Icon(icon),
      title: Text(title),
      onTap: () {
        Navigator.of(context).pop();
        onTap();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final matrix = Matrix.of(context);

    return FutureBuilder<Profile>(
      future: matrix.client.isLogged() ? matrix.client.fetchOwnProfile() : null,
      builder: (context, snapshot) {
        final profile = snapshot.data;
        final displayName =
            profile?.displayName ?? matrix.client.userID?.localpart;

        return Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(99),
            onTap: () => _showAccountBottomSheet(context),
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Avatar(
                mxContent: profile?.avatarUrl,
                name: displayName,
                size: 32,
              ),
            ),
          ),
        );
      },
    );
  }
}
