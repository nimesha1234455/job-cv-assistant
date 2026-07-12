import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'ai_service.dart';
import 'services/pdf_service.dart';

// ============================================================
// ===== PROJECT ENTRY MODEL (එක project එකකට controllers 3ක්) =====
// ============================================================
class _ProjectEntry {
  final TextEditingController nameController;
  final TextEditingController descController;
  final TextEditingController githubController;

  _ProjectEntry({String name = '', String desc = '', String github = ''})
      : nameController = TextEditingController(text: name),
        descController = TextEditingController(text: desc),
        githubController = TextEditingController(text: github);

  void dispose() {
    nameController.dispose();
    descController.dispose();
    githubController.dispose();
  }
}

class CVFormScreen extends StatefulWidget {
  const CVFormScreen({super.key});

  @override
  State<CVFormScreen> createState() => _CVFormScreenState();
}

class _CVFormScreenState extends State<CVFormScreen> {
  // ===== Controllers =====
  final _nameController = TextEditingController();
  final _jobTitleController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _locationController = TextEditingController();
  final _linkedinController = TextEditingController();
  final _githubController = TextEditingController();
  final _summaryController = TextEditingController();
  final _skillsController = TextEditingController();
  final _projectsController = TextEditingController();
  final _experienceController = TextEditingController();
  final _educationController = TextEditingController();
  final _certificationsController = TextEditingController();

  // ===== Projects (structured cards) =====
  final List<_ProjectEntry> _projects = [_ProjectEntry()];

  bool _isLoading = false;
  bool _isDownloadingCv = false;
  String _generatedLetter = '';
  bool _isDownloading = false;
  bool _isPolishingProjects = false;
  bool _isPolishingExperience = false;

  int _currentStep = 0;
  final int _totalSteps = 7;

  static const Color primaryColor = Color(0xFF534AB7);
  static const Color lightPurple = Color(0xFF7F77DD);

  final List<String> _stepTitles = const [
    "Personal Details",
    "Links",
    "Professional Summary",
    "Technical Skills",
    "Projects",
    "Experience & Education",
    "Certifications & Review",
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _jobTitleController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _locationController.dispose();
    _linkedinController.dispose();
    _githubController.dispose();
    _summaryController.dispose();
    _skillsController.dispose();
    _projectsController.dispose();
    _experienceController.dispose();
    _educationController.dispose();
    _certificationsController.dispose();
    for (final p in _projects) {
      p.dispose();
    }
    super.dispose();
  }

  // ============================================================
  // ===== PROJECTS: sync structured cards -> _projectsController =====
  // ============================================================
  void _syncProjectsController() {
    final blocks = <String>[];
    for (final p in _projects) {
      final name = p.nameController.text.trim();
      final desc = p.descController.text.trim();
      final github = p.githubController.text.trim();
      if (name.isEmpty && desc.isEmpty && github.isEmpty) continue;

      final lines = <String>[];
      lines.add(name.isEmpty ? "Untitled Project" : name);
      if (desc.isNotEmpty) lines.add(desc);
      if (github.isNotEmpty) lines.add("GitHub: $github");
      blocks.add(lines.join('\n'));
    }
    _projectsController.text = blocks.join('\n@@NEXT@@\n');
  }

  void _addProject() {
    setState(() {
      _projects.add(_ProjectEntry());
    });
  }

  void _removeProject(int index) {
    setState(() {
      _projects[index].dispose();
      _projects.removeAt(index);
      if (_projects.isEmpty) _projects.add(_ProjectEntry());
      _syncProjectsController();
    });
  }

  // ============================================================
  // ===== FIRESTORE SAVE =====
  // ============================================================
  Future<void> _saveCVData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    _syncProjectsController();

