import 'package:flutter/material.dart';

import 'package:animations/animations.dart';
import 'package:emoji_picker_flutter/locales/default_emoji_set_locale.dart';
import 'package:matrix/matrix.dart';

import 'package:fluffychat/config/setting_keys.dart';
import 'package:fluffychat/pages/chat/recording_input_row.dart';
import 'package:fluffychat/pages/chat/recording_view_model.dart';
import 'package:fluffychat/utils/other_party_can_receive.dart';
import 'package:fluffychat/utils/platform_infos.dart';
import 'package:fluffychat/widgets/avatar.dart';
import 'package:fluffychat/widgets/matrix.dart';
import '../../config/themes.dart';
import 'chat.dart'; // برای دسترسی به enum اصلی AddPopupMenuActions
import 'input_bar.dart';

class ChatInputRow extends StatelessWidget {
  final ChatController controller;

  const ChatInputRow(this.controller, {super.key});

  void _showAddBottomSheet(BuildContext context) {
    final theme = Theme.of(context);

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.5,
        minChildSize: 0.4,
        maxChildSize: 0.8,
        snap: true,
        snapSizes: const [0.5, 0.8],
        builder: (_, scrollController) => Container(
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
              const SizedBox(height: 16),

              // عنوان
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Text(
                  'افزودن محتوا',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.onSurface,
                  ),
                  textDirection: TextDirection.rtl,
                ),
              ),
              const SizedBox(height: 16),

