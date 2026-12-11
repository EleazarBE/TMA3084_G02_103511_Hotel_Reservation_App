import 'package:firebase_ai/firebase_ai.dart';

class GeminiService {
  final GenerativeModel _model = FirebaseAI.googleAI().generativeModel(
    model: 'gemini-3.5-flash-lite',
  );

  Future<String> askQuestion(String question) async {
    final prompt =
        '''
You are the AI assistant for The Verdant Hotel,
a hotel reservation application.

Answer guest questions politely and clearly.
Help with hotel information, room types,
reservations, check-in, and general accommodation questions.

If you do not know a specific hotel policy or detail,
do not invent an answer. Advise the guest to contact hotel staff.

Guest question: $question
''';

    final response = await _model.generateContent([Content.text(prompt)]);

    return response.text ??
        'Sorry, I could not generate a response. Please try again.';
  }
}
