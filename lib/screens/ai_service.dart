import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class AIService {
  static String get apiKey => dotenv.env['GEMINI_API_KEY'] ?? '';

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

  // ===== Rough notes එකක් Professional CV section එකකට convert කරන function =====
  static Future<String> generateCvSection({
    required String sectionName, // "Projects" හෝ "Experience" හෝ "Skills" etc.
    required String rawInput,    // user ලියපු රළු details
  }) async {
    if (apiKey.isEmpty) {
      return "API Key එක සොයාගත නොහැකි විය.";
    }

    if (rawInput.trim().isEmpty) {
      return "කරුණාකර මුලින්ම යම් විස්තරයක් type කරන්න.";
    }

    try {
      final model = GenerativeModel(model: 'gemini-2.5-flash', apiKey: apiKey);

      final prompt = "You are a professional CV writer. The user will give you rough, "
          "informal notes about their $sectionName, possibly describing MULTIPLE separate items "
          "(e.g. multiple projects, or multiple jobs). Rewrite it into a clean, professional CV "
          "format using ONLY the facts given (do not invent new facts, companies, dates, or numbers).\n\n"
          "STRICT RULES:\n"
          "1. Identify each separate item (each distinct project, or each distinct job).\n"
          "2. For each item, output EXACTLY ONE short Title line first "
          "(e.g. project name, or 'Job Title - Company'). Never repeat or rephrase the title "
          "as a second line - only ONE title line per item.\n"
          "3. Below the title, output 2-4 short plain lines describing what was done "
          "(no bullet symbol like - or *, I will add it myself).\n"
          "4. If tools/technologies are mentioned for that item, add one line starting with 'Tools:'.\n"
          "5. CRITICAL SEPARATOR RULE: after finishing one item completely, output a line containing "
          "EXACTLY this text and nothing else: @@NEXT@@\n"
          "   Then continue with the next item's title. Do NOT put @@NEXT@@ before the first item "
          "or after the last item - only BETWEEN items.\n"
          "6. Do not add headings, intro text, markdown symbols (**, #, -), numbering, or explanations. "
          "Only output the plain text entries.\n\n"
          "User's rough notes about their $sectionName:\n$rawInput";

      final content = [Content.text(prompt)];
      final response = await model.generateContent(content);
      return response.text ?? "සමාවන්න, generate කිරීමට නොහැකි විය.";
    } catch (e) {
      return "AI දෝෂයක්: $e";
    }
  }
}