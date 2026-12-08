import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remas_land/core/extensions/context_extensions.dart';
import 'package:remas_land/core/responsive/breakpoints.dart';
import 'package:remas_land/core/responsive/responsive_center.dart';
import 'package:remas_land/core/theme/tokens/app_durations.dart';
import 'package:remas_land/core/theme/tokens/app_radius.dart';
import 'package:remas_land/core/theme/tokens/app_spacing.dart';
import 'package:remas_land/l10n/generated/app_localizations.dart';

/// Remas Land smart assistant chat tab (replaces Wishlist in bottom nav).
class ChatbotScreen extends StatefulWidget {
  const ChatbotScreen({super.key});

  @override
  State<ChatbotScreen> createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends State<ChatbotScreen> {
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final GlobalKey<RefreshIndicatorState> _refreshKey =
      GlobalKey<RefreshIndicatorState>();
  final List<_ChatMessage> _messages = <_ChatMessage>[];

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: AppDurations.normal,
        curve: AppDurations.defaultCurve,
      );
    });
  }

  String _resolveReply(String input, AppLocalizations l10n) {
    final normalized = input.trim().toLowerCase();
    if (normalized.contains('15446') ||
        normalized.contains('خط') ||
        normalized.contains('تليفون') ||
        normalized.contains('دعم') ||
        normalized.contains('عملاء') ||
        normalized.contains('hotline') ||
        normalized.contains('support') ||
        normalized.contains('call')) {
      return l10n.chatbotReplyHotline;
    }
    if (normalized.contains('عرض') ||
        normalized.contains('عروض') ||
        normalized.contains('خصم') ||
        normalized.contains('توفير') ||
        normalized.contains('offer') ||
        normalized.contains('deal') ||
        normalized.contains('discount')) {
      return l10n.chatbotReplyOffers;
    }
    if (normalized.contains('توصيل') ||
        normalized.contains('شحن') ||
        normalized.contains('طلب') ||
        normalized.contains('مبرد') ||
        normalized.contains('deliver') ||
        normalized.contains('ship') ||
        normalized.contains('order')) {
      return l10n.chatbotReplyDelivery;
    }
    if (normalized.contains('منتج') ||
        normalized.contains('لبن') ||
        normalized.contains('حليب') ||
        normalized.contains('جبن') ||
        normalized.contains('زبد') ||
        normalized.contains('قشط') ||
        normalized.contains('زبادي') ||
        normalized.contains('product') ||
        normalized.contains('milk') ||
        normalized.contains('cheese') ||
        normalized.contains('butter') ||
        normalized.contains('dairy')) {
      return l10n.chatbotReplyProducts;
    }
    return l10n.chatbotReplyDefault;
  }

  void _sendMessage([String? preset]) {
    final text = (preset ?? _inputController.text).trim();
    if (text.isEmpty) return;
    final l10n = context.l10n;
    final reply = _resolveReply(text, l10n);

    setState(() {
      _messages
        ..add(_ChatMessage(text: text, isUser: true))
        ..add(_ChatMessage(text: reply, isUser: false));
    });
    if (preset == null) {
      _inputController.clear();
    }
    _scrollToBottom();
  }

  Future<void> _onRefresh() async {
    unawaited(HapticFeedback.selectionClick());
    await Future<void>.delayed(const Duration(milliseconds: 350));
    if (!mounted) return;
    if (_messages.isNotEmpty) {
      setState(_messages.clear);
    }
  }

  void _triggerRefresh() {
    final indicator = _refreshKey.currentState;
    if (indicator != null) {
      unawaited(indicator.show());
    } else {
      unawaited(_onRefresh());
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = context.colorScheme;
    final appColors = context.appColors;
    final allMessages = <_ChatMessage>[
      _ChatMessage(text: l10n.chatbotWelcomeMessage, isUser: false),
      ..._messages,
    ];
    final quickPrompts = <String>[
      l10n.chatbotQuickProducts,
      l10n.chatbotQuickOffers,
      l10n.chatbotQuickDelivery,
      l10n.chatbotQuickHotline,
    ];

    final isKeyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    final isMobile = AppBreakpoints.isMobile(MediaQuery.sizeOf(context).width);
    final composerBottomPadding = (isMobile && !isKeyboardOpen)
        ? AppSpacing.xxl + AppSpacing.xs
        : AppSpacing.md;

    return SafeArea(
      bottom: false,
      child: ResponsiveCenter(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            // Top Assistant Header
            Container(
              padding: const EdgeInsetsDirectional.fromSTEB(
                AppSpacing.lg,
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.md,
              ),
              decoration: BoxDecoration(
                color: colorScheme.surface,
                border: Border(bottom: BorderSide(color: appColors.cardBorder)),
              ),
              child: Row(
                children: <Widget>[
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: <Color>[
                          appColors.navFabStart,
                          appColors.navFabEnd,
                        ],
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Icon(
                      Icons.smart_toy_outlined,
                      size: 22,
                      color: appColors.onBanner,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(
                          l10n.chatbotTitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: colorScheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: <Widget>[
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: appColors.success,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            Flexible(
                              child: Text(
                                l10n.chatbotOnlineStatus,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: appColors.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    key: const Key('chatbot_clear_button'),
                    tooltip: l10n.chatbotClearTooltip,
                    onPressed: _triggerRefresh,
                    icon: Icon(
                      Icons.refresh_rounded,
                      color: colorScheme.primary,
                    ),
                  ),
                ],
              ),
            ),
            // Messages List (with Pull-to-Refresh)
            Expanded(
              child: RefreshIndicator(
                key: _refreshKey,
                onRefresh: _onRefresh,
                child: ListView.builder(
                  controller: _scrollController,
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.md,
                  ),
                  itemCount: allMessages.length + 1,
                  itemBuilder: (context, index) {
                    if (index == allMessages.length) {
                      return Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.sm),
                        child: Wrap(
                          spacing: AppSpacing.sm,
                          runSpacing: AppSpacing.sm,
                          children: <Widget>[
                            for (var i = 0; i < quickPrompts.length; i++)
                              ActionChip(
                                key: Key('chatbot_quick_chip_$i'),
                                backgroundColor: appColors.tileSurface,
                                side: BorderSide(color: appColors.cardBorder),
                                shape: const RoundedRectangleBorder(
                                  borderRadius: AppRadius.pillBorder,
                                ),
                                label: Text(
                                  quickPrompts[i],
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                    color: colorScheme.primary,
                                  ),
                                ),
                                onPressed: () => _sendMessage(quickPrompts[i]),
                              ),
                          ],
                        ),
                      );
                    }
                    final message = allMessages[index];
                    return _ChatBubble(message: message);
                  },
                ),
              ),
            ),
            // Message Composer (clears the floating bottom-nav bubble on mobile)
            Container(
              padding: EdgeInsetsDirectional.fromSTEB(
                AppSpacing.lg,
                AppSpacing.sm + 2,
                AppSpacing.lg,
                composerBottomPadding,
              ),
              decoration: BoxDecoration(
                color: colorScheme.surface,
                border: Border(top: BorderSide(color: appColors.cardBorder)),
              ),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: TextField(
                      key: const Key('chatbot_input_field'),
                      controller: _inputController,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _sendMessage(),
                      decoration: InputDecoration(
                        hintText: l10n.chatbotInputHint,
                        contentPadding: const EdgeInsetsDirectional.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.sm + 4,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  SizedBox(
                    width: 48,
                    height: 48,
                    child: Material(
                      color: colorScheme.primary,
                      shape: const CircleBorder(),
                      child: InkWell(
                        key: const Key('chatbot_send_button'),
                        customBorder: const CircleBorder(),
                        onTap: _sendMessage,
                        child: Tooltip(
                          message: l10n.chatbotSendTooltip,
                          child: Icon(
                            Icons.send_rounded,
                            size: 20,
                            color: appColors.onBanner,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChatMessage {
  const _ChatMessage({required this.text, required this.isUser});

  final String text;
  final bool isUser;
}

class _ChatBubble extends StatelessWidget {
  const _ChatBubble({required this.message});

  final _ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final appColors = context.appColors;
    final isUser = message.isUser;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm + 2),
      child: Align(
        alignment: isUser
            ? AlignmentDirectional.centerEnd
            : AlignmentDirectional.centerStart,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.sizeOf(context).width * 0.78,
          ),
          child: Container(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm + 2,
            ),
            decoration: BoxDecoration(
              color: isUser ? colorScheme.primary : appColors.tileSurface,
              borderRadius: BorderRadiusDirectional.only(
                topStart: const Radius.circular(AppRadius.lg),
                topEnd: const Radius.circular(AppRadius.lg),
                bottomStart: Radius.circular(
                  isUser ? AppRadius.lg : AppRadius.xs,
                ),
                bottomEnd: Radius.circular(
                  isUser ? AppRadius.xs : AppRadius.lg,
                ),
              ),
              border: isUser ? null : Border.all(color: appColors.cardBorder),
            ),
            child: Text(
              message.text,
              style: TextStyle(
                fontSize: 13.5,
                height: 1.45,
                color: isUser ? appColors.onBanner : colorScheme.onSurface,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
