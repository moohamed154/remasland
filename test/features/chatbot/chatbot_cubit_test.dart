import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:remas_land/core/network/api_result.dart';
import 'package:remas_land/features/chatbot/domain/entities/chat_message.dart';
import 'package:remas_land/features/chatbot/domain/repositories/chatbot_repository.dart';
import 'package:remas_land/features/chatbot/presentation/cubit/chatbot_cubit.dart';
import 'package:remas_land/features/chatbot/presentation/cubit/chatbot_state.dart';

class _MockChatbotRepository extends Mock implements ChatbotRepository;

void main() {
  late _MockChatbotRepository repository;

  final userMsg = ChatMessage(
    id: 'u1',
    text: 'عروض الأسبوع',
    isUser: true,
    createdAt: DateTime(2026, 12, 8),
  );

  final botMsg = ChatMessage(
    id: 'b1',
    text: 'أقوى عروض الأسبوع الحالية!',
    isUser: false,
    actionRoute: '/categories/offers',
    actionLabelEn: 'Explore Weekly Offers',
    actionLabelAr: 'تصفح عروض الأسبوع',
    createdAt: DateTime(2026, 12, 8),
  );

  setUp(() {
    repository = _MockChatbotRepository();
  });

  test('ChatbotCubit loads history, sends message with live reply, and clears history', () async {
    when(() => repository.fetchMessages(cancelToken: any(named: 'cancelToken')))
        .thenAnswer(
          (_) async => const Success<List<ChatMessage>>(<ChatMessage>[]),
        );
    when(() => repository.sendMessage('عروض الأسبوع')).thenAnswer(
      (_) async => Success<({ChatMessage userMessage, ChatMessage botMessage})>(
        (userMessage: userMsg, botMessage: botMsg),
      ),
    );
    when(() => repository.clearHistory())
        .thenAnswer((_) async => const Success<void>(null));

    final cubit = ChatbotCubit(repository);
    addTearDown(cubit.close);

    await cubit.loadHistory();
    expect(cubit.state.status, ChatbotStatus.ready);
    expect(cubit.state.messages, isEmpty);

    await cubit.sendMessage('عروض الأسبوع');
    expect(cubit.state.isSending, isFalse);
    expect(cubit.state.messages.length, 2);
    expect(cubit.state.messages.last.actionRoute, '/categories/offers');

    await cubit.clearHistory();
    expect(cubit.state.messages, isEmpty);
  });
}
