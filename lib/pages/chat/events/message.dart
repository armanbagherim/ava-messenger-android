import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';
import 'package:matrix/matrix.dart';
import 'package:swipe_to_action/swipe_to_action.dart';

import 'package:fluffychat/config/setting_keys.dart';
import 'package:fluffychat/config/themes.dart';
import 'package:fluffychat/l10n/l10n.dart';
import 'package:fluffychat/utils/adaptive_bottom_sheet.dart';
import 'package:fluffychat/utils/date_time_extension.dart';
import 'package:fluffychat/utils/file_description.dart';
import 'package:fluffychat/utils/matrix_sdk_extensions/matrix_locals.dart';
import 'package:fluffychat/utils/string_color.dart';
import 'package:fluffychat/widgets/avatar.dart';
import 'package:fluffychat/widgets/matrix.dart';
import 'package:fluffychat/widgets/member_actions_popup_menu_button.dart';
import '../../../config/app_config.dart';
import 'message_content.dart';
import 'message_reactions.dart';
import 'reply_content.dart';
import 'state_message.dart';

class Message extends StatelessWidget {
  final Event event;
  final Event? nextEvent;
  final Event? previousEvent;
  final bool displayReadMarker;
  final void Function(Event) onSelect;
  final void Function(Event) onInfoTab;
  final void Function(String) scrollToEventId;
  final void Function() onSwipe;
  final void Function() onMention;
  final void Function() onEdit;
  final void Function(String eventId)? enterThread;
  final bool longPressSelect;
  final bool selected;
  final bool singleSelected;
  final Timeline timeline;
  final bool highlightMarker;
  final bool animateIn;
  final void Function()? resetAnimateIn;
  final bool wallpaperMode;
  final ScrollController scrollController;
  final List<Color> colors;
  final void Function()? onExpand;
  final bool isCollapsed;

