import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'ai_service.dart'; // AI සේවාව import කිරීම
import 'services/pdf_service.dart'; // PDF සේවාව import කිරීම

class CVFormScreen extends StatefulWidget {
  const CVFormScreen({super.key});

  @override
  State<CVFormScreen> createState() => _CVFormScreenState();
}

class _CVFormScreenState extends State<CVFormScreen> {
  final _nameController = TextEditingController();
  final _educationController = TextEditingController();
  final _experienceController = TextEditingController();
  bool _isLoading = false;
  String _generatedLetter = '';
  bool _isDownloading = false;

  static const Color primaryColor = Color(0xFF534AB7);
  static const Color lightPurple = Color(0xFF7F77DD);

  @override
  void dispose() {
    _nameController.dispose();
    _educationController.dispose();
    _experienceController.dispose();
    super.dispose();
  }

  Future<void> _saveCVData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      await FirebaseFirestore.instance.collection('users_cv').doc(user.uid).set({
        'name': _nameController.text.trim(),
        'education': _educationController.text.trim(),
        'experience': _experienceController.text.trim(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text("CV දත්ත සාර්ථකව සුරක්ෂිත විය!"),
          backgroundColor: Colors.green.shade600,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("දෝෂයක්: $e"),
          backgroundColor: Colors.red.shade700,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      );
    }
  }

  Future<void> _generateCoverLetter() async {
    setState(() => _isLoading = true);
    try {
      String letter = await AIService.generateCoverLetter(
          _nameController.text, _educationController.text, _experienceController.text);

      _generatedLetter = letter; // letter එක state එකේ save කරගන්නවා

      // AI Service එකෙන් error message එකක් ආවොත් check කරනවා
      if (letter.contains('දෝෂයක්') ||
          letter.contains('"status"') ||
          letter.contains('GenerativeAIException') ||
          letter.contains('Server Error')) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text("AI සේවාව තාවකාලිකව busy. ටික වෙලාවකින් නැවත try කරන්න."),
            backgroundColor: Colors.orange.shade700,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
        );
        return; // dialog එක නොපෙන්වා stop කරනවා
      }

      if (!mounted) return;
      showDialog(
        context: context,
        builder: (_) => StatefulBuilder(
          builder: (context, setDialogState) {
            return Dialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: const Color(0xFFFAEEDA),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.auto_awesome_rounded,
                              size: 18, color: Color(0xFF854F0B)),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Text(
                            "Generated Cover Letter",
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        maxHeight: MediaQuery.of(context).size.height * 0.45,
                      ),
                      child: SingleChildScrollView(
                        child: Text(
                          letter,
                          style: const TextStyle(fontSize: 13.5, height: 1.6),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),

                    // ===== Download PDF Button =====
                    SizedBox(
                      width: double.infinity,
                      height: 44,
                      child: ElevatedButton.icon(
                        onPressed: _isDownloading
                            ? null
                            : () async {
                          setDialogState(() => _isDownloading = true);
                          try {
                            await PDFService.shareCoverLetterPdf(
                              name: _nameController.text.trim(),
                              coverLetterText: _generatedLetter,
                            );
                          } catch (e) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text("PDF දෝෂයක්: $e")),
                              );
                            }
                          } finally {
                            setDialogState(() => _isDownloading = false);
                          }
                        },
                        icon: _isDownloading
                            ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                            : const Icon(Icons.download_rounded, size: 18),
                        label: Text(_isDownloading ? "Preparing..." : "Download as PDF"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFD85A30),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),

                    SizedBox(
                      width: double.infinity,
                      height: 42,
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: primaryColor),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: const Text("Close",
                            style: TextStyle(fontWeight: FontWeight.w600, color: primaryColor)),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("AI දෝෂයක්: $e"),
          backgroundColor: Colors.red.shade700,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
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
                      "Create CV",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      "Build your profile",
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

          // ===== Form Body =====
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(18, 20, 18, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: const Color(0xFFEEEDFE),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.person_outline_rounded,
                            size: 15, color: primaryColor),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        "Personal details",
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey.shade700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // ===== Form Card =====
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFE5E1F5)),
                    ),
                    child: Column(
                      children: [
                        _buildField(
                          controller: _nameController,
                          label: "සම්පූර්ණ නම",
                          hint: "e.g. Nimesha Madushani",
                          icon: Icons.badge_outlined,
                        ),
                        const SizedBox(height: 14),
                        _buildField(
                          controller: _educationController,
                          label: "අධ්‍යාපන සුදුසුකම්",
                          hint: "e.g. BSc in IT, SLIATE",
                          icon: Icons.school_outlined,
                          maxLines: 3,
                        ),
                        const SizedBox(height: 14),
                        _buildField(
                          controller: _experienceController,
                          label: "රැකියා පළපුරුද්ද",
                          hint: "e.g. Flutter Developer Intern",
                          icon: Icons.work_outline_rounded,
                          maxLines: 3,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),

                  // ===== Save Button =====
                  SizedBox(
                    width: double.infinity,
                    height: 46,
                    child: OutlinedButton.icon(
                      onPressed: _saveCVData,
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: primaryColor, width: 1.5),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(Icons.save_outlined,
                          size: 18, color: primaryColor),
                      label: const Text(
                        "Save CV data",
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: primaryColor,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // ===== Generate AI Cover Letter Button =====
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: _isLoading ? null : _generateCoverLetter,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFD85A30),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: _isLoading
                          ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                          : const Icon(Icons.auto_awesome_rounded, size: 18),
                      label: Text(
                        _isLoading ? "Generating..." : "Generate AI cover letter",
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),

                  // ===== Info note =====
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEEEDFE),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.info_outline_rounded,
                            size: 15, color: primaryColor),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            "Fill all fields and save your CV data before generating an AI cover letter for best results.",
                            style: TextStyle(
                              fontSize: 11,
                              color: primaryColor.withOpacity(0.85),
                              height: 1.5,
                            ),
                          ),
                        ),
                      ],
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

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          maxLines: maxLines,
          style: const TextStyle(fontSize: 13.5),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(fontSize: 13, color: Colors.grey.shade400),
            prefixIcon: Padding(
              padding: EdgeInsets.only(bottom: maxLines > 1 ? 36 : 0),
              child: Icon(icon, size: 17, color: const Color(0xFFA09BD6)),
            ),
            isDense: true,
            contentPadding:
            const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Color(0xFFD8D4ED)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Color(0xFFD8D4ED)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: primaryColor, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }
}