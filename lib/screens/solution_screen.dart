import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../providers/language_provider.dart';
import '../providers/diagnosis_provider.dart';
import '../services/mechanic_service.dart';
import '../services/tts_service.dart';
import '../widgets/severity_badge.dart';
import '../widgets/solution_step_card.dart';
import '../utils/app_colors.dart';

class SolutionScreen extends StatefulWidget {
  const SolutionScreen({super.key});

  @override
  State<SolutionScreen> createState() => _SolutionScreenState();
}

class _SolutionScreenState extends State<SolutionScreen> {
  final TTSService _ttsService = TTSService();
  final MechanicService _mechanicService = MechanicService();
  bool _isSpeaking = false;
  final Set<int> _checkedSafetySteps = <int>{};
  int? _lastProblemId;
  MechanicDetails _mechanicDetails = MechanicService.demoDetails;
  bool _isMechanicLoading = true;

  @override
  void initState() {
    super.initState();
    _loadMechanicDetails();
  }

  @override
  void dispose() {
    _ttsService.stop();
    super.dispose();
  }

  Future<void> _speakSolution() async {
    final languageProvider = context.read<LanguageProvider>();
    final diagnosisProvider = context.read<DiagnosisProvider>();
    
    if (diagnosisProvider.currentProblem == null) return;

    setState(() {
      _isSpeaking = true;
    });

    final language = languageProvider.currentLanguage;
    final problem = diagnosisProvider.currentProblem!;
    final solutions = diagnosisProvider.currentSolutions;

    String textToSpeak = problem.getTitle(language) + '. ';
    for (var solution in solutions) {
      textToSpeak += solution.getStep(language) + '. ';
    }

    await _ttsService.speak(textToSpeak, language);

    setState(() {
      _isSpeaking = false;
    });
  }

  void _stopSpeaking() {
    _ttsService.stop();
    setState(() {
      _isSpeaking = false;
    });
  }

  Future<void> _loadMechanicDetails() async {
    final details = await _mechanicService.getMechanicDetails();
    if (!mounted) return;
    setState(() {
      _mechanicDetails = details;
      _isMechanicLoading = false;
    });
  }

  List<String> _safetyChecklist(bool isMarathi) {
    if (isMarathi) {
      return [
        'यंत्र लगेच थांबवा आणि इंजिन बंद करा.',
        'ज्वलनशील भाग, धूर किंवा गळतीपासून अंतर ठेवा.',
        'उपकरणावर भार न टाकता सुरक्षित जागेत हलवा.',
      ];
    }
    return [
      'Stop the machine immediately and switch off the engine.',
      'Stay clear of smoke, leaks, and hot or moving parts.',
      'Move to a safe area and avoid loading the equipment.',
    ];
  }