  const Message(
    this.event, {
    this.nextEvent,
    this.previousEvent,
    this.displayReadMarker = false,
    this.longPressSelect = false,
    required this.onSelect,
    required this.onInfoTab,
    required this.scrollToEventId,
    required this.onSwipe,
    this.selected = false,
    required this.onEdit,
    required this.singleSelected,
    required this.timeline,
    this.highlightMarker = false,
    this.animateIn = false,
    this.resetAnimateIn,
    this.wallpaperMode = false,
    required this.onMention,
    required this.scrollController,
    required this.colors,
    this.onExpand,
    required this.enterThread,
    this.isCollapsed = false,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    // Early returns for non-message events
    if (!_isMessageEvent(event)) {
      if (event.type.startsWith('m.call.')) {
        return const SizedBox.shrink();
      }
      return StateMessage(event, onExpand: onExpand, isCollapsed: isCollapsed);
    }

    if (_isKeyVerificationRequest(event)) {
      return StateMessage(event);
    }

    // Compute message properties
    final messageProps = _computeMessageProperties(context);

    return Center(
      child: Swipeable(
        key: ValueKey(event.eventId),
        background: const Padding(
          padding: EdgeInsets.symmetric(horizontal: 12.0),
          child: Center(child: Icon(Icons.check_outlined)),
        ),
        direction: AppSettings.swipeRightToLeftToReply.value
            ? SwipeDirection.endToStart
            : SwipeDirection.startToEnd,
        onSwipe: (_) => onSwipe(),
        child: Container(
          constraints: const BoxConstraints(
            maxWidth: FluffyThemes.maxTimelineWidth,
          ),
          padding: EdgeInsets.only(
            left: 8.0,
            right: 8.0,
            top: messageProps.nextEventSameSender ? 1.0 : 4.0,
            bottom: messageProps.previousEventSameSender ? 1.0 : 4.0,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: messageProps.ownMessage ? CrossAxisAlignment.end : CrossAxisAlignment.start,
            children: [
              if (messageProps.displayTime || selected)
                MessageTimeDisplay(
                  time: event.originServerTs,
                  displayTime: messageProps.displayTime,
                ),
              MessageContentArea(
                event: event,
                messageProps: messageProps,
                onSelect: onSelect,
                onInfoTab: onInfoTab,
                scrollToEventId: scrollToEventId,
                timeline: timeline,
                selected: selected,
                longPressSelect: longPressSelect,
                animateIn: animateIn,
                resetAnimateIn: resetAnimateIn,
                wallpaperMode: wallpaperMode,
                scrollController: scrollController,
                colors: colors,
                onMention: onMention,
                singleSelected: singleSelected,
                highlightMarker: highlightMarker,
              ),
              if (messageProps.showReceiptsRow)
                MessageReactionsRow(
                  event: event,
                  timeline: timeline,
                  ownMessage: messageProps.ownMessage,
                ),
              if (enterThread != null && messageProps.threadChildren.isNotEmpty)
                MessageThreadButton(
                  threadChildren: messageProps.threadChildren,
                  onPressed: () => enterThread!(event.eventId),
                ),
              if (displayReadMarker)
                const MessageReadMarker(),
            ],
          ),
        ),
      ),
    );
  }

  bool _isMessageEvent(Event event) {
    return {
      EventTypes.Message,
      EventTypes.Sticker,
      EventTypes.Encrypted,
      EventTypes.CallInvite,
      PollEventContent.startType,
    }.contains(event.type);
  }

  bool _isKeyVerificationRequest(Event event) {
    return event.type == EventTypes.Message &&
        event.messageType == EventTypes.KeyVerificationRequest;
  }

  MessageProperties _computeMessageProperties(BuildContext context) {
    final theme = Theme.of(context);
    final client = Matrix.of(context).client;
    final ownMessage = event.senderId == client.userID;

    final displayTime = event.type == EventTypes.RoomCreate ||
        nextEvent == null ||
        !event.originServerTs.sameEnvironment(nextEvent!.originServerTs);

    final nextEventSameSender = nextEvent != null &&
        {EventTypes.Message, EventTypes.Sticker, EventTypes.Encrypted}
            .contains(nextEvent!.type) &&
        nextEvent!.senderId == event.senderId &&
        !displayTime;

    final previousEventSameSender = previousEvent != null &&
        {EventTypes.Message, EventTypes.Sticker, EventTypes.Encrypted}
            .contains(previousEvent!.type) &&
        previousEvent!.senderId == event.senderId &&
        previousEvent!.originServerTs.sameEnvironment(event.originServerTs);

    final textColor = ownMessage ? theme.onBubbleColor : theme.colorScheme.onSurface;

    final linkColor = ownMessage
        ? (theme.brightness == Brightness.light
            ? theme.colorScheme.primaryFixed
            : theme.colorScheme.onTertiaryContainer)
        : theme.colorScheme.primary;

    final displayEvent = event.getDisplayEvent(timeline);

    const hardCorner = Radius.circular(4);
    const roundedCorner = Radius.circular(AppConfig.borderRadius);
    final borderRadius = BorderRadius.only(
      topLeft: !ownMessage && nextEventSameSender ? hardCorner : roundedCorner,
      topRight: ownMessage && nextEventSameSender ? hardCorner : roundedCorner,
      bottomLeft: !ownMessage && previousEventSameSender ? hardCorner : roundedCorner,
      bottomRight: ownMessage && previousEventSameSender ? hardCorner : roundedCorner,
    );

    final noBubble = ({
          MessageTypes.Video,
          MessageTypes.Image,
          MessageTypes.Sticker,
        }.contains(event.messageType) &&
        event.fileDescription == null &&
        !event.redacted) ||
        (event.messageType == MessageTypes.Text &&
            event.relationshipType == null &&
            event.onlyEmotes &&
            event.numberEmotes > 0 &&
            event.numberEmotes <= 3);

    var color = theme.colorScheme.surfaceContainerHigh;
    if (ownMessage) {
      color = displayEvent.status.isError ? Colors.redAccent : theme.bubbleColor;
    }

    final sentReactions = <String>{};
    if (singleSelected) {
      sentReactions.addAll(
        event
            .aggregatedEvents(timeline, RelationshipTypes.reaction)
            .where((e) => e.senderId == event.room.client.userID && e.type == 'm.reaction')
            .map((e) => e.content.tryGetMap<String, Object?>('m.relates_to')?.tryGet<String>('key'))
            .whereType<String>(),
      );
    }

    final showReceiptsRow = event.hasAggregatedEvents(timeline, RelationshipTypes.reaction);
    final threadChildren = event.aggregatedEvents(timeline, RelationshipTypes.thread).toList();
    final showReactionPicker = singleSelected && event.room.canSendDefaultMessages;

    return MessageProperties(
      ownMessage: ownMessage,
      displayTime: displayTime,
      nextEventSameSender: nextEventSameSender,
      previousEventSameSender: previousEventSameSender,
      textColor: textColor,
      linkColor: linkColor,
      borderRadius: borderRadius,
      noBubble: noBubble,
      color: color,
      sentReactions: sentReactions,
      showReceiptsRow: showReceiptsRow,
      threadChildren: threadChildren,
      showReactionPicker: showReactionPicker,
      displayEvent: displayEvent,
    );
  }
}

class MessageProperties {
  final bool ownMessage;
  final bool displayTime;
  final bool nextEventSameSender;
  final bool previousEventSameSender;
  final Color textColor;
  final Color linkColor;
  final BorderRadius borderRadius;
  final bool noBubble;
  final Color color;
  final Set<String> sentReactions;
  final bool showReceiptsRow;
  final List<Event> threadChildren;
  final bool showReactionPicker;
  final Event displayEvent;

