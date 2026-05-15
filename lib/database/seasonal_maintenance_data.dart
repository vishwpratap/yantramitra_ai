class SeasonalMaintenancePlan {
  final String seasonKey;
  final String seasonEn;
  final String seasonMr;
  final List<String> tasksEn;
  final List<String> tasksMr;

  const SeasonalMaintenancePlan({
    required this.seasonKey,
    required this.seasonEn,
    required this.seasonMr,
    required this.tasksEn,
    required this.tasksMr,
  });
}

class SeasonalMaintenanceAdvisory {
  final SeasonalMaintenancePlan current;
  final SeasonalMaintenancePlan next;

  const SeasonalMaintenanceAdvisory({
    required this.current,
    required this.next,
  });
}

const List<SeasonalMaintenancePlan> seasonalMaintenancePlans = [
  SeasonalMaintenancePlan(
    seasonKey: 'summer',
    seasonEn: 'Summer',
    seasonMr: 'उन्हाळा',
    tasksEn: [
      'Check coolant level and radiator cap seal.',
      'Blow radiator fins clean every 2-3 days.',
      'Inspect fan belt tension and cracks.',
      'Monitor engine oil viscosity for high heat use.',
      'Keep battery water level and terminals clean.',
      'Avoid long idling during peak afternoon heat.',
    ],
    tasksMr: [
      'कूलंट पातळी आणि रेडिएटर कॅप सील तपासा.',
      'दर २-३ दिवसांनी रेडिएटर फिन्स स्वच्छ फुंका.',
      'फॅन बेल्टचा ताण आणि क्रॅक तपासा.',
      'उष्णतेनुसार इंजिन ऑइल ग्रेड योग्य आहे का तपासा.',
      'बॅटरी वॉटर लेव्हल आणि टर्मिनल स्वच्छ ठेवा.',
      'तीव्र दुपारी इंजिन जास्त वेळ आयडल ठेवू नका.',
    ],
  ),
  SeasonalMaintenancePlan(
    seasonKey: 'monsoon',
    seasonEn: 'Monsoon',
    seasonMr: 'पावसाळा',
    tasksEn: [
      'Check fuel filter and drain water from sediment bowl.',
      'Inspect brake response and pedal free-play.',
      'Grease all joints to prevent rust and moisture damage.',
      'Check tire tread depth for muddy traction.',
      'Inspect electrical connectors and lights for water ingress.',
      'Keep air filter dry and replace if damp or clogged.',
    ],
    tasksMr: [
      'फ्युएल फिल्टर तपासा आणि सेडिमेंट बाउलमधील पाणी काढा.',
      'ब्रेक प्रतिसाद आणि पेडल फ्री-प्ले तपासा.',
      'गंज टाळण्यासाठी सर्व जॉइंट्सना ग्रीस करा.',
      'चिखलासाठी टायर ट्रेड डेप्थ तपासा.',
      'इलेक्ट्रिकल कनेक्टर्स व लाईटमध्ये पाणी शिरत नाही ना तपासा.',
      'एअर फिल्टर कोरडा ठेवा; ओला/अडलेला असेल तर बदला.',
    ],
  ),
  SeasonalMaintenancePlan(
    seasonKey: 'post_monsoon',
    seasonEn: 'Post-Monsoon',
    seasonMr: 'पावसानंतर',
    tasksEn: [
      'Wash underside to remove mud deposits from chassis.',
      'Inspect hydraulic hoses and seals for moisture cracks.',
      'Check wheel bearings and re-grease if needed.',
      'Tighten drawbar, hitch, and PTO guard fasteners.',
      'Check clutch linkage for sticky movement.',
      'Replace any water-contaminated lubricants.',
    ],
    tasksMr: [
      'चॅसिसखालील चिखल पूर्ण धुवून काढा.',
      'हायड्रॉलिक होज आणि सीलमध्ये ओलाव्यामुळे क्रॅक तपासा.',
      'व्हील बेअरिंग तपासा व गरजेनुसार पुन्हा ग्रीस करा.',
      'ड्रॉबार, हिच आणि PTO गार्डचे फास्टनर्स घट्ट करा.',
      'क्लच लिंकज चिकट होत नाही ना तपासा.',
      'पाण्याने खराब झालेले ल्युब्रिकंट्स बदला.',
    ],
  ),
  SeasonalMaintenancePlan(
    seasonKey: 'winter',
    seasonEn: 'Winter',
    seasonMr: 'हिवाळा',
    tasksEn: [
      'Test battery health and cold-start performance.',
      'Check glow plugs/heater aid operation if available.',
      'Use season-appropriate diesel and anti-gel practice.',
      'Warm engine briefly before heavy load.',
      'Inspect tire pressure; cold weather can reduce PSI.',
      'Keep starter relay and terminals dry and tight.',
    ],
    tasksMr: [
      'बॅटरी हेल्थ आणि कोल्ड-स्टार्ट क्षमता तपासा.',
      'ग्लो प्लग/हीटर एड असल्यास ते नीट काम करते का पहा.',
      'हंगामानुसार योग्य डिझेल वापरा.',
      'जड भाराआधी इंजिन थोडे गरम होऊ द्या.',
      'थंडीत PSI कमी होतो, म्हणून टायर प्रेशर तपासा.',
      'स्टार्टर रिले आणि टर्मिनल कोरडे व घट्ट ठेवा.',
    ],
  ),
];

SeasonalMaintenanceAdvisory getSeasonalAdvisory(DateTime now) {
  final month = now.month;
  final current = _seasonForMonth(month);
  final next = _seasonForMonth((month % 12) + 1);
  return SeasonalMaintenanceAdvisory(current: current, next: next);
}

SeasonalMaintenancePlan _seasonForMonth(int month) {
  if (month >= 3 && month <= 5) {
    return seasonalMaintenancePlans.firstWhere((s) => s.seasonKey == 'summer');
  }
  if (month >= 6 && month <= 9) {
    return seasonalMaintenancePlans.firstWhere((s) => s.seasonKey == 'monsoon');
  }
  if (month >= 10 && month <= 11) {
    return seasonalMaintenancePlans.firstWhere(
      (s) => s.seasonKey == 'post_monsoon',
    );
  }
  return seasonalMaintenancePlans.firstWhere((s) => s.seasonKey == 'winter');
}
