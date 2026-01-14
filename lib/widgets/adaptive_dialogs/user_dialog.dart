import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:flutter_linkify/flutter_linkify.dart';
import 'package:go_router/go_router.dart';
import 'package:matrix/matrix.dart';

import 'package:fluffychat/config/themes.dart';
import 'package:fluffychat/utils/date_time_extension.dart';
import 'package:fluffychat/widgets/adaptive_dialogs/adaptive_dialog_action.dart';
import 'package:fluffychat/widgets/avatar.dart';
import 'package:fluffychat/widgets/presence_builder.dart';
import '../../utils/url_launcher.dart';
import '../future_loading_dialog.dart';
import '../matrix.dart';
import '../mxc_image_viewer.dart';

class UserDialog extends StatelessWidget {
  static Future<void> show({
    required BuildContext context,
    required Profile profile,
    bool noProfileWarning = false,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => UserBottomSheet(profile: profile),
    );
  }

  const UserDialog({super.key});

  @override
  Widget build(BuildContext context) {
    throw UnimplementedError(
      'این ویجت دیگر استفاده نمی‌شود. از UserDialog.show() استفاده کنید که حالا BottomSheet باز می‌کند.',
    );
  }
}

class UserBottomSheet extends StatelessWidget {
  final Profile profile;

  const UserBottomSheet({required this.profile, super.key});

  @override
  Widget build(BuildContext context) {
    final client = Matrix.of(context).client;
    final theme = Theme.of(context);
    final dmRoomId = client.getDirectChatFromUserId(profile.userId);

    final displayName =
        profile.displayName ?? profile.userId.localpart ?? "کاربر";

    final avatarUrl = profile.avatarUrl;

    return DraggableScrollableSheet(
      initialChildSize: 0.65,
      minChildSize: 0.5,
      maxChildSize: 0.9,
      builder: (_, scrollController) => Material(
        color: theme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        child: SingleChildScrollView(
          controller: scrollController,
          child: Column(
            children: [
              // Drag handle
              Container(
                margin: const EdgeInsets.only(top: 12),
                width: 40,
                height: 5,
                decoration: BoxDecoration(
                  color: theme.dividerColor.withOpacity(0.4),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              const SizedBox(height: 20),

              // Avatar بزرگ
              Center(
                child: Avatar(
                  mxContent: avatarUrl,
                  name: displayName,
                  size: 96,
                  onTap: avatarUrl != null
                      ? () => showDialog(
                          context: context,
                          builder: (_) => MxcImageViewer(avatarUrl),
                        )
                      : null,
                ),
              ),
              const SizedBox(height: 16),

              // نام نمایش
              Text(
                displayName,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),

              // User ID با قابلیت کپی
              _buildCopyableUserId(context, profile.userId),

              const SizedBox(height: 16),

              // وضعیت حضور (Presence)
              PresenceBuilder(
                userId: profile.userId,
                client: client,
                builder: (context, presence) {
                  if (presence == null) return const SizedBox.shrink();

                  final currentlyActive = presence.currentlyActive == true;
                  final lastActive = presence.lastActiveTimestamp;
                  final statusMsg = presence.statusMsg;

                  return Column(
                    children: [
                      // وضعیت آنلاین/آفلاین
                      Text(
                        currentlyActive
                            ? "آنلاین"
                            : lastActive != null
                            ? "آخرین فعالیت: ${lastActive.localizedTimeShort(context)}"
                            : "آفلاین",
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: currentlyActive
                              ? Colors.green
                              : theme.textTheme.bodyMedium?.color,
                          fontWeight: currentlyActive ? FontWeight.w600 : null,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),

                      // پیام وضعیت (اگر وجود داشته باشد)
                      if (statusMsg != null && statusMsg.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 32),
                          child: SelectableLinkify(
                            text: statusMsg,
                            style: theme.textTheme.bodyMedium,
                            textAlign: TextAlign.center,
                            options: const LinkifyOptions(humanize: false),
                            linkStyle: TextStyle(
                              color: theme.colorScheme.primary,
                              decoration: TextDecoration.underline,
                            ),
                            onOpen: (link) =>
                                UrlLauncher(context, link.url).launchUrl(),
                          ),
                        ),
                    ],
                  );
                },
              ),

              const SizedBox(height: 32),

              // دکمه‌های اکشن
              if (client.userID != profile.userId) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: FilledButton.icon(
                    onPressed: () async {
                      final roomIdResult = await showFutureLoadingDialog(
                        context: context,
                        future: () => client.startDirectChat(profile.userId),
                      );
                      final roomId = roomIdResult.result;
                      if (roomId == null || !context.mounted) return;
                      Navigator.of(context).pop();
                      context.go('/rooms/$roomId');
                    },
                    icon: const Icon(Icons.message_outlined),
                    label: Text(dmRoomId == null ? "شروع گفتگو" : "ارسال پیام"),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(double.infinity, 56),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.of(context).pop();
                      context.go(
                        '/rooms/settings/security/ignorelist',
                        extra: profile.userId,
                      );
                    },
                    icon: const Icon(Icons.block_outlined),
                    label: const Text("مسدود کردن کاربر"),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 56),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      foregroundColor: theme.colorScheme.error,
                      side: BorderSide(color: theme.colorScheme.error),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],

              // دکمه بستن
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text("بستن"),
                ),
              ),

              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCopyableUserId(BuildContext context, String userId) {
    var copied = false;

    return StatefulBuilder(
      builder: (context, setState) {
        return GestureDetector(
          onTap: () {
            Clipboard.setData(ClipboardData(text: userId));
            setState(() => copied = true);
            Future.delayed(const Duration(seconds: 2), () {
              if (context.mounted) {
                setState(() => copied = false);
              }
            });
          },
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                copied ? Icons.check_circle : Icons.copy,
                size: 16,
                color: copied ? Colors.green : null,
              ),
              const SizedBox(width: 6),
              Text(
                userId,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontFamily: 'monospace',
                  color: copied ? Colors.green : null,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
