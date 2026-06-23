import 'package:google_generative_ai/google_generative_ai.dart';

class AIService {
  // ආරක්ෂාව සඳහා: Test කිරීමෙන් පසු මෙම key එක ඉවත් කර
  // --dart-define=GEMINI_API_KEY=... විදිහට environment variable එකකට මාරු කරන්න.
  static const String apiKey = String.fromEnvironment('GEMINI_API_KEY');

  static Future<String> generateCoverLetter(String name, String education, String experience) async {
    if (apiKey.isEmpty) {
      return "API Key එක සොයාගත නොහැකි විය.";
    }

    try {
      // gemini-pro සහ gemini-1.5-flash දෙකම shutdown වී ඇත.
      // දැනට වැඩ කරන model එක gemini-2.5-flash
      final model = GenerativeModel(model: 'gemini-2.5-flash', apiKey: apiKey);

      final prompt = "Create a professional cover letter for $name. "
          "Education: $education. "
          "Experience: $experience. "
          "Keep it concise and professional.";

      final content = [Content.text(prompt)];
      final response = await model.generateContent(content);
      return response.text ?? "සමාවන්න, Cover Letter එක සෑදීමට නොහැකි විය.";
    } catch (e) {
      return "AI දෝෂයක්: $e";
    }
  }

  static Future<String> generateInterviewQuestions(
      String name, String education, String experience, String skills) async {
    if (apiKey.isEmpty) {
      return "API Key එක සොයාගත නොහැකි විය.";
    }

    try {
      final model = GenerativeModel(model: 'gemini-2.5-flash', apiKey: apiKey);

      final prompt = "Generate 8 realistic job interview questions for a candidate named $name. "
          "Education: $education. "
          "Experience: $experience. "
          "Skills: $skills. "
          "Include a mix of: 2 general/HR questions, 3 technical questions based on their skills and experience, "
          "2 behavioral questions, and 1 question about their career goals. "
          "Format the response as a numbered list (1. 2. 3. etc), with each question on its own line. "
          "Do not include answers, explanations, or any other text - only the numbered questions.";

      final content = [Content.text(prompt)];
      final response = await model.generateContent(content);
      return response.text ?? "සමාවන්න, ප්‍රශ්න සෑදීමට නොහැකි විය.";
    } catch (e) {
      return "AI දෝෂයක්: $e";
    }
  }
}