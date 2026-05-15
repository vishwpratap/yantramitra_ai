import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../models/problem.dart';
import '../providers/language_provider.dart';
import '../providers/diagnosis_provider.dart';
import '../services/diagnostic_decision_tree_engine.dart';
import '../services/groq_vision_service.dart';
import '../widgets/severity_badge.dart';
import 'solution_screen.dart';

class DiagnosisScreen extends StatefulWidget {
  const DiagnosisScreen({super.key});

  @override
  State<DiagnosisScreen> createState() => _DiagnosisScreenState();
}

class _DiagnosisScreenState extends State<DiagnosisScreen> {
  final TextEditingController _controller = TextEditingController();
  bool _hasSearched = false;
  bool _groqBusy = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _performSearch() {
    if (_controller.text.trim().isEmpty) return;
    FocusScope.of(context).unfocus();
    final languageProvider = context.read<LanguageProvider>();
    final diagnosisProvider = context.read<DiagnosisProvider>();
    
    diagnosisProvider.diagnose(_controller.text.trim(), languageProvider.currentLanguage);
    setState(() {
      _hasSearched = true;
    });
  }

  void _snack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _runGroqPhotoEnhancement(LanguageProvider languageProvider) async {
    final mr = languageProvider.isMarathi();

    if (!GroqVisionService.isConfigured) {
      _snack(
        mr
            ? 'Groq API की सेट नाही. बिल्ड: --dart-define=GROQ_API_KEY=...'
            : 'Groq API key not set. Build with: --dart-define=GROQ_API_KEY=your_key',
      );
      return;
    }

    final agreed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(mr ? 'इंटरनेट व Groq AI' : 'Internet & Groq AI'),
        content: Text(
          mr
              ? 'हा पर्याय इंटरनेट साठी आहे. आपला फोटो Groq क्लाउडवरील AI मॉडेलला पाठवला जाईल (Groq गोपनीयता धोरण लागू). पुढे जायचे?'
              : 'This step needs the internet. Your photo will be sent to Groq’s cloud vision model (see Groq’s privacy policy). Continue?',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(mr ? 'रद्द' : 'Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(mr ? 'पुढे' : 'Continue')),
        ],
      ),
    );
    if (agreed != true || !mounted) return;

    setState(() => _groqBusy = true);
    final online = await GroqVisionService.hasUsableInternet();
    setState(() => _groqBusy = false);
    if (!mounted) return;

