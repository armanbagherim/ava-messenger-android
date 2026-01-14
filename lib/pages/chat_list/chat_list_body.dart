import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'package:matrix/matrix.dart';

import 'package:fluffychat/config/setting_keys.dart';
import 'package:fluffychat/l10n/l10n.dart';
import 'package:fluffychat/pages/chat_list/chat_list.dart';
import 'package:fluffychat/pages/chat_list/chat_list_item.dart';
import 'package:fluffychat/pages/chat_list/dummy_chat_list_item.dart';
import 'package:fluffychat/pages/chat_list/space_view.dart';
import 'package:fluffychat/pages/chat_list/status_msg_list.dart';
import 'package:fluffychat/utils/stream_extension.dart';
import 'package:fluffychat/widgets/adaptive_dialogs/public_room_dialog.dart';
import 'package:fluffychat/widgets/avatar.dart';
import '../../config/themes.dart';
import '../../widgets/adaptive_dialogs/user_dialog.dart';
import '../../widgets/matrix.dart';
import 'chat_list_header.dart';

class ChatListViewBody extends StatelessWidget {
  final ChatListController controller;

  const ChatListViewBody(this.controller, {super.key});

  // رنگ‌های ثابت برای تب‌های فیلتر (آبی پررنگ و کمرنگ)
  static const Color selectedBackground = Color(
    0xFF1976D2,
  ); // آبی پررنگ (Material Blue 700)
  static const Color selectedText = Colors.white;
  static const Color unselectedBorder = Color(
    0xFF90CAF9,
  ); // آبی کمرنگ (Material Blue 200)
  static const Color unselectedText = Color(0xFF1976D2); // آبی پررنگ برای متن
  static const Color lightBorder = Color(0xFFEEEEEE);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final client = Matrix.of(context).client;

    final activeSpace = controller.activeSpaceId;
    if (activeSpace != null) {
      return SpaceView(
        key: ValueKey(activeSpace),
        spaceId: activeSpace,
        onBack: controller.clearActiveSpace,
        onChatTab: (room) => controller.onChatTap(room),
        activeChat: controller.activeChat,
      );
    }

    final spaces = client.rooms.where((r) => r.isSpace);
    final spaceDelegateCandidates = <String, Room>{};
    for (final space in spaces) {
      for (final spaceChild in space.spaceChildren) {
        final roomId = spaceChild.roomId;
        if (roomId == null) continue;
        spaceDelegateCandidates[roomId] = space;
      }
    }

    final publicRooms = controller.roomSearchResult?.chunk
        .where((room) => room.roomType != 'm.space')
        .toList();
    final publicSpaces = controller.roomSearchResult?.chunk
        .where((room) => room.roomType == 'm.space')
        .toList();
    final userSearchResult = controller.userSearchResult;

    const dummyChatCount = 4;

