import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remas_land/app/router/routes.dart';
import 'package:remas_land/core/extensions/context_extensions.dart';
import 'package:remas_land/core/responsive/breakpoints.dart';
import 'package:remas_land/core/responsive/responsive_center.dart';
import 'package:remas_land/core/theme/tokens/app_durations.dart';
import 'package:remas_land/core/theme/tokens/app_radius.dart';
import 'package:remas_land/core/theme/tokens/app_spacing.dart';
import 'package:remas_land/core/widgets/app_feedback.dart';
import 'package:remas_land/features/chatbot/domain/entities/chat_message.dart';
import 'package:remas_land/features/chatbot/presentation/cubit/chatbot_cubit.dart';
import 'package:remas_land/features/chatbot/presentation/cubit/chatbot_state.dart';

/// Remas Land smart assistant chat tab backed by `/api/v1/chatbot/messages`.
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

  void _sendMessage([String? preset]) {
    final text = (preset ?? _inputController.text).trim();
    if (text.isEmpty) return;
    if (preset == null) {
      _inputController.clear();
    }
    unawaited(HapticFeedback.selectionClick());
    unawaited(context.read<ChatbotCubit>().sendMessage(text));
    _scrollToBottom();
  }

  Future<void> _onRefresh() async {
    unawaited(HapticFeedback.selectionClick());
    await context.read<ChatbotCubit>().clearHistory();
  }

  void _triggerRefresh() {
    final indicator = _refreshKey.currentState;
    if (indicator != null) {
      unawaited(indicator.show());
    } else {
      unawaited(_onRefresh());
    }
  }

  void _handleActionRoute(String route) {
    if (route == AppRoutes.cart ||
        route == AppRoutes.profile ||
        route == AppRoutes.home ||
        route == AppRoutes.categories) {
      context.go(route);
    } else {
      unawaited(context.push(route));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = context.colorScheme;
    final appColors = context.appColors;
    final lang = Localizations.localeOf(context).languageCode;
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
        child: BlocConsumer<ChatbotCubit, ChatbotState>(
          listenWhen: (prev, curr) =>
              prev.messages.length != curr.messages.length ||
              prev.isSending != curr.isSending ||
              (curr.failure != null && curr.failure != prev.failure),
          listener: (context, state) {
            final failure = state.failure;
            if (failure != null) {
              AppFeedback.showFailure(context, failure);
            }
            _scrollToBottom();
          },
          builder: (context, state) {
            final allMessages = <ChatMessage>[
              ChatMessage(
                id: 'welcome',
                text: l10n.chatbotWelcomeMessage,
                isUser: false,
                createdAt: DateTime.now(),
              ),
              ...state.messages,
            ];

            final extraTypingSlot = state.isSending ? 1 : 0;

            return Column(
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
                    border: Border(
                      bottom: BorderSide(color: appColors.cardBorder),
                    ),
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
                        onPressed: state.isSending ? null : _triggerRefresh,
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
                      itemCount: allMessages.length + extraTypingSlot + 1,
                      itemBuilder: (context, index) {
                        if (state.isSending && index == allMessages.length) {
                          return const _TypingBubble();
                        }
                        if (index == allMessages.length + extraTypingSlot) {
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
                                    side: BorderSide(
                                      color: appColors.cardBorder,
                                    ),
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
                                    onPressed: state.isSending
                                        ? null
                                        : () => _sendMessage(quickPrompts[i]),
                                  ),
                              ],
                            ),
                          );
                        }
                        final message = allMessages[index];
                        return _ChatBubble(
                          message: message,
                          languageCode: lang,
                          onActionTap: message.actionRoute == null
                              ? null
                              : () => _handleActionRoute(message.actionRoute!),
                        );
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
                    border: Border(
                      top: BorderSide(color: appColors.cardBorder),
                    ),
                  ),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: TextField(
                          key: const Key('chatbot_input_field'),
                          controller: _inputController,
                          enabled: !state.isSending,
                          textInputAction: TextInputAction.send,
                          onSubmitted: (_) => _sendMessage(),
                          decoration: InputDecoration(
                            hintText: l10n.chatbotInputHint,
                            contentPadding:
                                const EdgeInsetsDirectional.symmetric(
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
                          color: state.isSending
                              ? colorScheme.primary.withValues(alpha: 0.45)
                              : colorScheme.primary,
                          shape: const CircleBorder(),
                          child: InkWell(
                            key: const Key('chatbot_send_button'),
                            customBorder: const CircleBorder(),
                            onTap: state.isSending ? null : _sendMessage,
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
            );
          },
        ),
      ),
    );
  }
}

class _ChatBubble extends StatelessWidget {
  const _ChatBubble({
    required this.message,
    required this.languageCode,
    this.onActionTap,
  });

  final ChatMessage message;
  final String languageCode;
  final VoidCallback? onActionTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final appColors = context.appColors;
    final isUser = message.isUser;
    final actionLabel = message.localizedActionLabel(languageCode);

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm + 2),
      child: Align(
        alignment: isUser
            ? AlignmentDirectional.centerEnd
            : AlignmentDirectional.centerStart,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.sizeOf(context).width * 0.8,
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  message.text,
                  style: TextStyle(
                    fontSize: 13.5,
                    height: 1.48,
                    color: isUser ? appColors.onBanner : colorScheme.onSurface,
                  ),
                ),
                if (!isUser &&
                    actionLabel != null &&
                    onActionTap != null) ...<Widget>[
                  const SizedBox(height: AppSpacing.sm),
                  Material(
                    color: colorScheme.primary.withValues(alpha: 0.12),
                    borderRadius: AppRadius.pillBorder,
                    child: InkWell(
                      onTap: onActionTap,
                      borderRadius: AppRadius.pillBorder,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: 6,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Flexible(
                              child: Text(
                                actionLabel,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: colorScheme.primary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 4),
                            Icon(
                              Icons.arrow_forward_rounded,
                              size: 14,
                              color: colorScheme.primary,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TypingBubble extends StatefulWidget {
  const _TypingBubble();

  @override
  State<_TypingBubble> createState() => _TypingBubbleState();
}

class _TypingBubbleState extends State<_TypingBubble>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _controller.repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;
    final colorScheme = context.colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm + 2),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm + 4,
          ),
          decoration: BoxDecoration(
            color: appColors.tileSurface,
            borderRadius: const BorderRadiusDirectional.only(
              topStart: Radius.circular(AppRadius.lg),
              topEnd: Radius.circular(AppRadius.lg),
              bottomStart: Radius.circular(AppRadius.xs),
              bottomEnd: Radius.circular(AppRadius.lg),
            ),
            border: Border.all(color: appColors.cardBorder),
          ),
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: List<Widget>.generate(3, (i) {
                  final phase = ((_controller.value * 3) - i).clamp(0.0, 1.0);
                  final opacity = 0.3 + 0.7 * (1 - (phase - 0.5).abs() * 2);
                  return Padding(
                    padding: EdgeInsets.only(right: i < 2 ? 5 : 0),
                    child: Opacity(
                      opacity: opacity.clamp(0.3, 1.0),
                      child: Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: colorScheme.primary,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  );
                }),
              );
            },
          ),
        ),
      ),
    );
  }
}
