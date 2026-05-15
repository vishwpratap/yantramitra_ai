import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../database/expert_suggestions.dart';
import '../database/seasonal_maintenance_data.dart';
import '../providers/language_provider.dart';
import 'diagnosis_screen.dart';
import 'history_screen.dart';
import 'nearby_mechanics_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentTipIndex = 0;
  late final PageController _tipPageController;

  @override
  void initState() {
    super.initState();
    _tipPageController = PageController(viewportFraction: 1);
    _startTipAutoSwap();
  }

  @override
  void dispose() {
    _tipPageController.dispose();
    super.dispose();
  }

  void _startTipAutoSwap() {
    Future<void>.delayed(const Duration(seconds: 7), () {
      if (!mounted) return;
      if (expertSuggestions.isEmpty) return;

      final next = (_currentTipIndex + 1) % expertSuggestions.length;
      setState(() {
        _currentTipIndex = next;
      });
      _tipPageController.animateToPage(
        next,
        duration: const Duration(milliseconds: 700),
        curve: Curves.easeInOut,
      );
      _startTipAutoSwap();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Consumer<LanguageProvider>(
          builder: (context, languageProvider, child) {
            return Text(languageProvider.isMarathi() ? 'यंत्रमित्र AI' : 'YantraMitra AI');
          },
        ),
        actions: [
          Consumer<LanguageProvider>(
            builder: (context, languageProvider, child) {
              return IconButton(
                icon: const Icon(Icons.language),
                tooltip: languageProvider.isMarathi() ? 'भाषा बदला' : 'Change language',
                onPressed: () => _showLanguageDialog(context, languageProvider),
              );
            },
          ),
        ],
      ),
      body: Consumer<LanguageProvider>(
        builder: (context, languageProvider, child) {
          final isMr = languageProvider.isMarathi();
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildHero(isMr),
                const SizedBox(height: 16),
                _buildQuickStats(isMr),
                const SizedBox(height: 16),
                _buildActionGrid(context, isMr),
                const SizedBox(height: 16),
                _buildSeasonalMaintenanceCard(isMr),
                const SizedBox(height: 16),
                _buildExpertSuggestions(isMr),
                const SizedBox(height: 16),
                _buildInfoCard(isMr),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildHero(bool isMr) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          colors: [Color(0xFF1B5E20), Color(0xFF2E7D32), Color(0xFF66BB6A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: Colors.white24,
                child: Icon(Icons.agriculture, color: Colors.white, size: 26),
              ),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'YANTRAMITRA AI',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            isMr
                ? 'शेतातील यंत्र समस्या ओळखा आणि योग्य उपाय मिळवा'
                : 'Diagnose machinery issues and get practical field-ready steps',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 23,
              fontWeight: FontWeight.w700,
              height: 1.25,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            isMr
                ? 'ऑफलाइन निदान • AI फोटो सहाय्य • तातडीचे सुरक्षा मार्गदर्शन'
                : 'Offline diagnosis • AI photo assist • Safety-first guidance',
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickStats(bool isMr) {
    return Row(
      children: [
        Expanded(
          child: _miniStatCard(
            icon: Icons.cloud_off_rounded,
            label: isMr ? 'ऑफलाइन मोड' : 'Offline Mode',
            value: isMr ? 'सक्रिय' : 'Active',
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _miniStatCard(
            icon: Icons.psychology_alt_outlined,
            label: isMr ? 'AI सहाय्य' : 'AI Assist',
            value: isMr ? 'उपलब्ध' : 'Available',
          ),
        ),
      ],
    );
  }

  Widget _miniStatCard({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FCF7),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFD3E5D0)),
      ),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF2E7D32), size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: Color(0xFF52725A),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionGrid(BuildContext context, bool isMr) {
    return Column(
      children: [
        _actionTile(
          context: context,
          icon: Icons.search_rounded,
          title: isMr ? 'समस्या निदान' : 'Diagnose Problem',
          subtitle: isMr
              ? 'ट्रॅक्टर / यंत्राची लक्षणे टाका'
              : 'Describe your tractor or machinery issue',
          buttonLabel: isMr ? 'निदान सुरू करा' : 'Start Diagnosis',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const DiagnosisScreen()),
            );
          },
        ),
        const SizedBox(height: 12),
        _actionTile(
          context: context,
          icon: Icons.location_on_outlined,
          title: isMr ? 'जवळचे मेकॅनिक' : 'Nearby Mechanics',
          subtitle: isMr
              ? 'डेमो संपर्क, पुढे maps integration'
              : 'Demo contacts, ready for map integration next',
          buttonLabel: isMr ? 'पेज उघडा' : 'Open Page',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const NearbyMechanicsScreen()),
            );
          },
        ),
        const SizedBox(height: 12),
        _actionTile(
          context: context,
          icon: Icons.history_rounded,
          title: isMr ? 'शोध इतिहास' : 'Search History',
          subtitle: isMr ? 'मागील निदान पुन्हा पहा' : 'Review and reopen past diagnoses',
          buttonLabel: isMr ? 'इतिहास पहा' : 'View History',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const HistoryScreen()),
            );
          },
        ),
      ],
    );
  }

  Widget _actionTile({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required String buttonLabel,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFFFFFF), Color(0xFFF2F9EF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFD6E8D1)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF2E7D32), Color(0xFF66BB6A)],
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: Colors.white, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF55755D),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: onTap,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2E7D32),
                ),
                child: Text(buttonLabel),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard(bool isMr) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F3E5),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFD3E8CC)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, color: Color(0xFF2E7D32)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              isMr
                  ? 'टीप: फोटो सहाय्यासाठी इंटरनेट आवश्यक असू शकते. इतर निदान ऑफलाइन चालते.'
                  : 'Tip: Internet may be required for photo assist. Core diagnosis works offline.',
              style: const TextStyle(
                fontSize: 13,
                color: Color(0xFF416046),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSeasonalMaintenanceCard(bool isMr) {
    final advisory = getSeasonalAdvisory(DateTime.now());
    final nextSeason = isMr ? advisory.next.seasonMr : advisory.next.seasonEn;
    final currentSeason =
        isMr ? advisory.current.seasonMr : advisory.current.seasonEn;
    final tasks = isMr ? advisory.next.tasksMr : advisory.next.tasksEn;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFE6F4EC), Color(0xFFD0E9DB)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFB8D7C5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.event_note, color: Color(0xFF1B5E20)),
              const SizedBox(width: 10),
              Text(
                isMr
                    ? 'हंगामी मेंटेनन्स सूचना (ऑफलाइन)'
                    : 'Seasonal Maintenance Advisory (Offline)',
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF1B5E20),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            isMr
                ? 'सध्या: $currentSeason  •  पुढील हंगामाआधी: $nextSeason'
                : 'Current: $currentSeason  •  Before next season: $nextSeason',
            style: const TextStyle(
              fontSize: 13,
              color: Color(0xFF2C5A3B),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          ...tasks.map(
            (task) => Padding(
              padding: const EdgeInsets.only(bottom: 7),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '• ',
                    style: TextStyle(
                      color: Color(0xFF2E7D32),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      task,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFF1E3B27),
                        fontWeight: FontWeight.w600,
                        height: 1.35,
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

  Widget _buildExpertSuggestions(bool isMr) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFE9F6EA), Color(0xFFD8EDD9)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFBCD8BE)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.tips_and_updates_outlined, color: Color(0xFF1B5E20)),
              const SizedBox(width: 10),
              Text(
                isMr ? 'तज्ज्ञ सूचना' : 'Expert Suggestions',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF1B5E20),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 90,
            child: PageView.builder(
              controller: _tipPageController,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: expertSuggestions.length,
              onPageChanged: (index) {
                if (!mounted) return;
                setState(() {
                  _currentTipIndex = index;
                });
              },
              itemBuilder: (context, index) {
                final tip = expertSuggestions[index].forLanguage(isMr ? 'mr' : 'en');
                return AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: Container(
                    key: ValueKey(index),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          '• ',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF2E7D32),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            tip,
                            style: const TextStyle(
                              fontSize: 14,
                              color: Color(0xFF1F3A24),
                              fontWeight: FontWeight.w600,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 10),
          Text(
            '${_currentTipIndex + 1} / ${expertSuggestions.length}',
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF456A4B),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  void _showLanguageDialog(
    BuildContext context,
    LanguageProvider languageProvider,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(languageProvider.isMarathi() ? 'भाषा निवडा' : 'Select Language'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('English'),
              trailing: languageProvider.currentLanguage == 'en'
                  ? const Icon(Icons.check, color: Colors.green)
                  : null,
              onTap: () {
                languageProvider.setLanguage('en');
                Navigator.pop(context);
              },
            ),
            ListTile(
              title: const Text('मराठी (Marathi)'),
              trailing: languageProvider.currentLanguage == 'mr'
                  ? const Icon(Icons.check, color: Colors.green)
                  : null,
              onTap: () {
                languageProvider.setLanguage('mr');
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }
}
