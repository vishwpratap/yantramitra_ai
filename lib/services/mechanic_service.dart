import 'package:shared_preferences/shared_preferences.dart';

class MechanicDetails {
  final String name;
  final String phone;
  final String area;

  const MechanicDetails({
    required this.name,
    required this.phone,
    required this.area,
  });
}

class MechanicService {
  static const String _nameKey = 'mechanic_name';
  static const String _phoneKey = 'mechanic_phone';
  static const String _areaKey = 'mechanic_area';

  static const MechanicDetails demoDetails = MechanicDetails(
    name: 'Demo Mechanic',
    phone: '+91 9022270070',
    area: 'Village Service Center',
  );

  Future<MechanicDetails> getMechanicDetails() async {
    final prefs = await SharedPreferences.getInstance();
    final name = (prefs.getString(_nameKey) ?? '').trim();
    final phone = (prefs.getString(_phoneKey) ?? '').trim();
    final area = (prefs.getString(_areaKey) ?? '').trim();

    if (name.isEmpty && phone.isEmpty && area.isEmpty) {
      return demoDetails;
    }

    return MechanicDetails(
      name: name.isEmpty ? demoDetails.name : name,
      phone: phone.isEmpty ? demoDetails.phone : phone,
      area: area.isEmpty ? demoDetails.area : area,
    );
  }

  Future<void> saveMechanicDetails(MechanicDetails details) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_nameKey, details.name.trim());
    await prefs.setString(_phoneKey, details.phone.trim());
    await prefs.setString(_areaKey, details.area.trim());
  }
}
