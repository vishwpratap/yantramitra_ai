import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../providers/language_provider.dart';
import '../services/mechanic_service.dart';

class NearbyMechanicsScreen extends StatefulWidget {
  const NearbyMechanicsScreen({super.key});

  @override
  State<NearbyMechanicsScreen> createState() => _NearbyMechanicsScreenState();
}

class _NearbyMechanicsScreenState extends State<NearbyMechanicsScreen> {
  final MechanicService _mechanicService = MechanicService();
  MechanicDetails _savedMechanic = MechanicService.demoDetails;
  bool _loading = true;

  static const List<Map<String, String>> _demoMechanics = [
    {
      'name': 'Demo Mechanic - Main Center',
      'phone': '+91 9022270070',
      'area': 'Village Service Center',
    },
    {
      'name': 'Demo Mechanic - Highway Point',
      'phone': '+91 9022270070',
      'area': 'Highway Junction',
    },
    {
      'name': 'Demo Mechanic - Market Yard',
      'phone': '+91 9022270070',
      'area': 'Local Market Area',
    },
  ];

  @override
  void initState() {
    super.initState();
    _loadSavedMechanic();
  }

  Future<void> _loadSavedMechanic() async {
    final details = await _mechanicService.getMechanicDetails();
    if (!mounted) return;
    setState(() {
      _savedMechanic = details;
      _loading = false;
    });
  }

  Future<void> _callNumber(String phone, bool isMarathi) async {
    final uri = Uri(scheme: 'tel', path: phone.replaceAll(' ', ''));
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
      return;
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isMarathi ? 'फोन डायलर उघडता आला नाही.' : 'Unable to open phone dialer.',
        ),
      ),
    );
  }

  Future<void> _openMechanicEditor(bool isMarathi) async {
    final nameController = TextEditingController(text: _savedMechanic.name);
    final phoneController = TextEditingController(text: _savedMechanic.phone);
    final areaController = TextEditingController(text: _savedMechanic.area);
    String? localError;

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocalState) => AlertDialog(
          title: Text(isMarathi ? 'माझा मेकॅनिक' : 'My Mechanic'),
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
                if (phoneController.text.trim().isEmpty) {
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
    await _loadSavedMechanic();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isMarathi ? 'तपशील सेव्ह झाले.' : 'Details saved.',
        ),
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
              languageProvider.isMarathi()
                  ? 'जवळचे मेकॅनिक्स'
                  : 'Nearby Mechanics',
            );
          },
        ),
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
      ),
      body: Consumer<LanguageProvider>(
        builder: (context, languageProvider, child) {
          final isMarathi = languageProvider.isMarathi();
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  gradient: const LinearGradient(
                    colors: [Color(0xFF1B5E20), Color(0xFF2E7D32), Color(0xFF66BB6A)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Row(
                  children: [
                    const CircleAvatar(
                      radius: 24,
                      backgroundColor: Colors.white24,
                      child: Icon(Icons.place, color: Colors.white),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        isMarathi
                            ? 'डेमो जवळचे मेकॅनिक संपर्क'
                            : 'Demo Nearby Mechanic Contacts',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.amber.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.amber.shade200),
                ),
                child: Text(
                  isMarathi
                      ? 'ही डेमो यादी आहे. पुढे येथे Google Maps + nearby mechanics integration जोडू.'
                      : 'This is a demo list. Google Maps + nearby mechanics integration will be added here later.',
                  style: TextStyle(color: Colors.amber.shade900),
                ),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF5E7),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFCFE2CA)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isMarathi ? 'माझा सेव्ह मेकॅनिक' : 'My Saved Mechanic',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF1B5E20),
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (_loading)
                      const LinearProgressIndicator(minHeight: 2)
                    else ...[
                      Text(
                        '${_savedMechanic.name} • ${_savedMechanic.phone}',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 4),
                      Text(_savedMechanic.area),
                    ],
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: _loading
                                ? null
                                : () => _callNumber(_savedMechanic.phone, isMarathi),
                            icon: const Icon(Icons.call),
                            label: Text(isMarathi ? 'कॉल' : 'Call'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _openMechanicEditor(isMarathi),
                            icon: const Icon(Icons.edit_outlined),
                            label: Text(isMarathi ? 'बदला' : 'Update'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              ..._demoMechanics.map((m) {
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    leading: const CircleAvatar(
                      child: Icon(Icons.build_circle_outlined),
                    ),
                    title: Text(m['name'] ?? ''),
                    subtitle: Text('${m['area']}\n${m['phone']}'),
                    isThreeLine: true,
                    trailing: IconButton(
                      icon: const Icon(Icons.call),
                      onPressed: () => _callNumber(m['phone'] ?? '', isMarathi),
                    ),
                  ),
                );
              }),
            ],
          );
        },
      ),
    );
  }
}