    try {
      await FirebaseFirestore.instance.collection('users_cv').doc(user.uid).set({
        'name': _nameController.text.trim(),
        'jobTitle': _jobTitleController.text.trim(),
        'email': _emailController.text.trim(),
        'phone': _phoneController.text.trim(),
        'location': _locationController.text.trim(),
        'linkedin': _linkedinController.text.trim(),
        'github': _githubController.text.trim(),
        'summary': _summaryController.text.trim(),
        'skills': _skillsController.text.trim(),
        'projects': _projectsController.text.trim(),
        'education': _educationController.text.trim(),
        'experience': _experienceController.text.trim(),
        'certifications': _certificationsController.text.trim(),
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

  // ============================================================
  // ===== PDF DOWNLOAD =====
  // ============================================================
  Future<void> _downloadCvPdf() async {
    _syncProjectsController();

    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text("කරුණාකර අවම වශයෙන් නම දාන්න."),
          backgroundColor: Colors.red.shade700,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      );
      return;
    }

    setState(() => _isDownloadingCv = true);
    try {
      await PDFService.shareCvPdf(
        name: _nameController.text.trim(),
        jobTitle: _jobTitleController.text.trim(),
        email: _emailController.text.trim(),
        phone: _phoneController.text.trim(),
        location: _locationController.text.trim(),
        linkedin: _linkedinController.text.trim(),
        github: _githubController.text.trim(),
        summary: _summaryController.text.trim(),
        skills: _skillsController.text.trim(),
        projects: _projectsController.text.trim(),
        experience: _experienceController.text.trim(),
        education: _educationController.text.trim(),
        certifications: _certificationsController.text.trim(),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("CV PDF දෝෂයක්: $e"),
          backgroundColor: Colors.red.shade700,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      );
    } finally {
      if (mounted) setState(() => _isDownloadingCv = false);
    }
  }

  // ============================================================
  // ===== AI POLISH (generic - other fields) =====
  // ============================================================
  Future<void> _polishFieldWithAI({
    required TextEditingController controller,
    required String sectionName,
    required void Function(bool) setLoadingState,
  }) async {
    if (controller.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("කරුණාකර මුලින්ම $sectionName ගැන යම් විස්තරයක් type කරන්න."),
          backgroundColor: Colors.orange.shade700,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      );
      return;
    }

    setState(() => setLoadingState(true));
    try {
      final result = await AIService.generateCvSection(
        sectionName: sectionName,
        rawInput: controller.text.trim(),
      );

      if (result.contains('දෝෂයක්') ||
          result.contains('"status"') ||
          result.contains('GenerativeAIException') ||
          result.contains('Server Error')) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text("AI සේවාව තාවකාලිකව busy. ටික වෙලාවකින් නැවත try කරන්න."),
            backgroundColor: Colors.orange.shade700,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
        );
        return;
      }

      setState(() {
        controller.text = result.trim();
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("$sectionName AI එකෙන් ලස්සන කරන ලදී!"),
          backgroundColor: Colors.green.shade600,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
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
      if (mounted) setState(() => setLoadingState(false));
    }
  }

  // ============================================================
  // ===== AI POLISH: PROJECTS (structured cards -> AI -> cards) =====
  // ============================================================
  Future<void> _polishProjectsWithAI() async {
    _syncProjectsController();

    if (_projectsController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text("කරුණාකර මුලින්ම අවම වශයෙන් Project එකක Name/Description එකක් දාන්න."),
          backgroundColor: Colors.orange.shade700,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      );
      return;
    }