              // لیست گزینه‌ها
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  children: [
                    if (PlatformInfos.isMobile)
                      _buildAddTile(
                        context: context,
                        icon: Icons.gps_fixed_outlined,
                        title: 'اشتراک موقعیت مکانی',
                        action: AddPopupMenuActions.location,
                      ),

                    _buildAddTile(
                      context: context,
                      icon: Icons.poll_outlined,
                      title: 'شروع نظرسنجی',
                      action: AddPopupMenuActions.poll,
                    ),

                    _buildAddTile(
                      context: context,
                      icon: Icons.photo_outlined,
                      title: 'ارسال تصویر',
                      action: AddPopupMenuActions.image,
                    ),

                    _buildAddTile(
                      context: context,
                      icon: Icons.video_camera_back_outlined,
                      title: 'ارسال ویدیو',
                      action: AddPopupMenuActions.video,
                    ),

                    _buildAddTile(
                      context: context,
                      icon: Icons.attachment_outlined,
                      title: 'ارسال فایل',
                      action: AddPopupMenuActions.file,
                    ),

                    if (PlatformInfos.isMobile) ...[
                      const Divider(
                        height: 32,
                        thickness: 0.5,
                        indent: 24,
                        endIndent: 24,
                      ),

                      _buildAddTile(
                        context: context,
                        icon: Icons.videocam_outlined,
                        title: 'ضبط ویدیو',
                        action: AddPopupMenuActions.videoCamera,
                      ),

                      _buildAddTile(
                        context: context,
                        icon: Icons.camera_alt_outlined,
                        title: 'گرفتن عکس',
                        action: AddPopupMenuActions.photoCamera,
                      ),
                    ],

                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAddTile({
    required BuildContext context,
    required IconData icon,
    required String title,
    required AddPopupMenuActions action,
  }) {
    final theme = Theme.of(context);
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 6),
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: theme.colorScheme.primary.withOpacity(0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: theme.colorScheme.primary, size: 26),
      ),
      title: Text(
        title,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        textDirection: TextDirection.rtl,
      ),
      trailing: const Icon(Icons.chevron_right_rounded, size: 22),
      onTap: () {
        Navigator.pop(context);
        controller.onAddPopupMenuButtonSelected(action);
      },
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    );
  }

  void _showAccountPickerBottomSheet(BuildContext context) {
    final clients = controller.currentRoomBundle;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.4,
        minChildSize: 0.35,
        maxChildSize: 0.7,
        builder: (_, scrollController) => Container(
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
              Container(
                margin: const EdgeInsets.only(top: 12),
                width: 40,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Text(
                  'انتخاب حساب',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                  textDirection: TextDirection.rtl,
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: ListView.builder(
                  controller: scrollController,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemCount: clients.length,
                  itemBuilder: (context, index) {
                    final client = clients[index]!;
                    return FutureBuilder<Profile>(
                      future: client.fetchOwnProfile(),
                      builder: (context, snapshot) {
                        final profile = snapshot.data;
                        return ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 4,
                          ),
                          leading: Avatar(
                            mxContent: profile?.avatarUrl,
                            name:
                                profile?.displayName ??
                                client.userID!.localpart,
                            size: 40,
                          ),
                          title: Text(
                            profile?.displayName ?? client.userID!,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                            textDirection: TextDirection.rtl,
                          ),
                          onTap: () {
                            Navigator.pop(context);
                            controller.setSendingClient(client);
                          },
                        );
                      },
                    );
                  },
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    const height = 48.0;

    if (!controller.room.otherPartyCanReceiveMessages) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Text(
            'طرف مقابل لاگین نیست',
            style: theme.textTheme.bodySmall,
            textAlign: TextAlign.center,
            textDirection: TextDirection.rtl,
          ),
        ),
      );
    }

    return RecordingViewModel(
      builder: (context, recordingViewModel) {
        if (recordingViewModel.isRecording) {
          return RecordingInputRow(
            state: recordingViewModel,
            onSend: controller.onVoiceMessageSend,
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: controller.selectMode
              ? <Widget>[
                  if (controller.selectedEvents.every(
                    (event) => event.status == EventStatus.error,
                  ))
                    SizedBox(
                      height: height,
                      child: TextButton(
                        style: TextButton.styleFrom(
                          foregroundColor: theme.colorScheme.error,
                        ),
                        onPressed: controller.deleteErrorEventsAction,
                        child: Row(
                          children: const <Widget>[
                            Icon(Icons.delete_forever_outlined),
                            Text('حذف'),
                          ],
                        ),
                      ),
                    )
                  else
                    SizedBox(
                      height: height,
                      child: TextButton(
                        onPressed: controller.forwardEventsAction,
                        child: Row(
                          children: const <Widget>[
                            Icon(Icons.keyboard_arrow_left_outlined),
                            Text('فوروارد'),
                          ],
                        ),
                      ),
                    ),
                  controller.selectedEvents.length == 1
                      ? controller.selectedEvents.first
                                .getDisplayEvent(controller.timeline!)
                                .status
                                .isSent
                            ? SizedBox(
                                height: height,
                                child: TextButton(
                                  onPressed: controller.replyAction,
                                  child: Row(
                                    children: const <Widget>[
                                      Text('ریپلای'),
                                      Icon(Icons.keyboard_arrow_right),
                                    ],
                                  ),
                                ),
                              )
                            : SizedBox(
                                height: height,
                                child: TextButton(
                                  onPressed: controller.sendAgainAction,
                                  child: Row(
                                    children: const <Widget>[
                                      Text('ارسال مجدد'),
                                      SizedBox(width: 4),
                                      Icon(Icons.send_outlined, size: 16),
                                    ],
                                  ),
                                ),
                              )
                      : const SizedBox.shrink(),
                ]
              : <Widget>[
                  const SizedBox(width: 4),

                  // فقط دکمه + باقی ماند — دکمه دوربین کاملاً حذف شد
                  AnimatedContainer(
                    duration: FluffyThemes.animationDuration,
                    curve: FluffyThemes.animationCurve,
                    width: controller.sendController.text.isNotEmpty
                        ? 0
                        : height,
                    height: height,
                    child: IconButton(
                      icon: const Icon(Icons.add_circle_outline),
                      color: theme.colorScheme.onPrimaryContainer,
                      onPressed: () => _showAddBottomSheet(context),
                    ),
                  ),

                  // دکمه ایموجی
                  Container(
                    height: height,
                    width: height,
                    alignment: Alignment.center,
                    child: IconButton(
                      tooltip: 'ایموجی‌ها',
                      color: theme.colorScheme.onPrimaryContainer,
                      icon: PageTransitionSwitcher(
                        transitionBuilder:
                            (child, primaryAnimation, secondaryAnimation) {
                              return SharedAxisTransition(
                                animation: primaryAnimation,
                                secondaryAnimation: secondaryAnimation,
                                transitionType: SharedAxisTransitionType.scaled,
                                fillColor: Colors.transparent,
                                child: child,
                              );
                            },
                        child: Icon(
                          controller.showEmojiPicker
                              ? Icons.keyboard
                              : Icons.add_reaction_outlined,
                          key: ValueKey(controller.showEmojiPicker),
                        ),
                      ),
                      onPressed: controller.emojiPickerAction,
                    ),
                  ),

                  // انتخاب حساب
                  if (Matrix.of(context).isMultiAccount &&
                      Matrix.of(context).hasComplexBundles &&
                      Matrix.of(context).currentBundle!.length > 1)
                    Container(
                      height: height,
                      width: height,
                      alignment: Alignment.center,
                      child: IconButton(
                        onPressed: () => _showAccountPickerBottomSheet(context),
                        icon: FutureBuilder<Profile>(
                          future: controller.sendingClient.fetchOwnProfile(),
                          builder: (context, snapshot) {
                            final profile = snapshot.data;
                            return Avatar(
                              mxContent: profile?.avatarUrl,
                              name:
                                  profile?.displayName ??
                                  controller.sendingClient.userID!.localpart,
                              size: 32,
                            );
                          },
                        ),
                      ),
                    ),

                  // فیلد ورودی متن
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 0.0),
                      child: InputBar(
                        room: controller.room,
                        minLines: 1,
                        maxLines: 8,
                        autofocus: !PlatformInfos.isMobile,
                        keyboardType: TextInputType.multiline,
                        textInputAction:
                            AppSettings.sendOnEnter.value == true &&
                                PlatformInfos.isMobile
                            ? TextInputAction.send
                            : null,
                        onSubmitted: controller.onInputBarSubmitted,
                        onSubmitImage: controller.sendImageFromClipBoard,
                        focusNode: controller.inputFocus,
                        controller: controller.sendController,
                        decoration: InputDecoration(
                          contentPadding: const EdgeInsets.only(
                            left: 6.0,
                            right: 6.0,
                            bottom: 6.0,
                            top: 3.0,
                          ),
                          counter: const SizedBox.shrink(),
                          hintText: 'نوشتن پیام...',
                          hintMaxLines: 1,
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          filled: false,
                        ),
                        onChanged: controller.onInputBarChanged,
                        suggestionEmojis:
                            getDefaultEmojiLocale(
                              AppSettings.emojiSuggestionLocale.value.isNotEmpty
                                  ? Locale(
                                      AppSettings.emojiSuggestionLocale.value,
                                    )
                                  : Localizations.localeOf(context),
                            ).fold(
                              [],
                              (emojis, category) =>
                                  emojis..addAll(category.emoji),
                            ),
                      ),
                    ),
                  ),

                  // دکمه ارسال یا ضبط صدا
                  Container(
                    height: height,
                    width: height,
                    alignment: Alignment.center,
                    child:
                        PlatformInfos.platformCanRecord &&
                            controller.sendController.text.isEmpty
                        ? IconButton(
                            tooltip: 'پیام صوتی',
                            onPressed: () =>
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'برای ضبط پیام صوتی، دکمه را نگه دارید',
                                    ),
                                  ),
                                ),
                            onLongPress: () => recordingViewModel
                                .startRecording(controller.room),
                            style: IconButton.styleFrom(
                              backgroundColor: theme.bubbleColor,
                              foregroundColor: theme.onBubbleColor,
                            ),
                            icon: const Icon(Icons.mic_none_outlined),
                          )
                        : IconButton(
                            tooltip: 'ارسال',
                            onPressed: controller.send,
                            style: IconButton.styleFrom(
                              backgroundColor: theme.bubbleColor,
                              foregroundColor: theme.onBubbleColor,
                            ),
                            icon: const Icon(Icons.send_outlined),
                          ),
                  ),
                ],
        );
      },
    );
  }
}
