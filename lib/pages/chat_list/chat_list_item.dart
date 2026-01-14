import 'package:flutter/material.dart';

import 'package:matrix/matrix.dart';
import 'package:fluffychat/config/app_config.dart';
import 'package:fluffychat/l10n/l10n.dart';
import 'package:fluffychat/pages/chat_list/unread_bubble.dart';
import 'package:fluffychat/utils/matrix_sdk_extensions/matrix_locals.dart';
import 'package:fluffychat/utils/room_status_extension.dart';
import 'package:fluffychat/widgets/adaptive_dialogs/show_ok_cancel_alert_dialog.dart';
import 'package:fluffychat/widgets/future_loading_dialog.dart';
import 'package:fluffychat/widgets/hover_builder.dart';
import '../../config/themes.dart';
import '../../utils/date_time_extension.dart';
import '../../widgets/avatar.dart';

enum ArchivedRoomAction { delete, rejoin }

class ChatListItem extends StatelessWidget {
  final Room room;
  final Room? space;
  final bool activeChat;
  final void Function(BuildContext context)? onLongPress;
  final void Function()? onForget;
  final void Function() onTap;
  final String? filter;

  const ChatListItem(
    this.room, {
    this.activeChat = false,
    required this.onTap,
    this.onLongPress,
    this.onForget,
    this.filter,
    this.space,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final isMuted = room.pushRuleState != PushRuleState.notify;
    final typingText = room.getLocalizedTypingText(context);
    final lastEvent = room.lastEvent;
    final ownMessage = lastEvent?.senderId == room.client.userID;
    final unread = room.isUnread;
    final directChatMatrixId = room.directChatMatrixID;
    final isDirectChat = directChatMatrixId != null;
    final hasNotifications = room.notificationCount > 0;
    final displayname = room.getLocalizedDisplayname(
      MatrixLocals(L10n.of(context)),
    );
    final filter = this.filter;
    if (filter != null &&
        !displayname.toLowerCase().contains(filter.toLowerCase())) {
      return const SizedBox.shrink();
    }

    final space = this.space;

    return Column(
      children: [
        Material(
          color: activeChat
              ? colorScheme.primaryContainer.withOpacity(0.15)
              : Colors.transparent,
          child: InkWell(
            onTap: onTap,
            onLongPress: () => onLongPress?.call(context),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 10,
              ), // پدینگ عمودی کمتر برای جمع‌وجورتر شدن
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // آواتار کوچکتر و ساده‌تر
                  _buildAvatarSection(context, theme, space),

                  const SizedBox(width: 12),

                  // محتوای اصلی
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buildTitleRow(
                          context,
                          theme,
                          unread,
                          hasNotifications,
                          isMuted,
                        ),
                        const SizedBox(height: 4),
                        _buildMessagePreview(
                          context,
                          theme,
                          unread,
                          typingText,
                          ownMessage,
                          isDirectChat,
                          directChatMatrixId,
                        ),
                      ],
                    ),
                  ),

                  // بخش راست (زمان + دکمه)
                  _buildRightSection(context, theme, activeChat),
                ],
              ),
            ),
          ),
        ),

        // خط جداکننده خیلی نازک و ملایم زیر هر آیتم
        Divider(
          height: 1,
          thickness: 1,
          indent:
              80, // شروع از زیر آواتار (آواتار 56px + فاصله 12px + کمی حاشیه)
          endIndent: 16,
          color: colorScheme.outline.withOpacity(0.1),
        ),
      ],
    );
  }

  Widget _buildAvatarSection(
    BuildContext context,
    ThemeData theme,
    Room? space,
  ) {
    final colorScheme = theme.colorScheme;
    final displayname = room.getLocalizedDisplayname(
      MatrixLocals(L10n.of(context)),
    );
    final directChatMatrixId = room.directChatMatrixID;

    return SizedBox(
      width: 48, // کوچکتر از قبل
      height: 48,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // آواتار اصلی روم
          Avatar(
            mxContent: room.avatar,
            name: displayname,
            size: space != null ? 36 : 48,
            presenceUserId: directChatMatrixId,
          ),

          // آواتار اسپیس (کوچک بالای اصلی)
          if (space != null)
            Positioned(
              top: -4,
              left: -4,
              child: Avatar(
                mxContent: space.avatar,
                name: space.getLocalizedDisplayname(),
                size: 28,
              ),
            ),

          // نشانگر وضعیت
          Positioned(top: -6, right: -6, child: _buildStatusIndicator(context)),
        ],
      ),
    );
  }

  Widget _buildStatusIndicator(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    if (room.membership == Membership.invite) {
      return Container(
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: colorScheme.primary,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 2),
        ),
        child: const Icon(Icons.person_add, color: Colors.white, size: 10),
      );
    }

    if (room.notificationCount > 0) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
        decoration: BoxDecoration(
          color: colorScheme.primary,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.white, width: 2),
        ),
        child: Text(
          room.notificationCount > 99
              ? '99+'
              : room.notificationCount.toString(),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 9,
            fontWeight: FontWeight.bold,
          ),
        ),
      );
    }

    return const SizedBox.shrink();
  }

  Widget _buildTitleRow(
    BuildContext context,
    ThemeData theme,
    bool unread,
    bool hasNotifications,
    bool isMuted,
  ) {
    final colorScheme = theme.colorScheme;
    final displayname = room.getLocalizedDisplayname(
      MatrixLocals(L10n.of(context)),
    );

    return Row(
      children: [
        Expanded(
          child: Text(
            displayname,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontWeight: unread || room.hasNewMessages
                  ? FontWeight.w600
                  : FontWeight.w500,
              fontSize: 15,
              color: colorScheme.onSurface,
            ),
          ),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isMuted)
              Icon(
                Icons.notifications_off_outlined,
                size: 16,
                color: colorScheme.onSurfaceVariant,
              ),
            if (room.isFavourite)
              Icon(Icons.push_pin, size: 16, color: colorScheme.primary),
          ],
        ),
      ],
    );
  }

  Widget _buildMessagePreview(
    BuildContext context,
    ThemeData theme,
    bool unread,
    String typingText,
    bool ownMessage,
    bool isDirectChat,
    String? directChatMatrixId,
  ) {
    final colorScheme = theme.colorScheme;
    final lastEvent = room.lastEvent;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (typingText.isNotEmpty)
          Icon(Icons.edit_outlined, size: 14, color: colorScheme.primary),

        if (typingText.isNotEmpty) const SizedBox(width: 4),

        Expanded(
          child: typingText.isNotEmpty
              ? Text(
                  typingText,
                  style: TextStyle(
                    color: colorScheme.primary,
                    fontSize: 13,
                    fontStyle: FontStyle.italic,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                )
              : room.isSpace && room.membership == Membership.join
              ? Text(
                  L10n.of(context).countChats(room.spaceChildren.length),
                  style: TextStyle(
                    color: colorScheme.onSurfaceVariant,
                    fontSize: 13,
                  ),
                )
              : FutureBuilder<String?>(
                  future: lastEvent?.calcLocalizedBody(
                    MatrixLocals(L10n.of(context)),
                    hideReply: true,
                    hideEdit: true,
                    plaintextBody: true,
                    removeMarkdown: true,
                    withSenderNamePrefix:
                        (!isDirectChat ||
                        directChatMatrixId != lastEvent.senderId),
                  ),
                  initialData: lastEvent?.calcLocalizedBodyFallback(
                    MatrixLocals(L10n.of(context)),
                    hideReply: true,
                    hideEdit: true,
                    plaintextBody: true,
                    removeMarkdown: true,
                    withSenderNamePrefix:
                        (!isDirectChat ||
                        directChatMatrixId != lastEvent.senderId),
                  ),
                  builder: (context, snapshot) => Text(
                    room.membership == Membership.invite
                        ? L10n.of(context).inviteGroupChat
                        : snapshot.data ?? L10n.of(context).noMessagesYet,
                    style: TextStyle(
                      color: unread
                          ? colorScheme.onSurface
                          : colorScheme.onSurfaceVariant,
                      fontSize: 13,
                      height: 1.3,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
        ),
      ],
    );
  }

  Widget _buildRightSection(
    BuildContext context,
    ThemeData theme,
    bool activeChat,
  ) {
    final colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (!room.isSpace && room.membership != Membership.invite)
          Text(
            room.latestEventReceivedTime.localizedTimeShort(context),
            style: TextStyle(
              fontSize: 11,
              color: colorScheme.onSurfaceVariant.withOpacity(0.8),
            ),
          ),
        const SizedBox(height: 6),

        if (onForget == null)
          room.membership == Membership.invite
              ? Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: colorScheme.errorContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.close,
                    size: 16,
                    color: colorScheme.onErrorContainer,
                  ),
                )
              : const SizedBox(width: 32)
        else
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerHighest.withOpacity(0.4),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.delete_outline_rounded,
              size: 16,
              color: colorScheme.onSurfaceVariant,
            ),
          ),
      ],
    );
  }
}
