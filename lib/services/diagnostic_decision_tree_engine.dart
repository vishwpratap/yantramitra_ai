import '../models/problem.dart';
import 'diagnosis_service.dart';

enum DecisionAnswer { yes, no, notSure }

class DecisionQuestion {
  final String signal;
  final String textEn;
  final String textMr;

  const DecisionQuestion({
    required this.signal,
    required this.textEn,
    required this.textMr,
  });

  String text(String language) => language == 'mr' ? textMr : textEn;
}

class DecisionTreePlan {
  final String titleEn;
  final String titleMr;
  final List<DecisionQuestion> questions;

  const DecisionTreePlan({
    required this.titleEn,
    required this.titleMr,
    required this.questions,
  });

  String title(String language) => language == 'mr' ? titleMr : titleEn;
}

class DiagnosticDecisionTreeEngine {
  const DiagnosticDecisionTreeEngine();

  DecisionTreePlan? buildPlan({
    required String query,
    required List<DiagnosisCandidate> candidates,
  }) {
    if (candidates.length < 2) return null;

    final q = query.toLowerCase();
    final topText = candidates
        .take(3)
        .map((c) => '${c.problem.titleEn} ${c.problem.keywordsEn}'.toLowerCase())
        .join(' ');

    final engineStartIntent = q.contains('start') ||
        q.contains('starter') ||
        q.contains('crank') ||
        q.contains('engine not') ||
        q.contains('सुरू') ||
        topText.contains('starter') ||
        topText.contains('crank');

    if (engineStartIntent) {
      return const DecisionTreePlan(
        titleEn: 'Engine Not Starting Decision Tree',
        titleMr: 'इंजिन सुरू होत नाही निर्णय वृक्ष',
        questions: [
          DecisionQuestion(
            signal: 'battery_ok',
            textEn: 'Are headlights and horn strong (battery seems healthy)?',
            textMr: 'हेडलाइट आणि हॉर्न ठीक आहेत का (बॅटरी ठीक वाटते का)?',
          ),
          DecisionQuestion(
            signal: 'fuel_available',
            textEn: 'Is clean diesel available and fuel tap/line open?',
            textMr: 'स्वच्छ डिझेल आहे का आणि फ्युएल टॅप/लाइन उघडी आहे का?',
          ),
          DecisionQuestion(
            signal: 'starter_click',
            textEn: 'Do you hear starter click sound when turning key?',
            textMr: 'की फिरवल्यावर स्टार्टरचा क्लिक आवाज येतो का?',
          ),
        ],
      );
    }

    final overheatingIntent = q.contains('overheat') ||
        q.contains('hot') ||
        q.contains('temperature') ||
        q.contains('steam') ||
        q.contains('गरम') ||
        q.contains('तापमान') ||
        topText.contains('overheat') ||
        topText.contains('radiator');
    if (overheatingIntent) {
      return const DecisionTreePlan(
        titleEn: 'Overheating Decision Tree',
        titleMr: 'ओव्हरहिट निर्णय वृक्ष',
        questions: [
          DecisionQuestion(
            signal: 'coolant_low',
            textEn: 'Is coolant level low in radiator/expansion tank?',
            textMr: 'रेडिएटर/टाकीमध्ये कूलंट कमी आहे का?',
          ),
          DecisionQuestion(
            signal: 'radiator_blocked',
            textEn: 'Are radiator fins/grill blocked by dust, chaff, or mud?',
            textMr: 'रेडिएटर फिन/ग्रिल धूळ, भुसा किंवा चिखलाने अडली आहे का?',
          ),
          DecisionQuestion(
            signal: 'fan_belt_slip',
            textEn: 'Is fan belt loose/slipping or fan not spinning properly?',
            textMr: 'फॅन बेल्ट सैल/स्लिप होत आहे का किंवा फॅन नीट फिरत नाही का?',
          ),
        ],
      );
    }

    final brakeIntent = q.contains('brake') ||
        q.contains('not stopping') ||
        q.contains('pedal') ||
        q.contains('स्पॉन्जी') ||
        q.contains('ब्रेक') ||
        topText.contains('brake');
    if (brakeIntent) {
      return const DecisionTreePlan(
        titleEn: 'Brake Issue Decision Tree',
        titleMr: 'ब्रेक समस्या निर्णय वृक्ष',
        questions: [
          DecisionQuestion(
            signal: 'brake_fluid_low',
            textEn: 'Is brake fluid level low?',
            textMr: 'ब्रेक फ्लुइड पातळी कमी आहे का?',
          ),
          DecisionQuestion(
            signal: 'pedal_spongy',
            textEn: 'Does pedal feel spongy or sink gradually?',
            textMr: 'पेडल स्पॉन्जी वाटते का किंवा हळूहळू खाली जाते का?',
          ),
          DecisionQuestion(
            signal: 'pull_one_side',
            textEn: 'Does tractor pull to one side while braking?',
            textMr: 'ब्रेक मारताना ट्रॅक्टर एका बाजूला ओढतो का?',
          ),
        ],
      );
    }

    final hydraulicIntent = q.contains('hydraulic') ||
        q.contains('lift') ||
        q.contains('hitch') ||
        q.contains('creep') ||
        q.contains('हायड्रॉलिक') ||
        q.contains('लिफ्ट') ||
        q.contains('हिच') ||
        topText.contains('hydraulic') ||
        topText.contains('hitch');
    if (hydraulicIntent) {
      return const DecisionTreePlan(
        titleEn: 'Hydraulic Lift Decision Tree',
        titleMr: 'हायड्रॉलिक लिफ्ट निर्णय वृक्ष',
        questions: [
          DecisionQuestion(
            signal: 'lift_slow',
            textEn: 'Is lift slow even at normal RPM?',
            textMr: 'सामान्य RPM वरही लिफ्ट हळू आहे का?',
          ),
          DecisionQuestion(
            signal: 'hitch_creeps_down',
            textEn: 'Does hitch creep down after raising?',
            textMr: 'लिफ्ट वर घेतल्यानंतर हिच हळूहळू खाली येते का?',
          ),
          DecisionQuestion(
            signal: 'hydraulic_oil_low',
            textEn: 'Is hydraulic oil level low or oil dirty?',
            textMr: 'हायड्रॉलिक ऑइल कमी आहे का किंवा ऑइल घाण आहे का?',
          ),
        ],
      );
    }

    return null;
  }

