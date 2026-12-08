import 'package:equatable/equatable.dart';
import 'package:remas_land/core/errors/failures.dart';
import 'package:remas_land/features/chatbot/domain/entities/chat_message.dart';

enum ChatbotStatus { initial, loading, ready, failure }

class ChatbotState extends Equatable {
  const ChatbotState({
    this.status = ChatbotStatus.initial,
    this.messages = const <ChatMessage>[],
    this.isSending = false,
    this.failure,
  });

  final ChatbotStatus status;
  final List<ChatMessage> messages;
  final bool isSending;
  final AppFailure? failure;

  ChatbotState copyWith({
    ChatbotStatus? status,
    List<ChatMessage>? messages,
    bool? isSending,
    AppFailure? failure,
    bool clearFailure = false,
  }) {
    return ChatbotState(
      status: status ?? this.status,
      messages: messages ?? this.messages,
      isSending: isSending ?? this.isSending,
      failure: clearFailure ? null : (failure ?? this.failure),
    );
  }

  @override
  List<Object?> get props => <Object?>[status, messages, isSending, failure];
}
