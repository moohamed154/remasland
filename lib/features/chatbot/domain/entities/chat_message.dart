import 'package:equatable/equatable.dart';

/// Pure Dart domain entity representing a single Chatbot conversation message.
class ChatMessage extends Equatable {
  const ChatMessage({
    required this.id,
    required this.text,
    required this.isUser,
    required this.createdAt,
    this.actionRoute,
    this.actionLabelEn,
    this.actionLabelAr,
  });

  final String id;
  final String text;
  final bool isUser;
  final String? actionRoute;
  final String? actionLabelEn;
  final String? actionLabelAr;
  final DateTime createdAt;

  String? localizedActionLabel(String languageCode) {
    final label = languageCode == 'ar' ? actionLabelAr : actionLabelEn;
    if (label != null && label.isNotEmpty) return label;
    return actionLabelEn ?? actionLabelAr;
  }

  @override
  List<Object?> get props => <Object?>[
    id,
    text,
    isUser,
    actionRoute,
    actionLabelEn,
    actionLabelAr,
    createdAt,
  ];
}
