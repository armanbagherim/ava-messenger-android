import 'package:fluffychat/pages/chat_details/chat_details.dart';
import 'package:flutter/material.dart';

import 'package:flutter_linkify/flutter_linkify.dart';
import 'package:go_router/go_router.dart';
import 'package:matrix/matrix.dart';

import 'package:fluffychat/l10n/l10n.dart';
import 'package:fluffychat/pages/chat_details/participant_list_item.dart';
import 'package:fluffychat/utils/fluffy_share.dart';
import 'package:fluffychat/utils/matrix_sdk_extensions/matrix_locals.dart';
import 'package:fluffychat/widgets/avatar.dart';
import 'package:fluffychat/widgets/chat_settings_popup_menu.dart';
import 'package:fluffychat/widgets/layouts/max_width_body.dart';
import 'package:fluffychat/widgets/matrix.dart';
import '../../utils/url_launcher.dart';
import '../../widgets/mxc_image_viewer.dart';
import '../../widgets/qr_code_viewer.dart';

class ChatDetailsView extends StatelessWidget {
  final ChatDetailsController controller;

  const ChatDetailsView(this.controller, {super.key});

  Widget _buildCardTile({
    required BuildContext context,
    required IconData icon,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    final theme = Theme.of(context);
    return Card(
      elevation: 1.5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 10,
        ),
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: isDestructive
                ? Colors.red.withOpacity(0.1)
                : theme.colorScheme.primary.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            color: isDestructive ? Colors.red : theme.colorScheme.primary,
            size: 24,
          ),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontSize: 15.5,
            fontWeight: FontWeight.w600,
            color: null,
          ),
        ),
        subtitle: subtitle != null
            ? Text(subtitle, style: const TextStyle(fontSize: 13.5))
            : null,
        trailing: const Icon(Icons.chevron_right_rounded, size: 22),
        onTap: onTap,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final room = Matrix.of(context).client.getRoomById(controller.roomId!);

    if (room == null) {
      return Scaffold(
        appBar: AppBar(title: Text(L10n.of(context).oopsSomethingWentWrong)),
        body: Center(
          child: Text(L10n.of(context).youAreNoLongerParticipatingInThisChat),
        ),
      );
    }

    final directChatMatrixID = room.directChatMatrixID;
    final roomAvatar = room.avatar;

    return StreamBuilder(
      stream: room.client.onRoomState.stream.where(
        (update) => update.roomId == room.id,
      ),
      builder: (context, snapshot) {
        var members = room.getParticipants().toList()
          ..sort((b, a) => a.powerLevel.compareTo(b.powerLevel));
        members = members.take(10).toList();
        final actualMembersCount =
            (room.summary.mInvitedMemberCount ?? 0) +
            (room.summary.mJoinedMemberCount ?? 0);
        final canRequestMoreMembers = members.length < actualMembersCount;
        final displayname = room.getLocalizedDisplayname(
          MatrixLocals(L10n.of(context)),
        );

        return Scaffold(
          backgroundColor: theme.colorScheme.surface,
          appBar: AppBar(
            leading:
                controller.widget.embeddedCloseButton ?? const CloseButton(),
            title: Text(L10n.of(context).chatDetails),
            centerTitle: true,
            elevation: 0,
            backgroundColor: Colors.transparent,
            actions: [
              if (room.canonicalAlias.isNotEmpty || directChatMatrixID != null)
                IconButton(
                  tooltip: L10n.of(context).share,
                  icon: const Icon(Icons.qr_code_rounded),
                  onPressed: () => showQrCodeViewer(
                    context,
                    room.canonicalAlias.isNotEmpty
                        ? room.canonicalAlias
                        : directChatMatrixID!,
                  ),
                ),
              if (controller.widget.embeddedCloseButton == null)
                ChatSettingsPopupMenu(room, false),
            ],
          ),
          body: MaxWidthBody(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 8),
              child: Column(
                children: [
                  // هدر با اندازه مناسب‌تر
                  Center(
                    child: Column(
                      children: [
                        Stack(
                          alignment: Alignment.bottomRight,
                          children: [
                            GestureDetector(
                              onTap: roomAvatar != null
                                  ? () => showDialog(
                                      context: context,
                                      builder: (_) =>
                                          MxcImageViewer(roomAvatar!),
                                    )
                                  : null,
                              child: Hero(
                                tag:
                                    controller.widget.embeddedCloseButton !=
                                        null
                                    ? 'embedded_content_banner'
                                    : 'content_banner',
                                child: Avatar(
                                  mxContent: roomAvatar,
                                  name: displayname,
                                  size:
                                      Avatar.defaultSize *
                                      2.8, // کوچکتر از 3.5 قبلی
                                ),
                              ),
                            ),
                            if (!room.isDirectChat &&
                                room.canChangeStateEvent(EventTypes.RoomAvatar))
                              FloatingActionButton.small(
                                onPressed: controller.setAvatarAction,
                                heroTag: null,
                                backgroundColor: theme.colorScheme.primary,
                                child: const Icon(
                                  Icons.camera_alt_outlined,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        Text(
                          displayname,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: null,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 10),
                        if (!room.isDirectChat)
                          GestureDetector(
                            onTap: () => context.push(
                              '/rooms/${controller.roomId}/details/members',
                            ),
                            child: Text(
                              L10n.of(
                                context,
                              ).countParticipants(actualMembersCount),
                              style: const TextStyle(fontSize: 15, color: null),
                            ),
                          ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 32),

                  // توضیحات چت — اندازه کوچکتر و جمع‌وجورتر
                  if (room.canChangeStateEvent(EventTypes.RoomTopic) ||
                      room.topic.isNotEmpty)
                    Card(
                      elevation: 1.5,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      margin: const EdgeInsets.symmetric(horizontal: 16),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  L10n.of(context).chatDescription,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: null,
                                  ),
                                ),
                                if (room.canChangeStateEvent(
                                  EventTypes.RoomTopic,
                                ))
                                  IconButton(
                                    onPressed: controller.setTopicAction,
                                    tooltip: L10n.of(
                                      context,
                                    ).setChatDescription,
                                    icon: const Icon(
                                      Icons.edit_outlined,
                                      size: 20,
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            SelectableLinkify(
                              text: room.topic.isEmpty
                                  ? L10n.of(context).noChatDescriptionYet
                                  : room.topic,
                              style: const TextStyle(
                                fontSize: 14,
                                fontStyle: null,
                                color: null,
                              ),
                              linkStyle: const TextStyle(
                                color: Colors.blueAccent,
                              ),
                              onOpen: (url) =>
                                  UrlLauncher(context, url.url).launchUrl(),
                              options: const LinkifyOptions(humanize: false),
                            ),
                          ],
                        ),
                      ),
                    ),

                  const SizedBox(height: 28),

                  // گزینه‌های دسترسی و مجوزها
                  if (!room.isDirectChat) ...[
                    _buildCardTile(
                      context: context,
                      icon: Icons.admin_panel_settings_outlined,
                      title: L10n.of(context).accessAndVisibility,
                      subtitle: L10n.of(context).accessAndVisibilityDescription,
                      onTap: () =>
                          context.push('/rooms/${room.id}/details/access'),
                    ),
                    _buildCardTile(
                      context: context,
                      icon: Icons.tune_outlined,
                      title: L10n.of(context).chatPermissions,
                      subtitle: L10n.of(context).whoCanPerformWhichAction,
                      onTap: () =>
                          context.push('/rooms/${room.id}/details/permissions'),
                    ),
                    if (room.canInvite)
                      _buildCardTile(
                        context: context,
                        icon: Icons.person_add_outlined,
                        title: L10n.of(context).inviteContact,
                        onTap: () => context.go('/rooms/${room.id}/invite'),
                      ),
                  ],

                  const SizedBox(height: 28),

                  // لیست اعضا
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      L10n.of(context).countParticipants(actualMembersCount),
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: null,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...members.map((user) => ParticipantListItem(user)).toList(),

                  if (canRequestMoreMembers)
                    _buildCardTile(
                      context: context,
                      icon: Icons.group_outlined,
                      title: L10n.of(context).loadCountMoreParticipants(
                        actualMembersCount - members.length,
                      ),
                      onTap: () => context.push(
                        '/rooms/${controller.roomId!}/details/members',
                      ),
                    ),

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