  const MessageProperties({
    required this.ownMessage,
    required this.displayTime,
    required this.nextEventSameSender,
    required this.previousEventSameSender,
    required this.textColor,
    required this.linkColor,
    required this.borderRadius,
    required this.noBubble,
    required this.color,
    required this.sentReactions,
    required this.showReceiptsRow,
    required this.threadChildren,
    required this.showReactionPicker,
    required this.displayEvent,
  });
}

class MessageTimeDisplay extends StatelessWidget {
  final DateTime time;
  final bool displayTime;

  const MessageTimeDisplay({
    super.key,
    required this.time,
    required this.displayTime,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: displayTime ? const EdgeInsets.symmetric(vertical: 8.0) : EdgeInsets.zero,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.only(top: 4.0),
          child: Material(
            borderRadius: BorderRadius.circular(AppConfig.borderRadius * 2),
            color: theme.colorScheme.surface.withAlpha(128),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 2.0),
              child: Text(
                time.localizedTime(context),
                style: TextStyle(
                  fontSize: 12 * AppSettings.fontSizeFactor.value,
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.secondary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class MessageContentArea extends StatefulWidget {
  final Event event;
  final MessageProperties messageProps;
  final void Function(Event) onSelect;
  final void Function(Event) onInfoTab;
  final void Function(String) scrollToEventId;
  final Timeline timeline;
  final bool selected;
  final bool longPressSelect;
  final bool animateIn;
  final void Function()? resetAnimateIn;
  final bool wallpaperMode;
  final ScrollController scrollController;
  final List<Color> colors;
  final void Function() onMention;
  final bool singleSelected;
  final bool highlightMarker;

  const MessageContentArea({
    super.key,
    required this.event,
    required this.messageProps,
    required this.onSelect,
    required this.onInfoTab,
    required this.scrollToEventId,
    required this.timeline,
    required this.selected,
    required this.longPressSelect,
    required this.animateIn,
    required this.resetAnimateIn,
    required this.wallpaperMode,
    required this.scrollController,
    required this.colors,
    required this.onMention,
    required this.singleSelected,
    required this.highlightMarker,
  });

  @override
  State<MessageContentArea> createState() => _MessageContentAreaState();
}

class _MessageContentAreaState extends State<MessageContentArea> {
  late bool animateIn;

  @override
  void initState() {
    super.initState();
    animateIn = widget.animateIn;
  }

  @override
  Widget build(BuildContext context) {
    if (animateIn && widget.resetAnimateIn != null) {
      WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
        setState(() => animateIn = false);
        widget.resetAnimateIn!();
      });
    }

    return AnimatedSize(
      duration: FluffyThemes.animationDuration,
      curve: FluffyThemes.animationCurve,
      clipBehavior: Clip.none,
      alignment: widget.messageProps.ownMessage ? Alignment.bottomRight : Alignment.bottomLeft,
      child: animateIn
          ? const SizedBox(height: 0, width: double.infinity)
          : Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: InkWell(
                    hoverColor: widget.longPressSelect ? Colors.transparent : null,
                    enableFeedback: !widget.selected,
                    onTap: widget.longPressSelect ? null : () => widget.onSelect(widget.event),
                    borderRadius: BorderRadius.circular(AppConfig.borderRadius / 2),
                    child: Material(
                      borderRadius: BorderRadius.circular(AppConfig.borderRadius / 2),
                      color: widget.selected || widget.highlightMarker
                          ? Theme.of(context).colorScheme.secondaryContainer.withAlpha(128)
                          : Colors.transparent,
                    ),
                  ),
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: widget.messageProps.ownMessage
                      ? MainAxisAlignment.end
                      : MainAxisAlignment.start,
                  children: [
                    MessageAvatarOrStatus(
                      event: widget.event,
                      messageProps: widget.messageProps,
                      longPressSelect: widget.longPressSelect,
                      onSelect: widget.onSelect,
                      onMention: widget.onMention,
                      wallpaperMode: widget.wallpaperMode,
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (!widget.messageProps.nextEventSameSender)
                            MessageSenderName(
                              event: widget.event,
                              messageProps: widget.messageProps,
                              wallpaperMode: widget.wallpaperMode,
                            ),
                          MessageBubble(
                            event: widget.event,
                            messageProps: widget.messageProps,
                            onSelect: widget.onSelect,
                            onInfoTab: widget.onInfoTab,
                            scrollToEventId: widget.scrollToEventId,
                            timeline: widget.timeline,
                            selected: widget.selected,
                            longPressSelect: widget.longPressSelect,
                            animateIn: animateIn,
                            scrollController: widget.scrollController,
                            colors: widget.colors,
                          ),
                          if (widget.messageProps.showReactionPicker)
                            MessageReactionPicker(
                              event: widget.event,
                              sentReactions: widget.messageProps.sentReactions,
                              onSelect: widget.onSelect,
                              ownMessage: widget.messageProps.ownMessage,
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
    );
  }
}

class MessageAvatarOrStatus extends StatelessWidget {
  final Event event;
  final MessageProperties messageProps;
  final bool longPressSelect;
  final void Function(Event) onSelect;
  final void Function() onMention;
  final bool wallpaperMode;

  const MessageAvatarOrStatus({
    super.key,
    required this.event,
    required this.messageProps,
    required this.longPressSelect,
    required this.onSelect,
    required this.onMention,
    required this.wallpaperMode,
  });

  @override
  Widget build(BuildContext context) {
    if (longPressSelect && !event.redacted) {
      return SizedBox(
        height: 32,
        width: Avatar.defaultSize,
        child: IconButton(
          padding: EdgeInsets.zero,
          tooltip: L10n.of(context).select,
          icon: Icon(
            messageProps.ownMessage ? Icons.check_circle : Icons.circle_outlined,
          ),
          onPressed: () => onSelect(event),
        ),
      );
    } else if (messageProps.nextEventSameSender || messageProps.ownMessage) {
      return SizedBox(
        width: Avatar.defaultSize,
        child: Center(
          child: SizedBox(
            width: 16,
            height: 16,
            child: event.status == EventStatus.error
                ? const Icon(Icons.error, color: Colors.red)
                : event.fileSendingStatus != null
                    ? const CircularProgressIndicator.adaptive(strokeWidth: 1)
                    : null,
          ),
        ),
      );
    } else {
      return FutureBuilder<User?>(
        future: event.fetchSenderUser(),
        builder: (context, snapshot) {
          final user = snapshot.data ?? event.senderFromMemoryOrFallback;
          return Avatar(
            mxContent: user.avatarUrl,
            name: user.calcDisplayname(),
            onTap: () => showMemberActionsPopupMenu(
              context: context,
              user: user,
              onMention: onMention,
            ),
            presenceUserId: user.stateKey,
            presenceBackgroundColor: wallpaperMode ? Colors.transparent : null,
          );
        },
      );
    }
  }
}

class MessageSenderName extends StatelessWidget {
  final Event event;
  final MessageProperties messageProps;
  final bool wallpaperMode;

  const MessageSenderName({
    super.key,
    required this.event,
    required this.messageProps,
    required this.wallpaperMode,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (messageProps.ownMessage || event.room.isDirectChat) {
      return const SizedBox(height: 12);
    }

    return Padding(
      padding: const EdgeInsets.only(left: 8.0, bottom: 4),
      child: FutureBuilder<User?>(
        future: event.fetchSenderUser(),
        builder: (context, snapshot) {
          final displayname = snapshot.data?.calcDisplayname() ??
              event.senderFromMemoryOrFallback.calcDisplayname();
          return Text(
            displayname,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: theme.brightness == Brightness.light
                  ? displayname.color
                  : displayname.lightColorText,
              shadows: !wallpaperMode
                  ? null
                  : [
                      const Shadow(
                        offset: Offset(0.0, 0.0),
                        blurRadius: 3,
                        color: Colors.black,
                      ),
                    ],
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          );
        },
      ),
    );
  }
}

class MessageBubble extends StatelessWidget {
  final Event event;
  final MessageProperties messageProps;
  final void Function(Event) onSelect;
  final void Function(Event) onInfoTab;
  final void Function(String) scrollToEventId;
  final Timeline timeline;
  final bool selected;
  final bool longPressSelect;
  final bool animateIn;
  final ScrollController scrollController;
  final List<Color> colors;

  const MessageBubble({
    super.key,
    required this.event,
    required this.messageProps,
    required this.onSelect,
    required this.onInfoTab,
    required this.scrollToEventId,
    required this.timeline,
    required this.selected,
    required this.longPressSelect,
    required this.animateIn,
    required this.scrollController,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    final alignment = messageProps.ownMessage ? Alignment.topRight : Alignment.topLeft;

    return Container(
      alignment: alignment,
      padding: const EdgeInsets.only(left: 8),
      child: GestureDetector(
        onLongPress: longPressSelect
            ? null
            : () {
                HapticFeedback.heavyImpact();
                onSelect(event);
              },
        child: AnimatedOpacity(
          opacity: animateIn
              ? 0
              : event.messageType == MessageTypes.BadEncrypted || event.status.isSending
                  ? 0.5
                  : 1,
          duration: FluffyThemes.animationDuration,
          curve: FluffyThemes.animationCurve,
          child: Container(
            decoration: BoxDecoration(
              color: messageProps.noBubble ? Colors.transparent : messageProps.color,
              borderRadius: messageProps.borderRadius,
            ),
            clipBehavior: Clip.antiAlias,
            child: BubbleBackground(
              colors: colors,
              ignore: messageProps.noBubble ||
                  !messageProps.ownMessage ||
                  MediaQuery.highContrastOf(context),
              scrollController: scrollController,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppConfig.borderRadius),
                ),
                constraints: const BoxConstraints(
                  maxWidth: FluffyThemes.columnWidth * 1.5,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (event.inReplyToEventId(includingFallback: false) != null)
                      FutureBuilder<Event?>(
                        future: event.getReplyEvent(timeline),
                        builder: (context, snapshot) {
                          final replyEvent = snapshot.hasData
                              ? snapshot.data!
                              : Event(
                                  eventId: event.inReplyToEventId() ?? '\$fake_event_id',
                                  content: {
                                    'msgtype': 'm.text',
                                    'body': '...',
                                  },
                                  senderId: event.senderId,
                                  type: 'm.room.message',
                                  room: event.room,
                                  status: EventStatus.sent,
                                  originServerTs: DateTime.now(),
                                );
                          return Padding(
                            padding: const EdgeInsets.only(left: 16, right: 16, top: 8),
                            child: Material(
                              color: Colors.transparent,
                              borderRadius: ReplyContent.borderRadius,
                              child: InkWell(
                                borderRadius: ReplyContent.borderRadius,
                                onTap: () => scrollToEventId(replyEvent.eventId),
                                child: AbsorbPointer(
                                  child: ReplyContent(
                                    replyEvent,
                                    ownMessage: messageProps.ownMessage,
                                    timeline: timeline,
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    MessageContent(
                      messageProps.displayEvent,
                      textColor: messageProps.textColor,
                      linkColor: messageProps.linkColor,
                      onInfoTab: onInfoTab,
                      borderRadius: messageProps.borderRadius,
                      timeline: timeline,
                      selected: selected,
                    ),
                    if (event.hasAggregatedEvents(timeline, RelationshipTypes.edit))
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8.0, left: 16.0, right: 16.0),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          spacing: 4.0,
                          children: [
                            Icon(
                              Icons.edit_outlined,
                              color: messageProps.textColor.withAlpha(164),
                              size: 14,
                            ),
                            Text(
                              messageProps.displayEvent.originServerTs.localizedTimeShort(context),
                              style: TextStyle(
                                color: messageProps.textColor.withAlpha(164),
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class MessageReactionPicker extends StatelessWidget {
  final Event event;
  final Set<String> sentReactions;
  final void Function(Event) onSelect;
  final bool ownMessage;

  const MessageReactionPicker({
    super.key,
    required this.event,
    required this.sentReactions,
    required this.onSelect,
    required this.ownMessage,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Align(
      alignment: ownMessage ? Alignment.bottomRight : Alignment.bottomLeft,
      child: AnimatedSize(
        duration: FluffyThemes.animationDuration,
        curve: FluffyThemes.animationCurve,
        child: Padding(
          padding: const EdgeInsets.all(4.0),
          child: Material(
            elevation: 4,
            borderRadius: BorderRadius.circular(AppConfig.borderRadius),
            shadowColor: theme.colorScheme.surface.withAlpha(128),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ...AppConfig.defaultReactions.map(
                    (emoji) => IconButton(
                      padding: EdgeInsets.zero,
                      icon: Center(
                        child: Opacity(
                          opacity: sentReactions.contains(emoji) ? 0.33 : 1,
                          child: Text(
                            emoji,
                            style: const TextStyle(fontSize: 20),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                      onPressed: sentReactions.contains(emoji)
                          ? null
                          : () {
                              onSelect(event);
                              event.room.sendReaction(event.eventId, emoji);
                            },
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.add_reaction_outlined),
                    tooltip: L10n.of(context).customReaction,
                    onPressed: () async {
                      final emoji = await showAdaptiveBottomSheet<String>(
                        context: context,
                        builder: (context) => Scaffold(
                          appBar: AppBar(
                            title: Text(L10n.of(context).customReaction),
                            leading: CloseButton(
                              onPressed: () => Navigator.of(context).pop(null),
                            ),
                          ),
                          body: SizedBox(
                            height: double.infinity,
                            child: EmojiPicker(
                              onEmojiSelected: (_, emoji) =>
                                  Navigator.of(context).pop(emoji.emoji),
                              config: Config(
                                locale: Localizations.localeOf(context),
                                emojiViewConfig: const EmojiViewConfig(
                                  backgroundColor: Colors.transparent,
                                ),
                                bottomActionBarConfig: const BottomActionBarConfig(
                                  enabled: false,
                                ),
                                categoryViewConfig: CategoryViewConfig(
                                  initCategory: Category.SMILEYS,
                                  backspaceColor: theme.colorScheme.primary,
                                  iconColor: theme.colorScheme.primary.withAlpha(128),
                                  iconColorSelected: theme.colorScheme.primary,
                                  indicatorColor: theme.colorScheme.primary,
                                  backgroundColor: theme.colorScheme.surface,
                                ),
                                skinToneConfig: SkinToneConfig(
                                  dialogBackgroundColor: Color.lerp(
                                    theme.colorScheme.surface,
                                    theme.colorScheme.primaryContainer,
                                    0.75,
                                  )!,
                                  indicatorColor: theme.colorScheme.onSurface,
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                      if (emoji == null || sentReactions.contains(emoji)) return;
                      onSelect(event);
                      await event.room.sendReaction(event.eventId, emoji);
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class MessageReactionsRow extends StatelessWidget {
  final Event event;
  final Timeline timeline;
  final bool ownMessage;

  const MessageReactionsRow({
    super.key,
    required this.event,
    required this.timeline,
    required this.ownMessage,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: FluffyThemes.animationDuration,
      curve: FluffyThemes.animationCurve,
      alignment: Alignment.bottomCenter,
      child: Padding(
        padding: EdgeInsets.only(
          top: 4.0,
          left: (ownMessage ? 0 : Avatar.defaultSize) + 12.0,
          right: ownMessage ? 0 : 12.0,
        ),
        child: MessageReactions(event, timeline),
      ),
    );
  }
}

class MessageThreadButton extends StatelessWidget {
  final List<Event> threadChildren;
  final VoidCallback onPressed;

  const MessageThreadButton({
    super.key,
    required this.threadChildren,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AnimatedSize(
      duration: FluffyThemes.animationDuration,
      curve: FluffyThemes.animationCurve,
      alignment: Alignment.bottomCenter,
      child: Padding(
        padding: const EdgeInsets.only(top: 2.0, bottom: 8.0, left: Avatar.defaultSize + 8),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: FluffyThemes.columnWidth * 1.5),
          child: TextButton.icon(
            style: TextButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(4),
              ),
              foregroundColor: theme.colorScheme.onSecondaryContainer,
              backgroundColor: theme.colorScheme.secondaryContainer,
            ),
            onPressed: onPressed,
            icon: const Icon(Icons.message),
            label: Text(
              '${L10n.of(context).countReplies(threadChildren.length)} | ${threadChildren.first.calcLocalizedBodyFallback(MatrixLocals(L10n.of(context)), withSenderNamePrefix: true)}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ),
    );
  }
}

class MessageReadMarker extends StatelessWidget {
  const MessageReadMarker({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Expanded(
          child: Divider(color: theme.colorScheme.surfaceContainerHighest),
        ),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 16.0),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppConfig.borderRadius / 3),
            color: theme.colorScheme.surface.withAlpha(128),
          ),
          child: Text(
            L10n.of(context).readUpToHere,
            style: TextStyle(
              fontSize: 12 * AppSettings.fontSizeFactor.value,
            ),
          ),
        ),
        Expanded(
          child: Divider(color: theme.colorScheme.surfaceContainerHighest),
        ),
      ],
    );
  }
}

class BubbleBackground extends StatelessWidget {
  const BubbleBackground({
    super.key,
    required this.scrollController,
    required this.colors,
    required this.ignore,
    required this.child,
  });

  final ScrollController scrollController;
  final List<Color> colors;
  final bool ignore;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (ignore) return child;
    return CustomPaint(
      painter: BubblePainter(
        repaint: scrollController,
        colors: colors,
        context: context,
      ),
      child: child,
    );
  }
}

class BubblePainter extends CustomPainter {
  BubblePainter({
    required this.context,
    required this.colors,
    required super.repaint,
  });

  final BuildContext context;
  final List<Color> colors;
  ScrollableState? _scrollable;

  @override
  void paint(Canvas canvas, Size size) {
    final scrollable = _scrollable ??= Scrollable.of(context);
    final scrollableBox = scrollable.context.findRenderObject() as RenderBox;
    final scrollableRect = Offset.zero & scrollableBox.size;
    final bubbleBox = context.findRenderObject() as RenderBox;

    final origin = bubbleBox.localToGlobal(
      Offset.zero,
      ancestor: scrollableBox,
    );
    final paint = Paint()
      ..shader = ui.Gradient.linear(
        scrollableRect.topCenter,
        scrollableRect.bottomCenter,
        colors,
        [0.0, 1.0],
        TileMode.clamp,
        Matrix4.translationValues(-origin.dx, -origin.dy, 0.0).storage,
      );
    canvas.drawRect(Offset.zero & size, paint);
  }

  @override
  bool shouldRepaint(BubblePainter oldDelegate) {
    final scrollable = Scrollable.of(context);
    final oldScrollable = _scrollable;
    _scrollable = scrollable;
    return scrollable.position != oldScrollable?.position;
  }
}