    setState(() => _isPolishingProjects = true);
    try {
      final result = await AIService.generateCvSection(
        sectionName: "Projects",
        rawInput: _projectsController.text.trim(),
      );

      if (result.contains('දෝෂයක්') ||
          result.contains('"status"') ||
          result.contains('GenerativeAIException') ||
          result.contains('Server Error')) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text("AI සේවාව තාවකාලිකව busy. ටික වෙලාවකින් නැවත try කරන්න."),
            backgroundColor: Colors.orange.shade700,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
        );
        return;
      }

      // AI response එක නැවත project cards ලෙස split කරගැනීම
      // (github links, cards දැනටමත් තිබ්බ ඒවා index අනුව preserve වෙනවා)
      final blocks = _splitEntries(result);

      setState(() {
        for (int i = 0; i < blocks.length; i++) {
          final lines = blocks[i];
          if (lines.isEmpty) continue;
          final title = lines.first;
          final desc = lines.length > 1 ? lines.sublist(1).join('\n') : '';

          if (i < _projects.length) {
            _projects[i].nameController.text = title;
            _projects[i].descController.text = desc;
          } else {
            _projects.add(_ProjectEntry(name: title, desc: desc));
          }
        }
        _syncProjectsController();
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text("Projects AI එකෙන් ලස්සන කරන ලදී!"),
          backgroundColor: Colors.green.shade600,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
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
      if (mounted) setState(() => _isPolishingProjects = false);
    }
  }

  // ============================================================
  // ===== AI COVER LETTER (කලින් තිබ්බ එකම) =====
  // ============================================================
  Future<void> _generateCoverLetter() async {
    setState(() => _isLoading = true);
    try {
      String letter = await AIService.generateCoverLetter(
          _nameController.text, _educationController.text, _experienceController.text);

      _generatedLetter = letter;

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
        return;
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
                          child: Text("Generated Cover Letter",
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    ConstrainedBox(
                      constraints:
                      BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.45),
                      child: SingleChildScrollView(
                        child: Text(letter, style: const TextStyle(fontSize: 13.5, height: 1.6)),
                      ),
                    ),
                    const SizedBox(height: 18),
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
                                color: Colors.white, strokeWidth: 2))
                            : const Icon(Icons.download_rounded, size: 18),
                        label: Text(_isDownloading ? "Preparing..." : "Download as PDF"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFD85A30),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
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
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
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

  // ============================================================
  // ===== ATS SCORE CALCULATION =====
  // ============================================================
  Map<String, dynamic> _calculateAtsScore() {
    int score = 0;
    final List<String> tips = [];

    if (_nameController.text.trim().isNotEmpty) {
      score += 10;
    } else {
      tips.add("සම්පූර්ණ නම දාන්න");
    }

    if (_emailController.text.trim().isNotEmpty) {
      score += 10;
    } else {
      tips.add("Email එකක් දාන්න");
    }

    if (_phoneController.text.trim().isNotEmpty) {
      score += 5;
    } else {
      tips.add("දුරකථන අංකයක් දාන්න");
    }

    if (_jobTitleController.text.trim().isNotEmpty) {
      score += 5;
    } else {
      tips.add("රැකියා ශීර්ෂයක් (Job Title) දාන්න");
    }

    final summaryLen = _summaryController.text.trim().length;
    if (summaryLen >= 60) {
      score += 15;
    } else if (summaryLen > 0) {
      score += 7;
      tips.add("Professional Summary එක තව විස්තර කරන්න");
    } else {
      tips.add("Professional Summary එකක් දාන්න");
    }

    final skillsCount =
        _skillsController.text.split('\n').where((l) => l.trim().isNotEmpty).length;
    if (skillsCount >= 5) {
      score += 15;
    } else if (skillsCount > 0) {
      score += 7;
      tips.add("තව Skills කීපයක් එකතු කරන්න (අවම 5ක්)");
    } else {
      tips.add("Technical Skills දාන්න");
    }

    _syncProjectsController();
    if (_projectsController.text.trim().isNotEmpty) {
      score += 15;
    } else {
      tips.add("අවම වශයෙන් Project එකක් දාන්න");
    }

    if (_experienceController.text.trim().isNotEmpty) {
      score += 15;
    } else {
      tips.add("Work Experience එකක් දාන්න");
    }

    if (_educationController.text.trim().isNotEmpty) {
      score += 10;
    } else {
      tips.add("Education details දාන්න");
    }

    if (_certificationsController.text.trim().isNotEmpty) {
      score += 5;
    } else {
      tips.add("(Optional) සහතික තියෙනවා නම් දාන්න");
    }

    if (_linkedinController.text.trim().isNotEmpty ||
        _githubController.text.trim().isNotEmpty) {
      score += 5;
    } else {
      tips.add("(Optional) LinkedIn/GitHub link එකක් දාන්න");
    }

    return {'score': score.clamp(0, 100), 'tips': tips};
  }

  // ============================================================
  // ===== LIVE PREVIEW - entries splitter (PDF logic එකේම pattern) =====
  // ============================================================
  List<List<String>> _splitEntries(String text) {
    if (text.trim().isEmpty) return [];
    var t = text.replaceAll(RegExp(r'@@\s*NEXT\s*@@', caseSensitive: false), '@@NEXT@@');
    final blocks = t.contains('@@NEXT@@')
        ? t.split('@@NEXT@@')
        : t.split(RegExp(r'\n\s*\n'));
    return blocks
        .map((b) =>
        b.split('\n').map((l) => l.trim()).where((l) => l.isNotEmpty).toList())
        .where((lines) => lines.isNotEmpty)
        .toList();
  }

  void _openPreview() {
    _syncProjectsController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.9,
          minChildSize: 0.5,
          maxChildSize: 0.95,
          builder: (context, scrollController) {
            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Column(
                children: [
                  Container(
                    margin: const EdgeInsets.symmetric(vertical: 10),
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                    child: Row(
                      children: [
                        const Icon(Icons.remove_red_eye_outlined, color: primaryColor, size: 20),
                        const SizedBox(width: 8),
                        const Text("Resume Preview",
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                        const Spacer(),
                        IconButton(
                          icon: const Icon(Icons.close, size: 20),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1),
                  Expanded(
                    child: ListView(
                      controller: scrollController,
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 30),
                      children: _buildPreviewContent(),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  List<Widget> _buildPreviewContent() {
    final widgets = <Widget>[];

    widgets.add(Text(
      _nameController.text.trim().isEmpty ? "ඔයාගේ නම" : _nameController.text.trim(),
      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: primaryColor),
    ));
    if (_jobTitleController.text.trim().isNotEmpty) {
      widgets.add(const SizedBox(height: 2));
      widgets.add(Text(_jobTitleController.text.trim(),
          style: TextStyle(fontSize: 12, color: Colors.grey.shade700)));
    }
    widgets.add(const SizedBox(height: 6));
    widgets.add(Wrap(
      spacing: 10,
      runSpacing: 4,
      children: [
        if (_emailController.text.trim().isNotEmpty)
          Text(_emailController.text.trim(), style: const TextStyle(fontSize: 10.5)),
        if (_phoneController.text.trim().isNotEmpty)
          Text(_phoneController.text.trim(), style: const TextStyle(fontSize: 10.5)),
        if (_locationController.text.trim().isNotEmpty)
          Text(_locationController.text.trim(), style: const TextStyle(fontSize: 10.5)),
        if (_linkedinController.text.trim().isNotEmpty)
          Text(_linkedinController.text.trim(), style: const TextStyle(fontSize: 10.5)),
        if (_githubController.text.trim().isNotEmpty)
          Text(_githubController.text.trim(), style: const TextStyle(fontSize: 10.5)),
      ],
    ));
    widgets.add(const SizedBox(height: 10));
    widgets.add(Container(height: 2, color: primaryColor));

    if (_summaryController.text.trim().isNotEmpty) {
      widgets.addAll(_previewSection(
          "PROFESSIONAL SUMMARY", [Text(_summaryController.text.trim(), style: _previewBody)]));
    }

    if (_skillsController.text.trim().isNotEmpty) {
      widgets.addAll(_previewSection("TECHNICAL SKILLS", _previewEntryBlocks(_skillsController.text)));
    }

    if (_projectsController.text.trim().isNotEmpty) {
      widgets.addAll(_previewSection("PROJECTS", _previewEntryBlocks(_projectsController.text)));
    }

    if (_experienceController.text.trim().isNotEmpty) {
      widgets.addAll(_previewSection("EXPERIENCE", _previewEntryBlocks(_experienceController.text)));
    }

    if (_educationController.text.trim().isNotEmpty) {
      widgets.addAll(_previewSection("EDUCATION", _previewBulletList(_educationController.text)));
    }

    if (_certificationsController.text.trim().isNotEmpty) {
      widgets.addAll(
          _previewSection("CERTIFICATIONS", _previewBulletList(_certificationsController.text)));
    }

    if (widgets.length <= 3) {
      widgets.add(const SizedBox(height: 40));
      widgets.add(Center(
        child: Text("තව fields පුරවන්න, preview එක update වෙයි",
            style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
      ));
    }

    return widgets;
  }

  static const _previewBody = TextStyle(fontSize: 11, height: 1.5);
  static const _previewTitle = TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold);

  List<Widget> _previewSection(String title, List<Widget> content) {
    return [
      const SizedBox(height: 14),
      Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: primaryColor)),
      const Padding(
        padding: EdgeInsets.only(top: 3, bottom: 6),
        child: Divider(height: 1, color: primaryColor),
      ),
      ...content,
    ];
  }

  List<Widget> _previewBulletList(String text) {
    final lines = text.split('\n').map((l) => l.trim()).where((l) => l.isNotEmpty).toList();
    return lines
        .map((l) => Padding(
      padding: const EdgeInsets.only(bottom: 3),
      child: Text("•  $l", style: _previewBody),
    ))
        .toList();
  }

  List<Widget> _previewEntryBlocks(String text) {
    final blocks = _splitEntries(text);
    final widgets = <Widget>[];
    for (final lines in blocks) {
      if (lines.isEmpty) continue;
      final title = lines.first;
      final rest = lines.length > 1 ? lines.sublist(1) : <String>[];
      widgets.add(Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: _previewTitle),
            const SizedBox(height: 2),
            ...rest.map((l) => Padding(
              padding: const EdgeInsets.only(bottom: 2, left: 4),
              child: Text("-  $l", style: _previewBody),
            )),
          ],
        ),
      ));
    }
    return widgets;
  }

  // ============================================================
  // ===== NAVIGATION =====
  // ============================================================
  void _nextStep() {
    if (_currentStep < _totalSteps - 1) {
      setState(() => _currentStep++);
    }
  }

  void _prevStep() {
    if (_currentStep > 0) {
      setState(() => _currentStep--);
    } else {
      Navigator.pop(context);
    }
  }

  // ============================================================
  // ===== BUILD =====
  // ============================================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF8FF),
      body: SafeArea(
        child: Column(
          children: [
            // ===== Header + Progress =====
            Container(
              padding: const EdgeInsets.fromLTRB(8, 12, 20, 18),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [primaryColor, lightPurple],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      IconButton(
                        onPressed: _prevStep,
                        icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                      ),
                      const SizedBox(width: 2),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Step ${_currentStep + 1}/$_totalSteps  •  ${_stepTitles[_currentStep]}",
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: List.generate(_totalSteps, (i) {
                      final active = i <= _currentStep;
                      return Expanded(
                        child: Container(
                          margin: EdgeInsets.only(right: i == _totalSteps - 1 ? 0 : 4),
                          height: 4,
                          decoration: BoxDecoration(
                            color: active ? Colors.white : Colors.white.withOpacity(0.3),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      );
                    }),
                  ),
                ],
              ),
            ),

            // ===== Step content =====
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 20, 18, 20),
                child: _buildStepContent(_currentStep),
              ),
            ),

            // ===== Preview + Nav buttons =====
            Container(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 16),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8, offset: const Offset(0, -2))],
              ),
              child: Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    height: 44,
                    child: OutlinedButton.icon(
                      onPressed: _openPreview,
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: primaryColor, width: 1.4),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      icon: const Icon(Icons.remove_red_eye_outlined, size: 18, color: primaryColor),
                      label: const Text("Preview Resume",
                          style: TextStyle(color: primaryColor, fontWeight: FontWeight.w600, fontSize: 13)),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 46,
                          child: OutlinedButton(
                            onPressed: _prevStep,
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(color: Colors.grey.shade400),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            child: Text(_currentStep == 0 ? "ආපසු" : "පසුබට",
                                style: TextStyle(color: Colors.grey.shade700, fontWeight: FontWeight.w600)),
                          ),
                        ),
                      ),
                      if (_currentStep < _totalSteps - 1) ...[
                        const SizedBox(width: 12),
                        Expanded(
                          child: SizedBox(
                            height: 46,
                            child: ElevatedButton(
                              onPressed: () {
                                _syncProjectsController();
                                _nextStep();
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: primaryColor,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                              child: const Text("ඊළඟට →", style: TextStyle(fontWeight: FontWeight.w600)),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepContent(int step) {
    switch (step) {
      case 0:
        return _card([
          _buildField(controller: _nameController, label: "සම්පූර්ණ නම", hint: "e.g. Nimesha Madushani", icon: Icons.badge_outlined),
          const SizedBox(height: 14),
          _buildField(controller: _jobTitleController, label: "රැකියා ශීර්ෂය / Title", hint: "e.g. Mobile App Developer", icon: Icons.work_outline_rounded),
          const SizedBox(height: 14),
          _buildField(controller: _emailController, label: "Email", hint: "e.g. name@gmail.com", icon: Icons.email_outlined),
          const SizedBox(height: 14),
          _buildField(controller: _phoneController, label: "දුරකථන අංකය", hint: "e.g. +94771234567", icon: Icons.phone_outlined),
          const SizedBox(height: 14),
          _buildField(controller: _locationController, label: "ස්ථානය", hint: "e.g. Badulla, Sri Lanka", icon: Icons.location_on_outlined),
        ]);
      case 1:
        return _card([
          _buildField(controller: _linkedinController, label: "LinkedIn (Optional)", hint: "e.g. linkedin.com/in/yourname", icon: Icons.link_outlined),
          const SizedBox(height: 14),
          _buildField(controller: _githubController, label: "GitHub (Optional)", hint: "e.g. github.com/yourname", icon: Icons.code_outlined),
        ]);
      case 2:
        return _card([
          _buildField(controller: _summaryController, label: "Professional Summary", hint: "e.g. Mobile application developer with experience in...", icon: Icons.notes_outlined, maxLines: 6),
        ]);
      case 3:
        return _card([
          _buildField(controller: _skillsController, label: "Technical Skills (එක Skill එකක් එක line එකකට)", hint: "Flutter\nFirebase\nMySQL\nJava", icon: Icons.build_outlined, maxLines: 8),
        ]);
      case 4:
        return _card([
          Text("Projects", style: TextStyle(fontSize: 11, color: Colors.grey.shade500)),
          const SizedBox(height: 10),
          ...List.generate(_projects.length, (i) => _buildProjectCard(i)),
          const SizedBox(height: 4),
          SizedBox(
            width: double.infinity,
            height: 42,
            child: OutlinedButton.icon(
              onPressed: _addProject,
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: primaryColor, width: 1.2),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              icon: const Icon(Icons.add_rounded, size: 18, color: primaryColor),
              label: const Text("Add Project",
                  style: TextStyle(color: primaryColor, fontWeight: FontWeight.w600, fontSize: 13)),
            ),
          ),
          const SizedBox(height: 10),
          _aiPolishButton(
            isLoading: _isPolishingProjects,
            label: "AI ලවා Projects ලස්සන කරන්න",
            onPressed: _polishProjectsWithAI,
          ),
        ]);
      case 5:
        return _card([
          _buildField(controller: _experienceController, label: "රැකියා පළපුරුද්ද (රළු notes ලියන්න)", hint: "e.g. IT lab assistant, SLIATE, 2023 to now", icon: Icons.work_history_outlined, maxLines: 6),
          const SizedBox(height: 8),
          _aiPolishButton(
            isLoading: _isPolishingExperience,
            label: "AI ලවා Experience ලස්සන කරන්න",
            onPressed: () => _polishFieldWithAI(controller: _experienceController, sectionName: "Work Experience", setLoadingState: (v) => _isPolishingExperience = v),
          ),
          const SizedBox(height: 18),
          _buildField(controller: _educationController, label: "අධ්‍යාපන සුදුසුකම් (එකක් එක line එකකට)", hint: "HND in IT - SLIATE (2028)", icon: Icons.school_outlined, maxLines: 4),
        ]);
      case 6:
        final ats = _calculateAtsScore();
        final int score = ats['score'];
        final List<String> tips = ats['tips'];
        Color scoreColor = score >= 75 ? Colors.green.shade600 : (score >= 45 ? Colors.orange.shade700 : Colors.red.shade600);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _card([
              _buildField(controller: _certificationsController, label: "සහතික (Optional, එකක් එක line එකකට)", hint: "IBM Cybersecurity Analyst - Coursera", icon: Icons.verified_outlined, maxLines: 3),
            ]),
            const SizedBox(height: 18),

            // ===== ATS Score Card =====
            Container(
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
                      Icon(Icons.speed_rounded, color: scoreColor, size: 20),
                      const SizedBox(width: 8),
                      const Text("ATS Score", style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                      const Spacer(),
                      Text("$score/100",
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: scoreColor)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: score / 100,
                      minHeight: 8,
                      backgroundColor: Colors.grey.shade200,
                      color: scoreColor,
                    ),
                  ),
                  if (tips.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    Text("Score එක වැඩි කරගන්න:",
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.grey.shade700)),
                    const SizedBox(height: 6),
                    ...tips.take(5).map((t) => Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.circle, size: 5, color: Colors.grey.shade500),
                          const SizedBox(width: 6),
                          Expanded(child: Text(t, style: TextStyle(fontSize: 11.5, color: Colors.grey.shade700))),
                        ],
                      ),
                    )),
                  ] else
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Text("👍 CV එක සම්පූර්ණයි! හොඳ තත්වයක!",
                          style: TextStyle(fontSize: 12, color: Colors.green.shade700, fontWeight: FontWeight.w600)),
                    ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            SizedBox(
              width: double.infinity,
              height: 46,
              child: OutlinedButton.icon(
                onPressed: _saveCVData,
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: primaryColor, width: 1.5),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                icon: const Icon(Icons.save_outlined, size: 18, color: primaryColor),
                label: const Text("Save CV data",
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: primaryColor)),
              ),
            ),
            const SizedBox(height: 12),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: _isDownloadingCv ? null : _downloadCvPdf,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                icon: _isDownloadingCv
                    ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Icon(Icons.picture_as_pdf_outlined, size: 18),
                label: Text(_isDownloadingCv ? "Preparing PDF..." : "Download CV as PDF",
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
              ),
            ),
            const SizedBox(height: 12),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: _isLoading ? null : _generateCoverLetter,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFD85A30),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                icon: _isLoading
                    ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Icon(Icons.auto_awesome_rounded, size: 18),
                label: Text(_isLoading ? "Generating..." : "Generate AI cover letter",
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
              ),
            ),
          ],
        );
      default:
        return const SizedBox();
    }
  }

  Widget _card(List<Widget> children) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E1F5)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
    );
  }

  // ============================================================
  // ===== PROJECT CARD WIDGET (Name + Description + GitHub link) =====
  // ============================================================
  Widget _buildProjectCard(int index) {
    final p = _projects[index];
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F5FC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E1F5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text("Project ${index + 1}",
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: primaryColor)),
              const Spacer(),
              if (_projects.length > 1)
                InkWell(
                  onTap: () => _removeProject(index),
                  borderRadius: BorderRadius.circular(6),
                  child: const Padding(
                    padding: EdgeInsets.all(4),
                    child: Icon(Icons.delete_outline_rounded, size: 19, color: Colors.redAccent),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          _projectField(
            controller: p.nameController,
            hint: "Project Name (e.g. Blood Donation App)",
            icon: Icons.folder_outlined,
          ),
          const SizedBox(height: 8),
          _projectField(
            controller: p.descController,
            hint: "Description (e.g. Flutter, Firebase, admin login)",
            icon: Icons.notes_outlined,
            maxLines: 3,
          ),
          const SizedBox(height: 8),
          _projectField(
            controller: p.githubController,
            hint: "GitHub link (e.g. github.com/you/project)",
            icon: Icons.link_outlined,
          ),
        ],
      ),
    );
  }

  Widget _projectField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      style: const TextStyle(fontSize: 13),
      onChanged: (_) => setState(_syncProjectsController),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(fontSize: 12.5, color: Colors.grey.shade400),
        prefixIcon: Padding(
          padding: EdgeInsets.only(bottom: maxLines > 1 ? 36 : 0),
          child: Icon(icon, size: 16, color: const Color(0xFFA09BD6)),
        ),
        filled: true,
        fillColor: Colors.white,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(9),
          borderSide: const BorderSide(color: Color(0xFFD8D4ED)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(9),
          borderSide: const BorderSide(color: Color(0xFFD8D4ED)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(9),
          borderSide: const BorderSide(color: primaryColor, width: 1.4),
        ),
      ),
    );
  }

  Widget _aiPolishButton({required bool isLoading, required String label, required VoidCallback onPressed}) {
    return SizedBox(
      width: double.infinity,
      height: 38,
      child: OutlinedButton.icon(
        onPressed: isLoading ? null : onPressed,
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: const Color(0xFF854F0B).withOpacity(0.4)),
          backgroundColor: const Color(0xFFFAEEDA),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
        icon: isLoading
            ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF854F0B)))
            : const Icon(Icons.auto_awesome_rounded, size: 15, color: Color(0xFF854F0B)),
        label: Text(isLoading ? "AI ලියමින්..." : label,
            style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: Color(0xFF854F0B))),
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
        Text(label, style: TextStyle(fontSize: 11, color: Colors.grey.shade500)),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          maxLines: maxLines,
          style: const TextStyle(fontSize: 13.5),
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(fontSize: 13, color: Colors.grey.shade400),
            prefixIcon: Padding(
              padding: EdgeInsets.only(bottom: maxLines > 1 ? 36 : 0),
              child: Icon(icon, size: 17, color: const Color(0xFFA09BD6)),
            ),
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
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