    if (!online) {
      _snack(
        mr
            ? 'इंटरनेट उपलब्ध नाही. Wi‑Fi किंवा मोबाईल डेटा तपासा.'
            : 'No working internet. Check Wi‑Fi or mobile data.',
      );
      return;
    }

    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(mr ? 'गॅलरी' : 'Gallery'),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: Text(mr ? 'कॅमेरा' : 'Camera'),
              onTap: () => Navigator.pop(ctx, ImageSource.camera),
            ),
          ],
        ),
      ),
    );
    if (source == null || !mounted) return;

    final picker = ImagePicker();
    final xfile = await picker.pickImage(
      source: source,
      maxWidth: 2048,
      maxHeight: 2048,
      imageQuality: 88,
    );
    if (xfile == null || !mounted) return;

    setState(() => _groqBusy = true);
    if (!mounted) return;
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => PopScope(
        canPop: false,
        child: AlertDialog(
          content: Row(
            children: [
              const CircularProgressIndicator(),
              const SizedBox(width: 20),
              Expanded(
                child: Text(
                  mr
                      ? 'फोटो Groq ला पाठवत आहे… कृपया थांबा.'
                      : 'Sending photo to Groq… please wait.',
                ),
              ),
            ],
          ),
        ),
      ),
    );

    try {
      final raw = await xfile.readAsBytes();
      final hints = await GroqVisionService.instance.analyzeTractorPhoto(
        imageBytes: Uint8List.fromList(raw),
        farmerTextHint: _controller.text,
        useMarathi: mr,
      );
      if (mounted) Navigator.of(context).pop();

      final prefix = mr ? '[Groq AI सूचना]' : '[Groq AI hints]';
      final merged = _controller.text.trim().isEmpty
          ? '$prefix\n$hints'
          : '${_controller.text.trim()}\n\n$prefix\n$hints';
      _controller.text = merged;
      _controller.selection = TextSelection.collapsed(offset: merged.length);

      if (mounted) {
        _snack(
          mr
              ? 'AI सूचना खाली जोडल्या. आवश्यक असल्यास सुधारा नंतर \'निदान करा\' दाबा.'
              : 'AI hints added below. Edit if needed, then tap Diagnose.',
        );
      }
    } catch (e) {
      if (mounted) Navigator.of(context).pop();
      _snack(mr ? 'त्रुटी: $e' : 'Error: $e');
    } finally {
      if (mounted) setState(() => _groqBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Consumer<LanguageProvider>(
          builder: (context, languageProvider, child) {
            return Text(
              languageProvider.isMarathi() ? 'समस्या शोधा' : 'Diagnose Problem',
            );
          },
        ),
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
      ),
      body: Consumer<LanguageProvider>(
        builder: (context, languageProvider, child) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(height: _hasSearched ? 8 : 20),
                Text(
                  languageProvider.isMarathi()
                      ? 'आपल्या यंत्राच्या समस्येचे वर्णन करा'
                      : 'Describe your machinery problem',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  languageProvider.isMarathi()
                      ? 'उदा: इंजिन सुरू होत नाही, ब्रेक काम करत नाहीत, अत्यधिक तापमान'
                      : 'Example: engine not starting, brakes not working, overheating',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade600,
                  ),
                ),
                SizedBox(height: _hasSearched ? 12 : 20),
                TextField(
                  controller: _controller,
                  maxLines: _hasSearched ? 2 : 4,
                  decoration: InputDecoration(
                    hintText: languageProvider.isMarathi()
                        ? 'येथे आपली समस्या लिहा...'
                        : 'Type your problem here...',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: Colors.grey.shade50,
                  ),
                ),
                SizedBox(height: _hasSearched ? 12 : 20),
                ElevatedButton(
                  onPressed: _performSearch,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2E7D32),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Consumer<DiagnosisProvider>(
                    builder: (context, diagnosisProvider, child) {
                      if (diagnosisProvider.isDiagnosing) {
                        return const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        );
                      }
                      return Text(
                        languageProvider.isMarathi() ? 'निदान करा' : 'Diagnose',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: _groqBusy
                      ? null
                      : () => _runGroqPhotoEnhancement(languageProvider),
                  icon: _groqBusy
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.camera_alt_outlined),
                  label: Text(
                    languageProvider.isMarathi()
                        ? 'फोटोने मदत घ्या (Groq AI)'
                        : 'Use Photo Assist (Groq AI)',
                  ),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    side: BorderSide(color: Colors.green.shade300),
                    foregroundColor: const Color(0xFF2E7D32),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                if (_hasSearched) ...[
                  const SizedBox(height: 8),
                  Text(
                    languageProvider.isMarathi()
                        ? 'जुळणाऱ्या समस्या खाली स्क्रोल करून निवडा.'
                        : 'Scroll matching issues below and tap the closest one.',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey.shade700,
                    ),
                  ),
                ],
                Consumer2<DiagnosisProvider, LanguageProvider>(
                  builder: (context, diagnosisProvider, languageProvider, child) {
                    if (!diagnosisProvider.hasDecisionTree) {
                      return const SizedBox.shrink();
                    }
                    final isMr = languageProvider.isMarathi();
                    final q = diagnosisProvider
                            .currentDecisionQuestion(languageProvider.currentLanguage) ??
                        '';
                    return Container(
                      margin: const EdgeInsets.only(top: 12),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.lightGreen.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.lightGreen.shade200),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isMr
                                ? 'निर्णय वृक्ष निदान (${diagnosisProvider.decisionTreeQuestionIndex + 1}/${diagnosisProvider.decisionTreeQuestionCount})'
                                : 'Diagnostic Decision Tree (${diagnosisProvider.decisionTreeQuestionIndex + 1}/${diagnosisProvider.decisionTreeQuestionCount})',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.green.shade900,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            q,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              FilledButton(
                                onPressed: () => diagnosisProvider.answerDecisionQuestion(
                                  DecisionAnswer.yes,
                                  languageProvider.currentLanguage,
                                ),
                                child: Text(isMr ? 'होय' : 'Yes'),
                              ),
                              FilledButton.tonal(
                                onPressed: () => diagnosisProvider.answerDecisionQuestion(
                                  DecisionAnswer.no,
                                  languageProvider.currentLanguage,
                                ),
                                child: Text(isMr ? 'नाही' : 'No'),
                              ),
                              OutlinedButton(
                                onPressed: () => diagnosisProvider.answerDecisionQuestion(
                                  DecisionAnswer.notSure,
                                  languageProvider.currentLanguage,
                                ),
                                child: Text(isMr ? 'नक्की नाही' : 'Not Sure'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 20),
                if (_hasSearched)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.green.shade100),
                    ),
                    child: Consumer<DiagnosisProvider>(
                      builder: (context, diagnosisProvider, child) {
                        final isMr = languageProvider.isMarathi();

                        if (diagnosisProvider.isDiagnosing) {
                          return const Center(
                            child: Padding(
                              padding: EdgeInsets.symmetric(vertical: 28),
                              child: CircularProgressIndicator(),
                            ),
                          );
                        }

                        final noMatch = diagnosisProvider.errorMessage != null &&
                            diagnosisProvider.diagnosisCandidates.isEmpty &&
                            diagnosisProvider.currentProblem == null;

                        if (noMatch) {
                          return _buildErrorCard(
                            context,
                            diagnosisProvider.errorMessage!,
                            isMr,
                          );
                        }

                        if (diagnosisProvider.currentProblem != null) {
                          return _buildResultCard(
                            context,
                            diagnosisProvider.currentProblem!,
                            isMr,
                          );
                        }

                        if (diagnosisProvider.diagnosisCandidates.isNotEmpty) {
                          return _buildCandidatesPanel(
                            context,
                            diagnosisProvider,
                            isMr,
                          );
                        }

                        return const SizedBox.shrink();
                      },
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildErrorCard(BuildContext context, String message, bool isMarathi) {
    return Card(
      color: Colors.red.shade50,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 60,
              color: Colors.red.shade700,
            ),
            const SizedBox(height: 16),
            Text(
              message,
              style: const TextStyle(
                fontSize: 16,
                color: Colors.red,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () {
                setState(() {
                  _hasSearched = false;
                });
                context.read<DiagnosisProvider>().clearDiagnosis();
              },
              icon: const Icon(Icons.refresh),
              label: Text(isMarathi ? 'पुन्हा प्रयत्न करा' : 'Try Again'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultCard(BuildContext context, Problem problem, bool isMarathi) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.check_circle,
                  size: 40,
                  color: Colors.green.shade700,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    isMarathi ? 'समस्या ओळखली!' : 'Problem Identified!',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2E7D32),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              problem.getTitle(isMarathi ? 'mr' : 'en'),
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              problem.getDescription(isMarathi ? 'mr' : 'en'),
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey.shade700,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const SolutionScreen(),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2E7D32),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  isMarathi ? 'उपाय पहा' : 'View Solution',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _categoryLabel(String cat, bool isMarathi) {
    if (isMarathi) {
      switch (cat) {
        case 'engine':
          return 'इंजिन';
        case 'wheels':
          return 'चाके / टायर';
        case 'brakes':
          return 'ब्रेक';
        case 'pto':
          return 'पीटीओ';
        case 'hydraulic':
          return 'हायड्रॉलिक';
        case 'electrical':
          return 'विद्युत';
        case 'steering':
          return 'स्टीयरिंग';
        case 'transmission':
          return 'ट्रांसमिशन';
        case 'cooling':
          return 'थंडावरण / रेडिएटर';
        case 'exhaust':
          return 'एग्झॉस्ट / धूर';
        case 'fuel':
          return 'इंधन / डीझेल';
        case 'filters':
          return 'फिल्टर';
        case 'lights':
          return 'दिवे';
        case 'belts':
          return 'बेल्ट';
        case 'clutch':
          return 'क्लच';
        case 'hitch':
          return 'हिच / ड्रॉबार';
        default:
          return cat;
      }
    }
    switch (cat) {
      case 'engine':
        return 'Engine';
      case 'wheels':
        return 'Wheels / tires';
      case 'brakes':
        return 'Brakes';
      case 'pto':
        return 'PTO';
      case 'hydraulic':
        return 'Hydraulic';
      case 'electrical':
        return 'Electrical';
      case 'steering':
        return 'Steering';
      case 'transmission':
        return 'Transmission';
      case 'cooling':
        return 'Cooling / radiator';
      case 'exhaust':
        return 'Exhaust / smoke';
      case 'fuel':
        return 'Fuel / diesel';
      case 'filters':
        return 'Filters';
      case 'lights':
        return 'Lights';
      case 'belts':
        return 'Belts';
      case 'clutch':
        return 'Clutch';
      case 'hitch':
        return 'Hitch / drawbar';
      default:
        if (cat.isEmpty) return cat;
        return '${cat[0].toUpperCase()}${cat.substring(1)}';
    }
  }

  Widget _buildCandidatesPanel(
    BuildContext context,
    DiagnosisProvider diagnosisProvider,
    bool isMarathi,
  ) {
    final lang = isMarathi ? 'mr' : 'en';
    final visible = diagnosisProvider.visibleCandidates;
    final info = diagnosisProvider.diagnosisInfoMessage;
    final categories = diagnosisProvider.candidateCategories;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (info != null) ...[
          Material(
            color: Colors.amber.shade50,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.tips_and_updates, color: Colors.amber.shade900),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      info,
                      style: TextStyle(
                        fontSize: 14,
                        height: 1.4,
                        color: Colors.amber.shade900,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
        Text(
          isMarathi
              ? 'खालीलपैकी कोणती समस्या आपल्या यंत्राशी जुळते?'
              : 'Which issue sounds most like yours?',
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          isMarathi
              ? 'क्षेत्रानुसार गाळणे (पर्यायी) — एका कार्डवर टॅप करा.'
              : 'Optional: narrow by area, then tap a card to open steps.',
          style: TextStyle(
            fontSize: 13,
            color: Colors.grey.shade700,
          ),
        ),
        const SizedBox(height: 12),
        if (categories.length > 1 || diagnosisProvider.categoryFilter != null)
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilterChip(
                label: Text(isMarathi ? 'सर्व' : 'All'),
                selected: diagnosisProvider.categoryFilter == null,
                onSelected: (_) => diagnosisProvider.setCategoryFilter(null),
              ),
              ...categories.map(
                (cat) => FilterChip(
                  label: Text(_categoryLabel(cat, isMarathi)),
                  selected: diagnosisProvider.categoryFilter == cat,
                  onSelected: (selected) {
                    diagnosisProvider.setCategoryFilter(
                      selected ? cat : null,
                    );
                  },
                ),
              ),
            ],
          ),
        if (categories.length > 1 || diagnosisProvider.categoryFilter != null)
          const SizedBox(height: 12),
        if (visible.isEmpty && diagnosisProvider.categoryFilter != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: TextButton(
              onPressed: () => diagnosisProvider.setCategoryFilter(null),
              child: Text(
                isMarathi
                    ? 'या गटात निकाल नाहीत — फिल्टर काढा'
                    : 'No matches in this category — clear filter',
              ),
            ),
          ),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
            itemCount: visible.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final c = visible[index];
              final top = diagnosisProvider.diagnosisCandidates.isNotEmpty
                  ? diagnosisProvider.diagnosisCandidates.first
                  : null;
              final isBest =
                  top != null && c.problem.id == top.problem.id && c.score >= 10;

              return Material(
                color: Colors.white,
                elevation: 2,
                borderRadius: BorderRadius.circular(12),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => diagnosisProvider.selectCandidate(c.problem),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                c.problem.getTitle(lang),
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            if (isBest)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF2E7D32)
                                      .withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  isMarathi ? 'शिफारस' : 'Best match',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF2E7D32),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          c.problem.getDescription(lang),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade700,
                            height: 1.35,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            SeverityBadge(
                              severity: c.problem.severity,
                              language: lang,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              _categoryLabel(c.problem.category, isMarathi),
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}
