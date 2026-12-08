import 'package:remas_land/core/network/api_result.dart';
import 'package:remas_land/features/chatbot/domain/entities/chat_message.dart';

/// Pure Dart domain contract for live Chatbot messaging.
abstract interface class ChatbotRepository {
  Future<Result<List<ChatMessage>>> fetchMessages({Object? cancelToken});

  Future<Result<({ChatMessage userMessage, ChatMessage botMessage})>>
  sendMessage(String message);

  Future<Result<void>> clearHistory();
}