  int scoreDelta({
    required Problem problem,
    required String signal,
    required DecisionAnswer answer,
  }) {
    if (answer == DecisionAnswer.notSure) return 0;
    final text =
        '${problem.titleEn} ${problem.keywordsEn} ${problem.descriptionEn}'
            .toLowerCase();
    final yes = answer == DecisionAnswer.yes;

    switch (signal) {
      case 'battery_ok':
        final isBattery =
            text.contains('battery') || text.contains('starter click');
        if (yes) return isBattery ? -8 : 3;
        return isBattery ? 9 : -2;
      case 'fuel_available':
        final isFuel = text.contains('fuel') || text.contains('diesel');
        if (yes) return isFuel ? -7 : 3;
        return isFuel ? 9 : -2;
      case 'starter_click':
        final isStarter =
            text.contains('starter') || text.contains('solenoid') || text.contains('crank');
        if (yes) return isStarter ? 8 : -2;
        return isStarter ? -6 : 3;
      case 'coolant_low':
        final isCoolantIssue =
            text.contains('coolant') || text.contains('leak') || text.contains('overheat');
        if (yes) return isCoolantIssue ? 9 : -2;
        return isCoolantIssue ? -6 : 3;
      case 'radiator_blocked':
        final isRadiatorBlock =
            text.contains('radiator') || text.contains('chaff') || text.contains('fins');
        if (yes) return isRadiatorBlock ? 10 : -2;
        return isRadiatorBlock ? -7 : 3;
      case 'fan_belt_slip':
        final isFanBelt =
            text.contains('fan') || text.contains('belt') || text.contains('water pump');
        if (yes) return isFanBelt ? 9 : -2;
        return isFanBelt ? -6 : 3;
      case 'brake_fluid_low':
        final isFluid =
            text.contains('brake fluid') || text.contains('leak') || text.contains('master');
        if (yes) return isFluid ? 10 : -2;
        return isFluid ? -7 : 3;
      case 'pedal_spongy':
        final isAirInBrake =
            text.contains('spongy') || text.contains('air') || text.contains('bleed');
        if (yes) return isAirInBrake ? 10 : -2;
        return isAirInBrake ? -6 : 3;
      case 'pull_one_side':
        final isPadShoeIssue =
            text.contains('one side') || text.contains('shoe') || text.contains('lining');
        if (yes) return isPadShoeIssue ? 8 : -2;
        return isPadShoeIssue ? -5 : 3;
      case 'lift_slow':
        final isLiftWeak =
            text.contains('lift weak') || text.contains('slow') || text.contains('pump');
        if (yes) return isLiftWeak ? 9 : -2;
        return isLiftWeak ? -6 : 3;
      case 'hitch_creeps_down':
        final isCreepDown =
            text.contains('creep') || text.contains('down') || text.contains('cylinder');
        if (yes) return isCreepDown ? 10 : -2;
        return isCreepDown ? -7 : 3;
      case 'hydraulic_oil_low':
        final isOilRelated =
            text.contains('hydraulic oil') || text.contains('oil') || text.contains('filter');
        if (yes) return isOilRelated ? 8 : -2;
        return isOilRelated ? -5 : 3;
      default:
        return 0;
    }
  }
}
