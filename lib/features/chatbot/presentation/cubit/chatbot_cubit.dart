import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remas_land/features/chatbot/domain/entities/chat_message.dart';
import 'package:remas_land/features/chatbot/domain/repositories/chatbot_repository.dart';
import 'package:remas_land/features/chatbot/presentation/cubit/chatbot_state.dart';

/// Manages live Chatbot conversation history, optimistic user messages,
/// typing state, and server-side smart replies.
class ChatbotCubit extends Cubit<ChatbotState> {
  ChatbotCubit(this._repository) : super(const ChatbotState());

  final ChatbotRepository _repository;
  CancelToken? _cancelToken;

  Future<void> loadHistory() async {
    _cancelToken?.cancel('Reloading chat history');
    final token = CancelToken();
    _cancelToken = token;

    emit(state.copyWith(status: ChatbotStatus.loading, clearFailure: true));
    final result = await _repository.fetchMessages(cancelToken: token);
    if (isClosed) return;

    result.when(
      success: (items) => emit(
        state.copyWith(
          status: ChatbotStatus.ready,
          messages: items,
          clearFailure: true,
        ),
      ),
      failure: (failure) =>
          emit(state.copyWith(status: ChatbotStatus.failure, failure: failure)),
    );
  }

  Future<void> sendMessage(String rawText) async {
    final text = rawText.trim();
    if (text.isEmpty || state.isSending) return;

    final tempId = 'temp_${DateTime.now().microsecondsSinceEpoch}';
    final optimisticUser = ChatMessage(
      id: tempId,
      text: text,
      isUser: true,
      createdAt: DateTime.now(),
    );

    final previous = state.messages;
    emit(
      state.copyWith(
        status: ChatbotStatus.ready,
        messages: <ChatMessage>[...previous, optimisticUser],
        isSending: true,
        clearFailure: true,
      ),
    );

    final result = await _repository.sendMessage(text);
    if (isClosed) return;

    result.when(
      success: (pair) {
        final updated = <ChatMessage>[
          ...state.messages.where((m) => m.id != tempId),
          pair.userMessage,
          pair.botMessage,
        ];
        emit(
          state.copyWith(
            status: ChatbotStatus.ready,
            messages: updated,
            isSending: false,
            clearFailure: true,
          ),
        );
      },
      failure: (failure) {
        emit(
          state.copyWith(
            messages: previous,
            isSending: false,
            failure: failure,
          ),
        );
      },
    );
  }

  Future<void> clearHistory() async {
    final previous = state.messages;
    emit(state.copyWith(messages: const <ChatMessage>[], clearFailure: true));

    final result = await _repository.clearHistory();
    if (isClosed) return;

    result.when(
      success: (_) {},
      failure: (failure) {
        emit(state.copyWith(messages: previous, failure: failure));
      },
    );
  }

  @override
  Future<void> close() {
    _cancelToken?.cancel('ChatbotCubit disposed');
    return super.close();
  }
}
