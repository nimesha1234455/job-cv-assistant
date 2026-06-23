import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'ai_service.dart';

class InterviewPrepScreen extends StatefulWidget {
  const InterviewPrepScreen({super.key});

  @override
  State<InterviewPrepScreen> createState() => _InterviewPrepScreenState();
}

class _InterviewPrepScreenState extends State<InterviewPrepScreen> {
  static const Color primaryColor = Color(0xFF534AB7);
  static const Color lightPurple = Color(0xFF7F77DD);

  bool _isLoadingProfile = true;
  bool _isGenerating = false;
  List<String> _questions = [];
  String? _errorMessage;

  String _name = '';
  String _education = '';
  String _experience = '';
  String _skills = '';
  bool _hasProfileData = false;

  @override
  void initState() {
    super.initState();
    _loadCvData();
  }

  Future<void> _loadCvData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      setState(() => _isLoadingProfile = false);
      return;
    }

    try {
      final doc = await FirebaseFirestore.instance
          .collection('users_cv')
          .doc(user.uid)
          .get();

      if (doc.exists) {
        final data = doc.data()!;
        setState(() {
          _name = data['name'] ?? '';
          _education = data['education'] ?? '';
          _experience = data['experience'] ?? '';
          _skills = data['skills'] ?? '';
          _hasProfileData = _name.isNotEmpty &&
              (_education.isNotEmpty || _experience.isNotEmpty);
          _isLoadingProfile = false;
        });
      } else {
        setState(() => _isLoadingProfile = false);
      }
    } catch (e) {
      setState(() => _isLoadingProfile = false);
    }
  }

  Future<void> _generateQuestions() async {
    setState(() {
      _isGenerating = true;
      _errorMessage = null;
      _questions = [];
    });

    try {
      final result = await AIService.generateInterviewQuestions(
        _name, _education, _experience, _skills,
      );

      if (result.contains('දෝෂයක්') ||
          result.contains('"status"') ||
          result.contains('GenerativeAIException') ||
          result.contains('Server Error')) {
        setState(() {
          _errorMessage = "AI සේවාව තාවකාලිකව busy. ටික වෙලාවකින් නැවත try කරන්න.";
        });
        return;
      }

      // Numbered list එක parse කරගන්නවා
      final lines = result
          .split('\n')
          .map((line) => line.trim())
          .where((line) => line.isNotEmpty)
          .map((line) => line.replaceFirst(RegExp(r'^\d+[\.\)]\s*'), ''))
          .where((line) => line.isNotEmpty)
          .toList();

      setState(() => _questions = lines);
    } catch (e) {
      setState(() => _errorMessage = "AI දෝෂයක්: $e");
    } finally {
      if (mounted) setState(() => _isGenerating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF8FF),
      body: Column(
        children: [
          // ===== Gradient Header =====
          Container(
            padding: const EdgeInsets.fromLTRB(8, 44, 20, 22),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [primaryColor, lightPurple],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Row(
              children: [
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                ),
                const SizedBox(width: 4),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Interview Prep",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      "Practice with AI-generated questions",
                      style: TextStyle(
                        color: Color(0xCCFFFFFF),
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // ===== Body =====
          Expanded(
            child: _isLoadingProfile
                ? const Center(child: CircularProgressIndicator(color: primaryColor))
                : SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(18, 20, 18, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (!_hasProfileData) _buildNoProfileWarning(),

                  if (_hasProfileData && _questions.isEmpty && !_isGenerating)
                    _buildIntroCard(),

                  if (_isGenerating) _buildLoadingState(),

                  if (_errorMessage != null) _buildErrorCard(),

                  if (_questions.isNotEmpty) _buildQuestionsList(),

                  const SizedBox(height: 20),

                  if (_hasProfileData)
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton.icon(
                        onPressed: _isGenerating ? null : _generateQuestions,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF993C1D),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        icon: _isGenerating
                            ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                            : const Icon(Icons.refresh_rounded, size: 18),
                        label: Text(
                          _isGenerating
                              ? "Generating..."
                              : _questions.isEmpty
                              ? "Generate Interview Questions"
                              : "Generate New Questions",
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoProfileWarning() {
    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF4E5),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFFFD9A0)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.warning_amber_rounded, size: 20, color: Color(0xFF854F0B)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "CV දත්ත සොයාගත නොහැකි විය",
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF854F0B),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "කරුණාකර මුලින්ම 'Create CV' screen එකට ගොස් ඔබේ විස්තර ඇතුළත් කර Save කරන්න.",
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade700,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIntroCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E1F5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: const Color(0xFFFAECE7),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.chat_bubble_outline_rounded,
                    size: 18, color: Color(0xFF993C1D)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  "Hi ${_name.isNotEmpty ? _name : 'there'}!",
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            "ඔබේ CV profile එක (education, experience, skills) පදනම් කරගෙන, AI එක ඔබට ගැලපෙන interview ප්‍රශ්න generate කරයි. පහළ button එක click කරන්න.",
            style: TextStyle(fontSize: 12.5, color: Colors.grey.shade700, height: 1.6),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingState() {
    return Container(
      padding: const EdgeInsets.all(30),
      alignment: Alignment.center,
      child: const Column(
        children: [
          CircularProgressIndicator(color: primaryColor),
          SizedBox(height: 16),
          Text(
            "ඔබට ගැලපෙන ප්‍රශ්න සකස් කරමින්...",
            style: TextStyle(fontSize: 13, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFEDEA),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFFFB3A7)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline_rounded, size: 20, color: Colors.red),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              _errorMessage ?? '',
              style: const TextStyle(fontSize: 12.5, color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuestionsList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "${_questions.length} ප්‍රශ්න සකස් කර ඇත",
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Colors.grey.shade600,
          ),
        ),
        const SizedBox(height: 12),
        ...List.generate(_questions.length, (index) {
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFE5E1F5)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEEEDFE),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    "${index + 1}",
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: primaryColor,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _questions[index],
                    style: const TextStyle(fontSize: 13.5, height: 1.5),
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}