    return StreamBuilder(
      key: ValueKey(client.userID.toString()),
      stream: client.onSync.stream
          .where((s) => s.hasRoomUpdate)
          .rateLimit(const Duration(seconds: 1)),
      builder: (context, _) {
        final rooms = controller.filteredRooms;

        return SafeArea(
          child: CustomScrollView(
            controller: controller.scrollController,
            slivers: [
              ChatListHeader(controller: controller),

              SliverList(
                delegate: SliverChildListDelegate([
                  if (controller.isSearchMode) ...[
                    if (publicRooms != null && publicRooms.isNotEmpty)
                      _buildSearchSectionTitle(
                        context,
                        L10n.of(context).publicRooms,
                        Icons.explore_outlined,
                      ),

                    if (publicRooms != null && publicRooms.isNotEmpty)
                      _buildHorizontalSearchList(
                        publicRooms,
                        (chunk) => showAdaptiveDialog(
                          context: context,
                          builder: (c) => PublicRoomDialog(
                            roomAlias: chunk.canonicalAlias ?? chunk.roomId,
                            chunk: chunk,
                          ),
                        ),
                      ),

                    if (publicSpaces != null && publicSpaces.isNotEmpty)
                      _buildSearchSectionTitle(
                        context,
                        L10n.of(context).publicSpaces,
                        Icons.workspaces_outlined,
                      ),

                    if (publicSpaces != null && publicSpaces.isNotEmpty)
                      _buildHorizontalSearchList(
                        publicSpaces,
                        (chunk) => showAdaptiveDialog(
                          context: context,
                          builder: (c) => PublicRoomDialog(
                            roomAlias: chunk.canonicalAlias ?? chunk.roomId,
                            chunk: chunk,
                          ),
                        ),
                      ),

                    if (userSearchResult != null &&
                        userSearchResult.results.isNotEmpty)
                      _buildSearchSectionTitle(
                        context,
                        L10n.of(context).users,
                        Icons.group_outlined,
                      ),

                    if (userSearchResult != null &&
                        userSearchResult.results.isNotEmpty)
                      _buildHorizontalSearchList(
                        userSearchResult.results,
                        (profile) =>
                            UserDialog.show(context: context, profile: profile),
                        isUser: true,
                      ),

                    _buildSearchSectionTitle(
                      context,
                      L10n.of(context).chats,
                      Icons.forum_outlined,
                    ),
                  ],

                  if (!controller.isSearchMode &&
                      AppSettings.showPresences.value)
                    GestureDetector(
                      onLongPress: controller.dismissStatusList,
                      child: StatusMessageList(
                        onStatusEdit: controller.setStatus,
                      ),
                    ),

                  // تب‌های فیلتر – با استایل جدید (radius 8، سایه نداره، بک‌گراند آبی پررنگ برای انتخاب شده، بوردر آبی کمرنگ برای غیرانتخابی)
                  if (!controller.isSearchMode)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children:
                              [
                                if (AppSettings.separateChatTypes.value)
                                  ActiveFilter.messages
                                else
                                  ActiveFilter.allChats,
                                ActiveFilter.groups,
                                ActiveFilter.unread,
                                if (spaceDelegateCandidates.isNotEmpty &&
                                    !AppSettings.displayNavigationRail.value &&
                                    !FluffyThemes.isColumnMode(context))
                                  ActiveFilter.spaces,
                              ].map((filter) {
                                final isActive =
                                    controller.activeFilter == filter;
                                return Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 4,
                                  ),
                                  child: FilterChip(
                                    label: Text(
                                      filter.toLocalizedString(context),
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: isActive
                                            ? FontWeight.w600
                                            : FontWeight.w500,
                                        color: isActive
                                            ? selectedText
                                            : unselectedText,
                                      ),
                                    ),
                                    selected: isActive,
                                    onSelected: (_) =>
                                        controller.setActiveFilter(filter),
                                    backgroundColor: isActive
                                        ? selectedBackground
                                        : Colors.transparent,
                                    selectedColor: selectedBackground,
                                    side: BorderSide(
                                      color: isActive
                                          ? selectedBackground
                                          : Colors.white,
                                      width: 1,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(
                                        10,
                                      ), // radius 8 پیکسل
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 4,
                                    ),
                                    elevation: 0, // سایه نداره
                                    shadowColor: Colors.transparent,
                                    selectedShadowColor: Colors.transparent,
                                  ),
                                );
                              }).toList(),
                        ),
                      ),
                    ),

                  if (client.prevBatch == null)
                    ...List.generate(
                      dummyChatCount,
                      (i) => DummyChatListItem(
                        opacity: (dummyChatCount - i) / dummyChatCount,
                        animate: true,
                      ),
                    ),

                  if (client.prevBatch != null &&
                      rooms.isEmpty &&
                      !controller.isSearchMode)
                    _buildEmptyState(context, client.rooms.isEmpty),
                ]),
              ),

              if (client.prevBatch != null)
                SliverList.builder(
                  itemCount: rooms.length,
                  itemBuilder: (context, i) {
                    final room = rooms[i];
                    final space = spaceDelegateCandidates[room.id];

                    return Column(
                      children: [
                        ChatListItem(
                          room,
                          space: space,
                          key: Key('chat_list_item_${room.id}'),
                          onTap: () => controller.onChatTap(room),
                          onLongPress: (context) => controller
                              .chatContextAction(room, context, space),
                          activeChat: controller.activeChat == room.id,
                        ),
                        Divider(
                          height: 1,
                          thickness: 1,
                          indent: 80,
                          endIndent: 16,
                          color: lightBorder.withOpacity(0.6),
                        ),
                      ],
                    );
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSearchSectionTitle(
    BuildContext context,
    String title,
    IconData icon,
  ) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Row(
        children: [
          Icon(
            icon,
            size: 18,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 8),
          Text(
            title,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHorizontalSearchList(
    List<dynamic> items,
    void Function(dynamic item) onTap, {
    bool isUser = false,
  }) {
    return SizedBox(
      height: 100,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: items.length,
        itemBuilder: (context, i) {
          final item = items[i];
          final String title;
          final Uri? avatarUrl;

          if (isUser) {
            title =
                item.displayName ??
                item.userId.localpart ??
                L10n.of(context).unknownDevice;
            avatarUrl = item.avatarUrl;
          } else {
            title =
                item.name ??
                item.canonicalAlias?.localpart ??
                L10n.of(context).group;
            avatarUrl = item.avatarUrl;
          }

          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: InkWell(
              onTap: () => onTap(item),
              borderRadius: BorderRadius.circular(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 8),
                  Avatar(mxContent: avatarUrl, name: title, size: 64),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: 72,
                    child: Text(
                      title,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, bool noChatsAtAll) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32.0, vertical: 48.0),
        child: Container(
          padding: const EdgeInsets.all(40),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // آیکون جدید: پیام خالی یا بدون چت
              Icon(
                CupertinoIcons.conversation_bubble,
                size: 96,
                color: Theme.of(context).colorScheme.outline.withOpacity(0.5),
              ),
              const SizedBox(height: 24),
              Text(
                noChatsAtAll
                    ? 'هنوز هیچ گفتگویی وجود ندارد'
                    : 'گفتگوی بیشتری یافت نشد',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
                textDirection: TextDirection.rtl,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
