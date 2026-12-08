import 'package:dio/dio.dart';
import 'package:remas_land/core/constants/api_endpoints.dart';
import 'package:remas_land/core/network/api_client.dart';
import 'package:remas_land/core/network/api_result.dart';
import 'package:remas_land/core/network/safe_api_call.dart';
import 'package:remas_land/features/chatbot/domain/entities/chat_message.dart';
import 'package:remas_land/features/chatbot/domain/repositories/chatbot_repository.dart';

/// Concrete [ChatbotRepository] calling `/api/v1/chatbot/messages`.
class ChatbotRepositoryImpl implements ChatbotRepository {
  const ChatbotRepositoryImpl(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<Result<List<ChatMessage>>> fetchMessages({Object? cancelToken}) {
    return safeApiCall<List<ChatMessage>>(() async {
      final response = await _apiClient.get<Map<String, dynamic>>(
        ApiEndpoints.chatbotMessages,
        cancelToken: cancelToken is CancelToken ? cancelToken : null,
      );
      final rawList = (response.data?['data'] as List<dynamic>?) ?? <dynamic>[];
      return rawList
          .whereType<Map<String, dynamic>>()
          .map(_fromJson)
          .toList(growable: false);
    });
  }

  @override
  Future<Result<({ChatMessage userMessage, ChatMessage botMessage})>>
  sendMessage(String message) {
    return safeApiCall<({ChatMessage userMessage, ChatMessage botMessage})>(
      () async {
        final response = await _apiClient.post<Map<String, dynamic>>(
          ApiEndpoints.chatbotMessages,
          data: <String, dynamic>{'message': message},
        );
        final data =
            (response.data?['data'] as Map<String, dynamic>?) ??
            <String, dynamic>{};
        final userMap =
            (data['user_message'] as Map<String, dynamic>?) ??
            <String, dynamic>{};
        final botMap =
            (data['bot_message'] as Map<String, dynamic>?) ??
            <String, dynamic>{};
        return (userMessage: _fromJson(userMap), botMessage: _fromJson(botMap));
      },
    );
  }

  @override
  Future<Result<void>> clearHistory() {
    return safeApiCall<void>(() async {
      await _apiClient.delete<Map<String, dynamic>>(
        ApiEndpoints.chatbotMessages,
      );
    });
  }

  ChatMessage _fromJson(Map<String, dynamic> json) {
    final sender = (json['sender'] ?? 'bot').toString();
    final rawDate = (json['created_at'] ?? '').toString();
    final createdAt = DateTime.tryParse(rawDate)?.toLocal() ?? DateTime.now();

    return ChatMessage(
      id: (json['id'] ?? '').toString(),
      text: (json['text'] ?? '').toString(),
      isUser: sender == 'user',
      actionRoute: json['action_route'] as String?,
      actionLabelEn: json['action_label_en'] as String?,
      actionLabelAr: json['action_label_ar'] as String?,
      createdAt: createdAt,
    );
  }
}
