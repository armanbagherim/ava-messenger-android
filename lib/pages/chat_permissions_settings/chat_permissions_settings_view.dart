import 'package:fluffychat/pages/chat_permissions_settings/chat_permissions_settings.dart';
import 'package:flutter/material.dart';

import 'package:matrix/matrix.dart';

import 'package:fluffychat/l10n/l10n.dart';
import 'package:fluffychat/pages/chat_permissions_settings/permission_list_tile.dart';
import 'package:fluffychat/widgets/layouts/max_width_body.dart';
import 'package:fluffychat/widgets/matrix.dart';

class ChatPermissionsSettingsView extends StatelessWidget {
  final ChatPermissionsSettingsController controller;

  const ChatPermissionsSettingsView(this.controller, {super.key});

  Widget _buildSectionHeader(BuildContext context, String title) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.bold,
          color: theme.colorScheme.primary,
        ),
      ),
    );
  }

  Widget _buildInfoCard(BuildContext context) {
    return Card(
      elevation: 1.5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(
              Icons.info_outlined,
              color: Theme.of(context).colorScheme.primary,
              size: 28,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                L10n.of(context).chatPermissionsDescription,
                style: const TextStyle(fontSize: 14.5),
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

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        leading: const CloseButton(),
        title: Text(L10n.of(context).chatPermissions),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: MaxWidthBody(
        child: StreamBuilder(
          stream: controller.onChanged,
          builder: (context, _) {
            final roomId = controller.roomId;
            final room = roomId == null
                ? null
                : Matrix.of(context).client.getRoomById(roomId);
            if (room == null) {
              return Center(child: Text(L10n.of(context).noRoomsFound));
            }

            final powerLevelsContent = Map<String, Object?>.from(
              room.getState(EventTypes.RoomPowerLevels)?.content ?? {},
            );
            final powerLevels = Map<String, dynamic>.from(powerLevelsContent)
              ..removeWhere((k, v) => v is! int);
            final eventsPowerLevels = Map<String, int?>.from(
              powerLevelsContent.tryGetMap<String, int?>('events') ?? {},
            )..removeWhere((k, v) => v is! int);

            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // کارت توضیحات

                  // بخش مجوزهای اصلی
                  _buildSectionHeader(
                    context,
                    L10n.of(context).chatPermissions,
                  ),
                  ...powerLevels.entries.map(
                    (entry) => PermissionsListTile(
                      permissionKey: entry.key,
                      permission: entry.value,
                      onChanged: (level) => controller.editPowerLevel(
                        context,
                        entry.key,
                        entry.value,
                        newLevel: level,
                      ),
                      canEdit: room.canChangePowerLevel,
                    ),
                  ),

                  // بخش نوتیفیکیشن‌ها
                  _buildSectionHeader(context, L10n.of(context).notifications),
                  Builder(
                    builder: (context) {
                      const key = 'rooms';
                      final value =
                          powerLevelsContent.containsKey('notifications')
                          ? powerLevelsContent
                                    .tryGetMap<String, Object?>('notifications')
                                    ?.tryGet<int>('rooms') ??
                                0
                          : 0;
                      return PermissionsListTile(
                        permissionKey: key,
                        permission: value,
                        category: 'notifications',
                        canEdit: room.canChangePowerLevel,
                        onChanged: (level) => controller.editPowerLevel(
                          context,
                          key,
                          value,
                          newLevel: level,
                          category: 'notifications',
                        ),
                      );
                    },
                  ),

                  // بخش تنظیمات چت (events)
                  _buildSectionHeader(context, L10n.of(context).configureChat),
                  ...eventsPowerLevels.entries.map(
                    (entry) => PermissionsListTile(
                      permissionKey: entry.key,
                      category: 'events',
                      permission: entry.value ?? 0,
                      canEdit: room.canChangePowerLevel,
                      onChanged: (level) => controller.editPowerLevel(
                        context,
                        entry.key,
                        entry.value ?? 0,
                        newLevel: level,
                        category: 'events',
                      ),
                    ),
                  ),

                  const SizedBox(height: 48),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
