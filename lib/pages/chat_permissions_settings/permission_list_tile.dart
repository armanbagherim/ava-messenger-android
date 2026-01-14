import 'package:flutter/material.dart';

import 'package:matrix/matrix.dart';

import 'package:fluffychat/config/app_config.dart';
import 'package:fluffychat/l10n/l10n.dart';

class PermissionsListTile extends StatelessWidget {
  final String permissionKey;
  final int permission;
  final String? category;
  final void Function(int? level)? onChanged;
  final bool canEdit;

  const PermissionsListTile({
    super.key,
    required this.permissionKey,
    required this.permission,
    this.category,
    required this.onChanged,
    required this.canEdit,
  });

  String getLocalizedPowerLevelString(BuildContext context) {
    if (category == null) {
      switch (permissionKey) {
        case 'users_default':
          return 'سطح پیش‌فرض کاربران';
        case 'events_default':
          return 'ارسال پیام';
        case 'state_default':
          return 'تغییر تنظیمات کلی چت';
        case 'ban':
          return 'مسدود کردن از چت';
        case 'kick':
          return 'اخراج از چت';
        case 'redact':
          return 'حذف پیام';
        case 'invite':
          return 'دعوت کاربران دیگر';
      }
    } else if (category == 'notifications') {
      switch (permissionKey) {
        case 'rooms':
          return 'ارسال اعلان چت';
      }
    } else if (category == 'events') {
      switch (permissionKey) {
        case EventTypes.RoomName:
          return 'تغییر نام چت';
        case EventTypes.RoomTopic:
          return 'تغییر توضیحات چت';
        case EventTypes.RoomPowerLevels:
          return 'تغییر مجوزهای چت';
        case EventTypes.HistoryVisibility:
          return 'تغییر دیده شدن تاریخچه چت';
        case EventTypes.RoomCanonicalAlias:
          return 'تغییر نام مستعار اصلی چت';
        case EventTypes.RoomAvatar:
          return 'ویرایش آواتار چت';
        case EventTypes.RoomTombstone:
          return 'جایگزینی چت با نسخه جدیدتر';
        case EventTypes.Encryption:
          return 'فعال کردن رمزنگاری';
        case 'm.room.server_acl':
          return 'ویرایش سرورهای مسدود شده';
      }
    }
    return permissionKey;
  }

  String _getLevelLabel(BuildContext context, int? level) {
    if (level == null) return 'سفارشی';
    if (level >= 100) return 'مدیر ($level)';
    if (level >= 50) return 'مدیر ($level)';
    return 'کاربر ($level)';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // رنگ پس‌زمینه بر اساس سطح (برای dropdown)
    final Color backgroundColor = permission >= 100
        ? Colors.orange.withOpacity(0.15)
        : permission >= 50
        ? Colors.blue.withOpacity(0.15)
        : Colors.green.withOpacity(0.15);

    // رنگ متن سطح
    final Color levelColor = permission >= 100
        ? Colors.orange
        : permission >= 50
        ? Colors.blue
        : Colors.green;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white, // بک‌گراند سفید
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: Colors.grey[300]!,
          width: 1,
        ), // بوردر خاکستری ۱ پیکسل
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 10,
        ),
        title: Text(
          getLocalizedPowerLevelString(context),
          style: const TextStyle(
            fontSize: 14.5,
            fontWeight: FontWeight.w500,
          ), // متن کوچکتر و کمتر bold
        ),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: levelColor.withOpacity(0.4), width: 1),
          ),
          child: DropdownButton<int?>(
            value: permission,
            underline: const SizedBox.shrink(),
            icon: Icon(Icons.arrow_drop_down, color: levelColor, size: 20),
            dropdownColor: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(12),
            style: TextStyle(
              color: levelColor,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
            onChanged: canEdit ? onChanged : null,
            items: [
              DropdownMenuItem<int?>(
                value: 0,
                child: Text(_getLevelLabel(context, 0)),
              ),
              DropdownMenuItem<int?>(
                value: 50,
                child: Text(_getLevelLabel(context, 50)),
              ),
              DropdownMenuItem<int?>(
                value: 100,
                child: Text(_getLevelLabel(context, 100)),
              ),
              DropdownMenuItem<int?>(value: null, child: const Text('سفارشی')),
            ],
          ),
        ),
      ),
    );
  }
}