  Future<void> _callMechanic(bool isMarathi) async {
    final cleanPhone = _mechanicDetails.phone.replaceAll(' ', '');
    final dialerUri = Uri(scheme: 'tel', path: cleanPhone);
    if (await canLaunchUrl(dialerUri)) {
      await launchUrl(dialerUri);
      return;
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isMarathi
              ? 'फोन डायलर उघडता आला नाही.'
              : 'Unable to open phone dialer.',
        ),
      ),
    );
  }

  Future<void> _openMechanicEditor(bool isMarathi) async {
    final nameController = TextEditingController(text: _mechanicDetails.name);
    final phoneController = TextEditingController(text: _mechanicDetails.phone);
    final areaController = TextEditingController(text: _mechanicDetails.area);
    String? localError;

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocalState) => AlertDialog(
          title: Text(isMarathi ? 'मेकॅनिक तपशील' : 'Mechanic Details'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: InputDecoration(
                    labelText: isMarathi ? 'नाव' : 'Name',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(
                    labelText: isMarathi ? 'फोन नंबर' : 'Phone Number',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: areaController,
                  decoration: InputDecoration(
                    labelText: isMarathi ? 'भाग / ठिकाण' : 'Area / Location',
                  ),
                ),
                if (localError != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    localError!,
                    style: const TextStyle(color: Colors.red),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(isMarathi ? 'रद्द' : 'Cancel'),
            ),
            FilledButton(
              onPressed: () {
                final phone = phoneController.text.trim();
                if (phone.isEmpty) {
                  setLocalState(() {
                    localError = isMarathi
                        ? 'कृपया फोन नंबर द्या.'
                        : 'Please enter a phone number.';
                  });
                  return;
                }
                Navigator.pop(ctx, true);
              },
              child: Text(isMarathi ? 'सेव्ह' : 'Save'),
            ),
          ],
        ),
      ),
    );

    if (saved != true) return;

    final details = MechanicDetails(
      name: nameController.text.trim(),
      phone: phoneController.text.trim(),
      area: areaController.text.trim(),
    );
    await _mechanicService.saveMechanicDetails(details);
    await _loadMechanicDetails();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isMarathi ? 'मेकॅनिक तपशील सेव्ह झाले.' : 'Mechanic details saved.',
        ),
      ),
    );
  }

  String _buildIssueSummary({
    required bool isMarathi,
    required String title,
    required String severity,
    required List<String> steps,
  }) {
    final stepText = steps.map((s) => '- $s').join('\n');
    if (isMarathi) {
      return 'YantraMitra AI निदान सारांश\n'
          'समस्या: $title\n'
          'गंभीरता: $severity\n\n'
          'सुचवलेले उपाय:\n$stepText';
    }
    return 'YantraMitra AI diagnosis summary\n'
        'Problem: $title\n'
        'Severity: $severity\n\n'
        'Suggested steps:\n$stepText';
  }

  Future<void> _shareIssueSummary({
    required bool isMarathi,
    required String title,
    required String severity,
    required List<String> steps,
  }) async {
    final text = _buildIssueSummary(
      isMarathi: isMarathi,
      title: title,
      severity: severity,
      steps: steps,
    );
    await SharePlus.instance.share(
      ShareParams(
        text: text,
        subject: isMarathi ? 'यंत्र समस्या सारांश' : 'Machinery issue summary',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Consumer<LanguageProvider>(
          builder: (context, languageProvider, child) {
            return Text(
              languageProvider.isMarathi() ? 'उपाय' : 'Solution',
            );
          },
        ),
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
        actions: [
          Consumer<DiagnosisProvider>(
            builder: (context, diagnosisProvider, child) {
              if (diagnosisProvider.currentProblem != null) {
                return IconButton(
                  icon: Icon(_isSpeaking ? Icons.stop : Icons.volume_up),
                  onPressed: _isSpeaking ? _stopSpeaking : _speakSolution,
                  tooltip: _isSpeaking
                      ? 'Stop'
                      : (context.read<LanguageProvider>().isMarathi()
                          ? 'ऐका'
                          : 'Listen'),
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
      body: Consumer2<LanguageProvider, DiagnosisProvider>(
        builder: (context, languageProvider, diagnosisProvider, child) {
          if (diagnosisProvider.currentProblem == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 60,
                    color: Colors.grey.shade400,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    languageProvider.isMarathi()
                        ? 'कोणतीही समस्या सापडली नाही'
                        : 'No problem found',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            );
          }

          final problem = diagnosisProvider.currentProblem!;
          final solutions = diagnosisProvider.currentSolutions;
          final language = languageProvider.currentLanguage;
          final isMarathi = languageProvider.isMarathi();
          if (_lastProblemId != problem.id) {
            _lastProblemId = problem.id;
            _checkedSafetySteps.clear();
          }
          final safetySteps = _safetyChecklist(isMarathi);
          final solutionTexts = solutions
              .map((solution) => solution.getStep(language))
              .toList();
          final materials = problem
              .getRequiredMaterials(language)
              .split('\n')
              .map((s) => s.trim())
              .where((s) => s.isNotEmpty)
              .toList();
          final severityLabel =
              AppColors.getSeverityLabel(problem.severity, language);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Problem Title
                Text(
                  problem.getTitle(language),
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),

                // Severity Badge
                SeverityBadge(
                  severity: problem.severity,
                  language: language,
                ),
                const SizedBox(height: 20),

                // Description
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    problem.getDescription(language),
                    style: const TextStyle(
                      fontSize: 16,
                      height: 1.5,
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Solutions Header
                Row(
                  children: [
                    Container(
                      width: 4,
                      height: 24,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      languageProvider.isMarathi()
                          ? 'उपायाचे चरण'
                          : 'Solution Steps',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Solution Steps
                if (solutions.isEmpty)
                  Center(
                    child: Text(
                      languageProvider.isMarathi()
                          ? 'कोणतेही उपाय उपलब्ध नाहीत'
                          : 'No solutions available',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  )
                else
                  ...List.generate(
                    solutions.length,
                    (index) => SolutionStepCard(
                      solution: solutions[index],
                      stepNumber: index + 1,
                      language: language,
                    ),
                  ),

                const SizedBox(height: 24),

                if (materials.isNotEmpty) ...[
                  Row(
                    children: [
                      Container(
                        width: 4,
                        height: 24,
                        decoration: BoxDecoration(
                          color: Colors.teal.shade700,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        isMarathi ? 'लागणारी सामग्री' : 'Required Materials',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.teal.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.teal.shade100),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: materials
                          .map(
                            (item) => Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('• '),
                                  Expanded(
                                    child: Text(
                                      item,
                                      style: TextStyle(
                                        fontSize: 15,
                                        color: Colors.teal.shade900,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],

                // Severity Warning
                if (problem.severity == 'red')
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.red.shade200),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.warning,
                          color: Colors.red.shade700,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            languageProvider.isMarathi()
                                ? 'ही एक गंभीर समस्या आहे. कृपया त्वरित मिस्त्रीकडे जा.'
                                : 'This is a serious issue. Please visit a mechanic immediately.',
                            style: TextStyle(
                              color: Colors.red.shade700,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                if (problem.severity == 'red') ...[
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.blue.shade100),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isMarathi ? 'सेव्ह केलेला मेकॅनिक' : 'Saved Mechanic',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.blue.shade900,
                          ),
                        ),
                        const SizedBox(height: 6),
                        if (_isMechanicLoading)
                          const LinearProgressIndicator(minHeight: 2)
                        else ...[
                          Text(
                            '${_mechanicDetails.name} • ${_mechanicDetails.phone}',
                            style: const TextStyle(fontSize: 14),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _mechanicDetails.area,
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey.shade700,
                            ),
                          ),
                        ],
                        const SizedBox(height: 8),
                        OutlinedButton.icon(
                          onPressed: () => _openMechanicEditor(isMarathi),
                          icon: const Icon(Icons.edit_outlined),
                          label: Text(
                            isMarathi
                                ? 'माझा मेकॅनिक सेव्ह/बदला'
                                : 'Save / Update My Mechanic',
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.orange.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.orange.shade200),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.shield_outlined, color: Colors.orange.shade800),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                isMarathi ? 'तत्काळ सुरक्षितता तपासणी' : 'Stop Machine Now Checklist',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.orange.shade900,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        ...List.generate(
                          safetySteps.length,
                          (index) => CheckboxListTile(
                            contentPadding: EdgeInsets.zero,
                            dense: true,
                            controlAffinity: ListTileControlAffinity.leading,
                            value: _checkedSafetySteps.contains(index),
                            onChanged: (checked) {
                              setState(() {
                                if (checked == true) {
                                  _checkedSafetySteps.add(index);
                                } else {
                                  _checkedSafetySteps.remove(index);
                                }
                              });
                            },
                            title: Text(
                              safetySteps[index],
                              style: const TextStyle(fontSize: 14),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => _callMechanic(isMarathi),
                          icon: const Icon(Icons.call),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red.shade700,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          label: Text(isMarathi ? 'मेकॅनिकला कॉल' : 'Call Mechanic'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _shareIssueSummary(
                            isMarathi: isMarathi,
                            title: problem.getTitle(language),
                            severity: severityLabel,
                            steps: solutionTexts,
                          ),
                          icon: const Icon(Icons.share_outlined),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          label: Text(isMarathi ? 'सारांश शेअर' : 'Share Summary'),
                        ),
                      ),
                    ],
                  ),
                ],

                const SizedBox(height: 24),

                // Back Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey.shade700,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      languageProvider.isMarathi() ? 'मागे जा' : 'Go Back',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
