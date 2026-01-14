import 'dart:async';

import 'package:flutter/material.dart';

import 'package:go_router/go_router.dart';
import 'package:matrix/matrix.dart';

import 'package:fluffychat/widgets/adaptive_dialogs/show_ok_cancel_alert_dialog.dart';
import 'package:fluffychat/widgets/future_loading_dialog.dart';
import 'matrix.dart';

enum ChatPopupMenuActions { details, mute, unmute, emote, leave, search }

class ChatSettingsPopupMenu extends StatefulWidget {
  final Room room;
  final bool displayChatDetails;

  const ChatSettingsPopupMenu(this.room, this.displayChatDetails, {super.key});

  @override
  ChatSettingsPopupMenuState createState() => ChatSettingsPopupMenuState();
}

class ChatSettingsPopupMenuState extends State<ChatSettingsPopupMenu> {
  StreamSubscription? notificationChangeSub;

  @override
  void dispose() {
    notificationChangeSub?.cancel();
    super.dispose();
  }

  void goToEmoteSettings() =>
      context.push('/rooms/${widget.room.id}/details/emotes');

  void _showChatDetails() {
    if (GoRouterState.of(context).uri.path.endsWith('/details')) {
      context.go('/rooms/${widget.room.id}');
    } else {
      context.go('/rooms/${widget.room.id}/details');
    }
  }

  void _onActionSelected(ChatPopupMenuActions action) async {
    switch (action) {
      case ChatPopupMenuActions.leave:
        final confirmed = await showOkCancelAlertDialog(
          context: context,
          title: 'آیا مطمئن هستید؟',
          message: 'این چت آرشیو خواهد شد و دیگر به آن دسترسی نخواهید داشت.',
          okLabel: 'ترک چت',
          cancelLabel: 'انصراف',
          isDestructive: true,
        );
        if (confirmed != OkCancelResult.ok) return;

        final result = await showFutureLoadingDialog(
          context: context,
          future: () => widget.room.leave(),
        );
        if (result.error == null) {
          GoRouter.of(context).go('/rooms');
        }
        break;

      case ChatPopupMenuActions.mute:
        await showFutureLoadingDialog(
          context: context,
          future: () =>
              widget.room.setPushRuleState(PushRuleState.mentionsOnly),
        );
        break;

      case ChatPopupMenuActions.unmute:
        await showFutureLoadingDialog(
          context: context,
          future: () => widget.room.setPushRuleState(PushRuleState.notify),
        );
        break;

      case ChatPopupMenuActions.details:
        _showChatDetails();
        break;

      case ChatPopupMenuActions.search:
        context.go('/rooms/${widget.room.id}/search');
        break;

      case ChatPopupMenuActions.emote:
        goToEmoteSettings();
        break;
    }
  }

  void _showSettingsBottomSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      // حذف constraints برای اینکه bottom sheet بتواند تا بالا بیاید و فضای کافی داشته باشد
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.45, // شروع از اندازه متوسط
        minChildSize: 0.35,
        maxChildSize:
            0.9, // اجازه می‌دهیم تا تقریباً کل صفحه را بگیرد اگر کاربر بکشد
        snap: true,
        snapSizes: const [0.45, 0.7],
        builder: (_, controller) => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            boxShadow: [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 20,
                offset: Offset(0, -4),
              ),
            ],
          ),
          child: Column(
            children: [
              // هندل کشیدن
              Container(
                margin: const EdgeInsets.only(top: 12),
                width: 40,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              const SizedBox(height: 8),

              // عنوان
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Text(
                  'تنظیمات چت',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                  textDirection: TextDirection.rtl,
                ),
              ),
              const SizedBox(height: 12),

              // لیست گزینه‌ها در یک ListView ساده برای اسکرول داخلی اگر لازم شد (اما با فشرده‌سازی، معمولاً لازم نیست)
              Expanded(
                child: ListView(
                  controller: controller,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  children: [
                    if (widget.displayChatDetails)
                      _buildTile(
                        icon: Icons.info_outline_rounded,
                        title: 'جزئیات چت',
                        onTap: () {
                          Navigator.pop(context);
                          _onActionSelected(ChatPopupMenuActions.details);
                        },
                      ),

                    _buildTile(
                      icon: widget.room.pushRuleState == PushRuleState.notify
                          ? Icons.notifications_off_outlined
                          : Icons.notifications_on_outlined,
                      title: widget.room.pushRuleState == PushRuleState.notify
                          ? 'بی‌صدا کردن چت'
                          : 'فعال کردن اعلان‌ها',
                      onTap: () {
                        Navigator.pop(context);
                        _onActionSelected(
                          widget.room.pushRuleState == PushRuleState.notify
                              ? ChatPopupMenuActions.mute
                              : ChatPopupMenuActions.unmute,
                        );
                      },
                    ),

                    _buildTile(
                      icon: Icons.search_rounded,
                      title: 'جستجو در چت',
                      onTap: () {
                        Navigator.pop(context);
                        _onActionSelected(ChatPopupMenuActions.search);
                      },
                    ),

                    _buildTile(
                      icon: Icons.emoji_emotions_outlined,
                      title: 'تنظیمات شکلک‌ها',
                      onTap: () {
                        Navigator.pop(context);
                        _onActionSelected(ChatPopupMenuActions.emote);
                      },
                    ),

                    const Divider(
                      height: 20,
                      thickness: 0.5,
                      indent: 24,
                      endIndent: 24,
                    ),

                    _buildTile(
                      icon: Icons.exit_to_app_rounded,
                      title: 'ترک چت',
                      color: Colors.red,
                      onTap: () {
                        Navigator.pop(context);
                        _onActionSelected(ChatPopupMenuActions.leave);
                      },
                    ),

                    const SizedBox(height: 24), // فضای امن در انتها
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTile({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color? color,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 0),
      leading: Container(
        padding: const EdgeInsets.all(7),
        decoration: BoxDecoration(
          color: (color ?? Theme.of(context).colorScheme.primary).withOpacity(
            0.1,
          ),
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          color: color ?? Theme.of(context).colorScheme.primary,
          size: 21,
        ),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 15.5,
          fontWeight: FontWeight.w500,
          color: color ?? Theme.of(context).colorScheme.onSurface,
        ),
        textDirection: TextDirection.rtl,
      ),
      trailing: const Icon(Icons.chevron_right_rounded, size: 20),
      onTap: onTap,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      minVerticalPadding: 6,
    );
  }

  @override
  Widget build(BuildContext context) {
    notificationChangeSub ??= Matrix.of(context).client.onSync.stream
        .where(
          (syncUpdate) =>
              syncUpdate.accountData?.any(
                (accountData) => accountData.type == 'm.push_rules',
              ) ??
              false,
        )
        .listen((u) => setState(() {}));

    return IconButton(
      icon: const Icon(Icons.more_vert_rounded),
      onPressed: _showSettingsBottomSheet,
      tooltip: 'تنظیمات چت',
    );
  }
}
