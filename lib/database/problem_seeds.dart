import 'search_corpus.dart';

/// One tractor / farm machinery issue with bilingual fields and ordered steps.
typedef ProblemSeed = Map<String, dynamic>;

List<ProblemSeed> allProblemSeeds() => _seeds;

/// Row for [problems] insert (includes [searchCorpus]); excludes steps.
Map<String, dynamic> problemRowForInsert(ProblemSeed seed) {
  final row = Map<String, dynamic>.from(seed)..remove('steps');
  row['requiredMaterialsEn'] = (row['requiredMaterialsEn'] as String?) ??
      _materialsByCategoryEn[row['category']] ??
      _defaultMaterialsEn;
  row['requiredMaterialsMr'] = (row['requiredMaterialsMr'] as String?) ??
      _materialsByCategoryMr[row['category']] ??
      _defaultMaterialsMr;
  row['searchCorpus'] = buildSearchCorpus(
    titleEn: row['titleEn'] as String,
    titleMr: row['titleMr'] as String,
    descriptionEn: row['descriptionEn'] as String,
    descriptionMr: row['descriptionMr'] as String,
    keywordsEn: row['keywordsEn'] as String,
    keywordsMr: row['keywordsMr'] as String,
  );
  return row;
}

const String _defaultMaterialsEn =
    'Basic spanner set\nScrewdriver set\nPliers\nClean cloth\nFlashlight\nGloves';
const String _defaultMaterialsMr =
    'बेसिक पाना सेट\nस्क्रूड्रायव्हर सेट\nप्लायर\nस्वच्छ कापड\nटॉर्च\nहातमोजे';

const Map<String, String> _materialsByCategoryEn = {
  'engine':
      'Spanner set\nScrewdriver set\nEngine oil (recommended grade)\nDiesel-safe cleaning cloth\nFlashlight\nGloves',
  'fuel':
      'Spanner set\nFuel filter\nClean diesel\nSmall container\nFunnel\nGloves',
  'cooling':
      'Coolant / distilled water\nSpanner set\nSoft brush\nClean water for radiator fins\nFlashlight\nGloves',
  'electrical':
      'Multimeter\nInsulation tape\nBattery terminal cleaner\nSpanner set\nJumper cable\nGloves',
  'brakes':
      'Brake fluid\nSpanner set\nBleed hose\nClean container\nShop towel\nGloves',
  'hydraulic':
      'Hydraulic oil\nSpanner set\nSeal kit (if needed)\nClean funnel\nDrain pan\nGloves',
  'wheels':
      'Jack\nWheel spanner\nPuncture kit / tube\nAir pump\nTire pressure gauge\nGloves',
  'hitch':
      'Spanner set\nTorque wrench\nGrease\nReplacement pin/clip\nCleaning cloth\nGloves',
  'pto':
      'Spanner set\nGrease gun\nReplacement shear bolt\nPTO guard fasteners\nGloves\nSafety goggles',
  'transmission':
      'Transmission oil\nSpanner set\nDrain pan\nFunnel\nCleaning cloth\nGloves',
};

const Map<String, String> _materialsByCategoryMr = {
  'engine':
      'पाना सेट\nस्क्रूड्रायव्हर सेट\nइंजिन ऑइल (शिफारस ग्रेड)\nडिझेल-सेफ स्वच्छ कापड\nटॉर्च\nहातमोजे',
  'fuel':
      'पाना सेट\nफ्युएल फिल्टर\nस्वच्छ डिझेल\nलहान कंटेनर\nफनेल\nहातमोजे',
  'cooling':
      'कूलंट / डिस्टिल्ड पाणी\nपाना सेट\nमऊ ब्रश\nरेडिएटर फिन स्वच्छ करण्यासाठी पाणी\nटॉर्च\nहातमोजे',
  'electrical':
      'मल्टीमीटर\nइन्सुलेशन टेप\nबॅटरी टर्मिनल क्लिनर\nपाना सेट\nजंपर केबल\nहातमोजे',
  'brakes':
      'ब्रेक फ्लुइड\nपाना सेट\nब्लीड होज\nस्वच्छ कंटेनर\nवर्कशॉप टॉवेल\nहातमोजे',
  'hydraulic':
      'हायड्रॉलिक ऑइल\nपाना सेट\nसील किट (गरजेनुसार)\nस्वच्छ फनेल\nड्रेन पॅन\nहातमोजे',
  'wheels':
      'जॅक\nव्हील पाना\nपंक्चर किट / ट्यूब\nएअर पंप\nटायर प्रेशर गेज\nहातमोजे',
  'hitch':
      'पाना सेट\nटॉर्क रेंच\nग्रीस\nरिप्लेसमेंट पिन/क्लिप\nस्वच्छ कापड\nहातमोजे',
  'pto':
      'पाना सेट\nग्रीस गन\nरिप्लेसमेंट शिअर बोल्ट\nPTO गार्ड फास्टनर्स\nहातमोजे\nसेफ्टी गॉगल्स',
  'transmission':
      'ट्रान्समिशन ऑइल\nपाना सेट\nड्रेन पॅन\nफनेल\nस्वच्छ कापड\nहातमोजे',
};

List<Map<String, dynamic>> solutionRowsForSeed(
  ProblemSeed seed,
  int problemId,
) {
  final steps = seed['steps'] as List<dynamic>;
  return steps.map<Map<String, dynamic>>((s) {
    final m = s as Map<String, dynamic>;
    return {
      'problemId': problemId,
      'stepEn': m['stepEn'] as String,
      'stepMr': m['stepMr'] as String,
      'stepOrder': m['stepOrder'] as int,
    };
  }).toList();
}

final List<ProblemSeed> _seeds = [
  {
    'titleEn': 'Engine Will Not Start',
    'titleMr': 'इंजिन सुरू होत नाही',
    'descriptionEn':
        'The engine does not fire when you turn the key or press the starter: no cranking, weak cranking, or cranks but will not run.',
    'descriptionMr':
        'की फिरवली किंवा स्टार्टर दाबला तरी इंजिन सुरू होत नाही — क्रॅंक होत नाही, कमकुवत क्रॅंक, किंवा क्रॅंक होऊनही चालत नाही.',
    'keywordsEn':
        'engine start starting battery starter solenoid ignition fuel diesel air filter glow plug tractor cranking key',
    'keywordsMr':
        'इंजिन सुरू स्टार्ट बॅटरी स्टार्टर सोलेनॉइड इग्निशन इंधन डीझेल वायु फिल्टर ग्लो प्लग ट्रॅक्टर क्रॅंक की',
    'severity': 'orange',
    'category': 'engine',
    'steps': [
      {
        'stepEn':
            'Check battery terminals: tight, clean, no green corrosion. Try headlights—if dim, charge or replace battery.',
        'stepMr':
            'बॅटरी टर्मिनल तपासा: घट्ट, स्वच्छ, हिरवा करोशन नाही. हेडलाइट — कमकुवत असल्यास बॅटरी चार्ज किंवा बदला.',
        'stepOrder': 1,
      },
      {
        'stepEn':
            'Verify diesel in tank and fuel tap/glass bowl valve is ON. Check for water or dirt in filter bowl.',
        'stepMr':
            'टाकीत डीझेल आणि इंधन टॅप/ग्लास बाउल व्हॉल्व ON आहे का तपासा. फिल्टर बाउलमध्ये पाणी/कचरा आहे का पहा.',
        'stepOrder': 2,
      },
      {
        'stepEn':
            'Inspect air filter and intake: replace or clean if choked. Check engine stop cable/lever is released.',
        'stepMr':
            'वायु फिल्टर आणि इनटेक तपासा; अडकले असल्यास साफ/बदला. इंजिन स्टॉप केबल/लीव्हर सोडले आहे का पहा.',
        'stepOrder': 3,
      },
      {
        'stepEn':
            'Listen for starter click with no spin—tap starter gently or check relay/fuses. If still dead, call a mechanic.',
        'stepMr':
            'क्लिक आवाज पण फिरत नाही — स्टार्टर हलके टॅप करा किंवा रिले/फ्यूज तपासा. नाही तर मिस्त्रीला बोलवा.',
        'stepOrder': 4,
      },
    ],
  },
  {
    'titleEn': 'Engine Overheating',
    'titleMr': 'इंजिन अतिताप (ओव्हरहीट)',
    'descriptionEn':
        'Temperature gauge or warning lamp shows hot; steam, boiling coolant, or loss of power under load.',
    'descriptionMr':
        'तापमान गेज किंवा चेतावणी दिवा उच्च दाखवतो; वाफ, उकळते कूलंट किंवा भाराखाली शक्ती कमी.',
    'keywordsEn':
        'overheat overheating temperature radiator coolant thermostat fan belt water pump steam tractor gauge',
    'keywordsMr':
        'अतिताप तापमान रेडिएटर कूलंट थर्मोसॅट फॅन बेल्ट वॉटर पंप वाफ ट्रॅक्टर गेज',
    'severity': 'red',
    'category': 'cooling',
    'steps': [
      {
        'stepEn':
            'Stop work, idle down, then shut off. Do not open radiator cap while hot—wait until cool.',
        'stepMr':
            'काम थांबवा, आयडल करून इंजिन बंद करा. गरम असताना रेडिएटर कॅप उगडू नका — थंड होईपर्यंत थांबा.',
        'stepOrder': 1,
      },
      {
        'stepEn':
            'Check coolant level in radiator/expansion tank when safe. Top up with correct coolant/water mix.',
        'stepMr':
            'सुरक्षित झाल्यावर रेडिएटर/टँकमध्ये कूलंट पातळी तपासा. योग्य मिश्रणाने भरा.',
        'stepOrder': 2,
      },
      {
        'stepEn':
            'Clean radiator fins and front grill of chaff and mud. Verify fan spins and belt is tight, not glazed.',
        'stepMr':
            'रेडिएटर फिन आणि ग्रिलवरील कचरा/चिखल साफ करा. फॅन फिरतो का आणि बेल्ट घट्ट, घसरलेली नाही तपासा.',
        'stepOrder': 3,
      },
      {
        'stepEn':
            'If coolant drops often or overheats quickly, check for leaks and thermostat—visit mechanic.',
        'stepMr':
            'कूलंट वारंवार कमी किंवा लगेच गरम — लीक आणि थर्मोसॅट तपासा; गरज असल्यास मिस्त्रीकडे जा.',
        'stepOrder': 4,
      },
    ],
  },
  {
    'titleEn': 'Low or No Oil Pressure Warning',
    'titleMr': 'कमी / नाही तेल दाब (चेतावणी)',
    'descriptionEn':
        'Oil pressure lamp stays on at idle or under load; buzzer or gauge reads low even with enough oil.',
    'descriptionMr':
        'आयडल किंवा भारावर तेल दाब दिवा सतत चालू; बझर किंवा गेज कमी दाखवतो तरी तेल पुरेसे असते.',
    'keywordsEn':
        'oil pressure warning light dipstick leak sump pump sensor gauge tractor engine lubrication',
    'keywordsMr':
        'तेल दाब चेतावणी दिवा डिपस्टिक लीक संप पंप सेन्सर गेज ट्रॅक्टर इंजिन लुब्रिकेशन',
    'severity': 'red',
    'category': 'engine',
    'steps': [
      {
        'stepEn': 'Stop engine immediately—running dry destroys bearings and crankshaft.',
        'stepMr':
            'त्वरित इंजिन बंद करा — तेलाशिवाय चालवल्यास बेअरिंग आणि क्रॅंक नष्ट होतात.',
        'stepOrder': 1,
      },
      {
        'stepEn':
            'On level ground, check oil on dipstick after 2 minutes off. Add correct grade if low; look for leaks.',
        'stepMr':
            'समतल जमिनीवर २ मिनिटे बंद ठेवून डिपस्टिकने तेल तपासा. कमी असल्यास योग्य ग्रेड भरा; लीक पहा.',
        'stepOrder': 2,
      },
      {
        'stepEn':
            'Inspect oil filter for crush/double-gasket mistakes after last service. Tighten drain plug if seeping.',
        'stepMr':
            'शेवटच्या सर्विसनंतर तेल फिल्टर चुकीने दाबला किंवा दोन गॅस्केट तपासा. ड्रेन प्लग सळसळत असल्यास घट्ट करा.',
        'stepOrder': 3,
      },
      {
        'stepEn':
            'If oil is full but lamp stays on, sensor or pump may be faulty—do not run long; get mechanic help.',
        'stepMr':
            'तेल भरले तरी दिवा चालू — सेन्सर किंवा पंप खराब; जास्त चालवू नका; मिस्त्रीकडे जा.',
        'stepOrder': 4,
      },
    ],
  },
  {
    'titleEn': 'Flat or Leaking Tire',
    'titleMr': 'पंचर किंवा टायरातून हवा सुटणे',
    'descriptionEn':
        'Tire loses pressure quickly, visible puncture, valve leak, or rim damage; tractor sits low on one corner.',
    'descriptionMr':
        'टायरातून दाब लवकर कमी, पंचर दिसतो, व्हॉल्व्ह लीक किंवा रिम नुकसान; एका कोपऱ्यावर ट्रॅक्टर खाली बसतो.',
    'keywordsEn':
        'tire tyre flat puncture valve tube rim air pressure wheel lug nut spare jack tractor',
    'keywordsMr':
        'टायर पंचर व्हॉल्व्ह ट्यूब रिम हवा दाब चाक नट स्पेअर जॅक ट्रॅक्टर',
    'severity': 'green',
    'category': 'wheels',
    'steps': [
      {
        'stepEn':
            'Park on firm level ground, engage parking brake, chock opposite wheels. Loosen lug nuts slightly before jacking.',
        'stepMr':
            'घट्ट जमिनीवर उभे करा, पार्किंग ब्रेक लावा, विरुद्ध चाकांना खोडा लावा. जॅक आधी नट्स थोडे सैल करा.',
        'stepOrder': 1,
      },
      {
        'stepEn':
            'Lift safely with correct jack point. Remove wheel, inspect tube/tire and valve stem for cuts and rim seal.',
        'stepMr':
            'योग्य जॅक पॉइंटवर सुरक्षित उचला. चाक काढा, ट्यूब/टायर आणि व्हॉल्व्ह स्टेम तपासा, रिम सील पहा.',
        'stepOrder': 2,
      },
      {
        'stepEn':
            'Repair puncture per patch kit or replace tube/tire. Clean rim rust before refitting bead.',
        'stepMr':
            'पॅच किटप्रमाणे पंचर दुरुस्ती किंवा ट्यूब/टायर बदला. बीड आधी रिमवरील गंज साफ करा.',
        'stepOrder': 3,
      },
      {
        'stepEn':
            'Torque wheel nuts in star pattern to spec; inflate to placard pressure and recheck after short run.',
        'stepMr':
            'नट्स तार्‍याच्या नमुन्याने स्पेसप्रमाणे घट्ट करा; दाब भरा आणि थोडे चालवून पुन्हा तपासा.',
        'stepOrder': 4,
      },
    ],
  },
  {
    'titleEn': 'Brakes Weak or Not Holding',
    'titleMr': 'ब्रेक कमजोर किंवा थांबवत नाहीत',
    'descriptionEn':
        'Pedal travels to floor, spongy feel, pulling one side, or tractor does not stop safely on a slope.',
    'descriptionMr':
            'पेडल खाली जाते, सॉफ्ट वाटते, एका बाजूला ओढते किंवा उतारावर सुरक्षित थांबत नाही.',
    'keywordsEn':
        'brake pedal fluid master cylinder air leak pad shoe lining parking brake tractor stop',
    'keywordsMr':
        'ब्रेक पेडल द्रव मास्टर सिलिंडर हवा लीक पॅड शू लाइनिंग पार्किंग ब्रेक ट्रॅक्टर थांबवणे',
    'severity': 'red',
    'category': 'brakes',
    'steps': [
      {
        'stepEn':
            'Check brake fluid reservoir level and color. Top up only with specified DOT fluid—never mix types.',
        'stepMr':
            'ब्रेक द्रव रिझर्व्हॉयर पातळी आणि रंग तपासा. फक्त सूचित DOT द्रव वापरा — प्रकार मिसळू नका.',
        'stepOrder': 1,
      },
      {
        'stepEn':
            'Inspect lines and wheel cylinders for wet spots. Spongy pedal often means air—needs bleeding by mechanic.',
        'stepMr':
            'लाइन्स आणि व्हील सिलिंडर ओले ठिकाणी तपासा. सॉफ्ट पेडल म्हणजे हवा — ब्लीडिंग मिस्त्रीकडे करा.',
        'stepOrder': 2,
      },
      {
        'stepEn':
            'Check parking brake linkage and rear shoe/pad wear indicators if fitted.',
        'stepMr':
            'पार्किंग ब्रेक लिंकेज आणि मागील शू/पॅड घसरण तपासा.',
        'stepOrder': 3,
      },
      {
        'stepEn':
            'If braking is unsafe, tow slowly to workshop—do not haul heavy loads downhill.',
        'stepMr':
            'ब्रेक असुरक्षित असल्यास हळू खेचून वर्कशॉपला न्या — जड माल उतारावरून नेऊ नका.',
        'stepOrder': 4,
      },
    ],
  },
  {
    'titleEn': 'PTO Will Not Engage or Spin',
    'titleMr': 'पीटीओ जुळत नाही किंवा फिरत नाही',
    'descriptionEn':
        'Lever or button moved but shaft does not turn; slips under load, or strange noise from gearbox area.',
    'descriptionMr':
            'लीव्हर दिला तरी शाफ्ट फिरत नाही; भाराखाली घसरते किंवा गिअरबॉक्साजवळ विचित्र आवाज.',
    'keywordsEn':
        'PTO power take off shaft clutch lever implement shear bolt gearbox tractor rpm',
    'keywordsMr':
        'पीटीओ पॉवर टेक ऑफ शाफ्ट क्लच लीव्हर अंमलबजावणी शियर बोल्ट गिअरबॉक्स ट्रॅक्टर',
    'severity': 'orange',
    'category': 'pto',
    'steps': [
      {
        'stepEn':
            'Confirm engine RPM in correct band, neutral/brake interlocks satisfied, and PTO lever fully engaged.',
        'stepMr':
            'इंजिन RPM योग्य आहे का, न्यूट्रल/ब्रेक इंटरलॉक पूर्ण, PTO लीव्हर पूर्ण जुळला आहे का तपासा.',
        'stepOrder': 1,
      },
      {
        'stepEn':
            'Inspect shaft guard, coupling, and implement input for obstruction or wrong spline count.',
        'stepMr':
            'शाफ्ट गार्ड, कपलिंग आणि अंमलबजावणी इनपुट अडथळा किंवा चुकीचे स्प्लाइन तपासा.',
        'stepOrder': 2,
      },
      {
        'stepEn':
            'Check shear bolt or slip clutch on implement—replace with correct grade only.',
        'stepMr':
            'अंमलबजावणीवरील शियर बोल्ट किंवा स्लिप क्लच तपासा — फक्त योग्य ग्रेड बदला.',
        'stepOrder': 3,
      },
      {
        'stepEn':
            'If gearbox oil low or metallic noise, stop PTO use and consult mechanic.',
        'stepMr':
            'गिअर तेल कमी किंवा धातू आवाज — PTO वापर थांबवा, मिस्त्रीला दाखवा.',
        'stepOrder': 4,
      },
    ],
  },
  {
    'titleEn': 'Hydraulic Lift Slow or Not Responding',
    'titleMr': 'हायड्रॉलिक लिफ्ट हळू किंवा प्रतिसाद नाही',
    'descriptionEn':
        'Three-point hitch rises slowly, jerks, drifts down, or does not lift at all; controls feel dead.',
    'descriptionMr':
            'थ्री-पॉइंट हिच हळू उठतो, खडखडतो, खाली घसरतो किंवा उठतच नाही; नियंत्रणे मृत वाटतात.',
    'keywordsEn':
        'hydraulic lift hitch spool valve pump oil filter cylinder leak draft control tractor',
    'keywordsMr':
        'हायड्रॉलिक लिफ्ट हिच स्पूल व्हॉल्व्ह पंप तेल फिल्टर सिलिंडर लीक ड्राफ्ट ट्रॅक्टर',
    'severity': 'orange',
    'category': 'hydraulic',
    'steps': [
      {
        'stepEn':
            'Check hydraulic oil sight glass/dipstick with boom lowered and cold. Use correct ISO VG oil.',
        'stepMr':
            'बूम खाली आणि थंड अवस्थेत तेल दृश्य/डिपस्टिक तपासा. योग्य ISO VG तेल वापरा.',
        'stepOrder': 1,
      },
      {
        'stepEn':
            'Inspect return line filter and suction strainer for clogging; replace per hours schedule.',
        'stepMr':
            'रिटर्न फिल्टर आणि सक्शन स्ट्रेनर अडकले आहे का तपासा; तासानुसार बदला.',
        'stepOrder': 2,
      },
      {
        'stepEn':
            'Bleed air if cylinder was opened: raise/lower slowly per manual. Look for hose weeps under pressure.',
        'stepMr':
            'सिलिंडर उघडला असल्यास हवा काढा: मॅन्युअलप्रमाणे हळू उचला/खाली करा. दाबाखाली होज गळती पहा.',
        'stepOrder': 3,
      },
      {
        'stepEn':
            'If pump whines hot only or relief valve stuck suspected, stop heavy draft work—service needed.',
        'stepMr':
            'फक्त गरम असताना पंप आवाज किंवा रिलीफ अडकला — जड ड्राफ्ट थांबवा, सर्विस लागेल.',
        'stepOrder': 4,
      },
    ],
  },
  {
    'titleEn': 'Battery Not Charging / Keeps Going Flat',
    'titleMr': 'बॅटरी चार्ज होत नाही / लवकर संपते',
    'descriptionEn':
        'Starts after charge but dies overnight; dash charge lamp stays on; dim lights at idle that brighten with RPM.',
    'descriptionMr':
            'चार्जनंतर सुरू होते पण रात्री संपते; चार्ज दिवा चालू; आयडलवर दिवे कमकुवत, RPM वर उजळतात.',
    'keywordsEn':
        'battery alternator regulator charging volt dash light belt terminals tractor electrical',
    'keywordsMr':
        'बॅटरी अल्टरनेटर रेग्युलेटर चार्जिंग व्होल्ट दिवा बेल्ट टर्मिनल ट्रॅक्टर वीज',
    'severity': 'orange',
    'category': 'electrical',
    'steps': [
      {
        'stepEn':
            'Clean and tighten battery terminals; check earth strap to chassis and engine block.',
        'stepMr':
            'बॅटरी टर्मिनल साफ व घट्ट करा; चॅसिस व ब्लॉकला अर्थ स्ट्रॅप तपासा.',
        'stepOrder': 1,
      },
      {
        'stepEn':
            'Inspect alternator belt tension and cracks—loose belt gives low charge at idle.',
        'stepMr':
            'अल्टरनेटर बेल्ट तणाव आणि फटी तपासा — सैल बेल्टमुळे आयडलवर कमी चार्ज.',
        'stepOrder': 2,
      },
      {
        'stepEn':
            'With multimeter on battery, engine mid-RPM should read ~13.8–14.5 V. Much lower means alternator/regulator fault.',
        'stepMr':
            'मल्टीमीटर बॅटरीवर, मध्यम RPM वर ~१३.८–१४.५ V. खूप कमी = अल्टरनेटर/रेग्युलेटर दोष.',
        'stepOrder': 3,
      },
      {
        'stepEn':
            'Parasitic drain test if battery dies parked—remove fuses one by one or seek electrician.',
        'stepMr':
            'उभे ठेवल्यावर बॅटरी संपते — फ्यूज एकेक काढून किंवा इलेक्ट्रिशियनकडे चाचणी करा.',
        'stepOrder': 4,
      },
    ],
  },
  {
    'titleEn': 'Steering Heavy or Loose Play',
    'titleMr': 'स्टीयरिंग जड किंवा खेळ (प्ले) जास्त',
    'descriptionEn':
        'Wheel needs strong effort, wanders on road, clunks over bumps, or has excessive free play before wheels turn.',
    'descriptionMr':
            'व्हील जबर प्रयत्न लागतो, रस्त्यावर भटकतो, खड्ड्यात खडखडतो किंवा चाक फिरण्यापूर्वी खूप फुरफुर.',
    'keywordsEn':
        'steering power steering fluid linkage ball joint king pin tie rod tire pressure tractor',
    'keywordsMr':
        'स्टीयरिंग पावर स्टीयरिंग द्रव लिंकेज बॉल जॉइंट किंग पिन टाय रॉड टायर दाब ट्रॅक्टर',
    'severity': 'orange',
    'category': 'steering',
    'steps': [
      {
        'stepEn':
            'Check tyre pressures left/right equal and front alignment not obviously toe-out.',
        'stepMr':
            'डावे/उजवे टायर दाब समान आणि पुढील अलाइनमेंट स्पष्ट टो-आउट नाही तपासा.',
        'stepOrder': 1,
      },
      {
        'stepEn':
            'Inspect power steering reservoir level and leaks on ram hoses. Top up with correct oil only.',
        'stepMr':
            'पावर स्टीयरिंग रिझर्व्हॉयर पातळी आणि रॅम होज लीक तपासा. फक्त योग्य तेल भरा.',
        'stepOrder': 2,
      },
      {
        'stepEn':
            'Have helper rock wheel while you watch tie rod ends and drag link for movement at joints.',
        'stepMr':
            'सहाय्यकाने व्हील हलवताना टाय रॉड आणि ड्रॅग लिंक जॉइंट हालचाल पहा.',
        'stepOrder': 3,
      },
      {
        'stepEn':
            'Grease nipples on schedule; if play remains large, do not road at speed—workshop visit.',
        'stepMr':
            'ग्रीस निपल वेळापत्रकाने; खेळ मोठा असल्यास वेगाने रस्त्यावरून नका — वर्कशॉप.',
        'stepOrder': 4,
      },
    ],
  },
  {
    'titleEn': 'Transmission Slipping or Hard to Shift',
    'titleMr': 'ट्रांसमिशन घसरण किंवा गियर जड',
    'descriptionEn':
        'Engine revs rise without speed, clutch smells hot, gears grind, or lever will not enter gear.',
    'descriptionMr':
            'वेगाशिवाय RPM वाढतात, क्लच गरम वास, गियर खरखरतात किंवा लीव्हर गियरात जात नाही.',
    'keywordsEn':
        'transmission clutch gear shift synchronizer oil slip smell tractor HMT',
    'keywordsMr':
        'ट्रांसमिशन क्लच गियर शिफ्ट सिन्क्रोनायझर तेल स्लिप वास ट्रॅक्टर',
    'severity': 'red',
    'category': 'transmission',
    'steps': [
      {
        'stepEn':
            'Check clutch free play at pedal/bell crank per manual—too little causes slip, too much prevents full release.',
        'stepMr':
            'मॅन्युअलप्रमाणे पेडल/बेल क्रॅंकवर क्लच फ्री प्ले तपासा — कमी = स्लिप, जास्त = सोडत नाही.',
        'stepOrder': 1,
      },
      {
        'stepEn':
            'Verify transmission/hydraulic oil level and grade; low oil causes hard shift and noise.',
        'stepMr':
            'ट्रांसमिशन/हायड्रॉलिक तेल पातळी आणि ग्रेड तपासा; कमी तेलामुळे जड शिफ्ट आणि आवाज.',
        'stepOrder': 2,
      },
      {
        'stepEn':
            'Double-clutch or match RPM on non-sync boxes; do not force lever—bends forks.',
        'stepMr':
            'नॉन-सिंक बॉक्सवर RPM जुळवा; लीव्हर जबरदस्ती नका — फॉर्क वाकू शकतात.',
        'stepOrder': 3,
      },
      {
        'stepEn':
            'Burning clutch or metal in oil—stop towing, call mechanic for split inspection.',
        'stepMr':
            'क्लच जळतो किंवा तेलात धातू — खेचणे थांबवा, मिस्त्रीला तपासासाठी बोलवा.',
        'stepOrder': 4,
      },
    ],
  },
  // --- 20 additional common field issues (11–30) ---
  {
    'titleEn': 'Black Smoke Under Load',
    'titleMr': 'भाराखाली काळा धूर',
    'descriptionEn':
        'Thick black exhaust when pulling implement or high throttle—usually over-fuelling or restricted air.',
    'descriptionMr':
        'अंमलबजावणी खेचताना किंवा जास्त थ्रॉटलवर जाड काळा धूर — बहुधा जास्त इंधन किंवा वायू अडथळा.',
    'keywordsEn':
        'black smoke exhaust fuel injector air filter overload turbo tractor diesel',
    'keywordsMr':
        'काळा धूर एग्झॉस्ट इंधन इंजेक्टर वायु फिल्टर ओव्हरलोड टर्बो ट्रॅक्टर डीझेल',
    'severity': 'orange',
    'category': 'exhaust',
    'steps': [
      {
        'stepEn':
            'Reduce draft/RPM—if smoke clears, load was too high or gear too tall for conditions.',
        'stepMr':
            'ड्राफ्ट/RPM कमी करा — धूर गेला तर भार जास्त किंवा गियर मोठा होता.',
        'stepOrder': 1,
      },
      {
        'stepEn':
            'Check/clean or replace air filter and intake boot leaks after filter.',
        'stepMr':
            'वायु फिल्टर साफ/बदला आणि फिल्टरनंतरच्या बूट लीक तपासा.',
        'stepOrder': 2,
      },
      {
        'stepEn':
            'Inspect injectors and fuel return lines for leaks—diesel wetness on head means workshop.',
        'stepMr':
            'इंजेक्टर आणि रिटर्न लाइन लीक तपासा — हेडवर डीझेल ओले = वर्कशॉप.',
        'stepOrder': 3,
      },
    ],
  },
  {
    'titleEn': 'White Smoke on Cold Start',
    'titleMr': 'थंड सुरुवातीवर पांढरा धूर',
    'descriptionEn':
        'Milky white smoke at startup that may fade when warm—often unburnt fuel, coolant leak, or cold timing.',
    'descriptionMr':
        'सुरुवातीला दूधासारखा पांढरा धूर, गरम झाल्यावर कमी — अजिंकित इंधन, कूलंट लीक किंवा थंड टायमिंग.',
    'keywordsEn':
        'white smoke cold start coolant head gasket unburnt fuel tractor morning',
    'keywordsMr':
        'पांढरा धूर थंड सुरुवात कूलंट हेड गॅस्केट इंधन ट्रॅक्टर सकाळ',
    'severity': 'orange',
    'category': 'exhaust',
    'steps': [
      {
        'stepEn':
            'Let engine warm 5–10 min—short white puff is normal in winter on diesel.',
        'stepMr':
            'इंजिन ५–१० मिनिटे गरम करा — हिवाळ्यात लहान पांढरा पुफ सामान्य.',
        'stepOrder': 1,
      },
      {
        'stepEn':
            'If sweet smell or coolant dropping, check radiator cap oil for mayo—head gasket suspected.',
        'stepMr':
            'गोड वास किंवा कूलंट कमी — रेडिएटर कॅप/तेलात मेयो — हेड गॅस्केट संशय.',
        'stepOrder': 2,
      },
      {
        'stepEn':
            'If smoke stays heavy warm, scan injectors and compression test with mechanic.',
        'stepMr':
            'गरम असतानाही जाड धूर — इंजेक्टर आणि कंप्रेशन चाचणी मिस्त्रीकडे.',
        'stepOrder': 3,
      },
    ],
  },
  {
    'titleEn': 'Blue Smoke / Burning Oil Smell',
    'titleMr': 'निळा धूर / जळलेल्या तेलाचा वास',
    'descriptionEn':
        'Blue-grey smoke especially at idle or after overrun; oil level drops between checks.',
    'descriptionMr':
        'निळा-राखाडी धूर विशेषतः आयडलवर; तेल पातळी तपासण्यात दरम्यान कमी होते.',
    'keywordsEn':
        'blue smoke oil burning rings valve seals turbo tractor exhaust consumption',
    'keywordsMr':
        'निळा धूर तेल जळणे रिंग व्हॉल्व्ह सील टर्बो ट्रॅक्टर एग्झॉस्ट',
    'severity': 'red',
    'category': 'engine',
    'steps': [
      {
        'stepEn':
            'Check dipstick overfill—too much oil can smoke; drain to correct mark if high.',
        'stepMr':
            'डिपस्टिकने जास्त भरले का — जास्त तेलामुळे धूर; जास्त असल्यास काढून योग्य पातळी.',
        'stepOrder': 1,
      },
      {
        'stepEn':
            'Look for external leaks onto hot exhaust manifold—fix leak before chasing internals.',
        'stepMr':
            'गरम मॅनिफोल्डवर बाह्य लीक पहा — आतल्या दोषापूर्वी लीक दुरुस्ती.',
        'stepOrder': 2,
      },
      {
        'stepEn':
            'Continuous blue at load often rings/valve guides—limit hours and plan engine work.',
        'stepMr':
            'भारावर सतत निळा — रिंग/व्हॉल्व्ह गाइड; तास कमी करा, इंजिन कामाची योजना.',
        'stepOrder': 3,
      },
    ],
  },
  {
    'titleEn': 'Diesel Leaking From Tank or Lines',
    'titleMr': 'टाकी किंवा लाइनमधून डीझेल गळती',
    'descriptionEn':
        'Wet spots under tank, smell of diesel in cab, or drips along steel lines and filter head.',
    'descriptionMr':
        'टाकीखाली ओले ठिकाण, कॅबमध्ये डीझेल वास किंवा लाइन/फिल्टर हेडवरून थेंब.',
    'keywordsEn':
        'diesel leak tank fuel line banjo washer filter o-ring spill tractor fire risk',
    'keywordsMr':
        'डीझेल लीक टाकी इंधन लाइन बांजो वॉशर फिल्टर ओ-रिंग ट्रॅक्टर आग',
    'severity': 'red',
    'category': 'fuel',
    'steps': [
      {
        'stepEn':
            'Shut engine off, no sparks—wipe leak area dry, pressurize slowly with hand primer to see source.',
        'stepMr':
            'इंजिन बंद, ठिणगी नाही — लीक जागा कोरडी करा, हाताने हळू दाबून स्रोत शोधा.',
        'stepOrder': 1,
      },
      {
        'stepEn':
            'Snug banjo bolts and filter bowl evenly—do not over-torque plastic bowls.',
        'stepMr':
            'बांजो बोल्ट आणि फिल्टर बाउल समान घट्ट — प्लास्टिक बाउल जास्त टॉर्क नका.',
        'stepOrder': 2,
      },
      {
        'stepEn':
            'Replace cracked rubber hose sections; carry spill kit—diesel on hot exhaust can ignite.',
        'stepMr':
            'फटले रबर होज बदला; स्पिल किट ठेवा — गरम एग्झॉस्टवर डीझेल पेटू शकते.',
        'stepOrder': 3,
      },
    ],
  },
  {
    'titleEn': 'Clutch Dragging / Gear Grinds When Shifting',
    'titleMr': 'क्लच ड्रॅग / गियर शिफ्टवेळी खरखरणे',
    'descriptionEn':
        'With clutch pressed, gears still crunch; tractor creeps in gear at standstill.',
    'descriptionMr':
        'क्लच दाबला तरी गियर खरखरतो; उभे असतानाही गियरात ट्रॅक्टर पुढे सरकते.',
    'keywordsEn':
        'clutch drag release bearing plate adjustment free play gear grind tractor',
    'keywordsMr':
        'क्लच ड्रॅग रिलीज बेअरिंग प्लेट समायोजन फ्री प्ले गियर ट्रॅक्टर',
    'severity': 'orange',
    'category': 'clutch',
    'steps': [
      {
        'stepEn':
            'Verify clutch pedal free play and full stroke—cable or linkage may need adjustment.',
        'stepMr':
            'क्लच पेडल फ्री प्ले आणि पूर्ण स्ट्रोक तपासा — केबल/लिंकेज समायोजन लागू शकते.',
        'stepOrder': 1,
      },
      {
        'stepEn':
            'Shut off, select neutral, press clutch—if rear PTO shaft still tries to turn, internal drag.',
        'stepMr':
            'बंद, न्यूट्रल, क्लच — मागील PTO शाफ्ट फिरायचा प्रयत्न करत असल्यास अंतर्गत ड्रॅग.',
        'stepOrder': 2,
      },
      {
        'stepEn':
            'Oil contamination on clutch from engine/rear seal—requires split repair by workshop.',
        'stepMr':
            'इंजिन/सीलमुळे क्लचवर तेल — स्प्लिट दुरुस्ती वर्कशॉप.',
        'stepOrder': 3,
      },
    ],
  },
  {
    'titleEn': 'Engine Vibrates Badly at Certain RPM',
    'titleMr': 'ठराविक RPM वर इंजिन जोरात कंपन',
    'descriptionEn':
        'Whole tractor shakes at idle band or mid-RPM; mirrors blur; may follow recent repair.',
    'descriptionMr':
        'आयडल किंवा मध्यम RPM वर संपूर्ण ट्रॅक्टर हलते; आरसे अस्पष्ट; नुकतेच दुरुस्ती झाली असू शकते.',
    'keywordsEn':
        'vibration engine mount fan imbalance flywheel bolt loose tractor rpm shake',
    'keywordsMr':
        'कंपन इंजिन माउंट फॅन असंतुलन फ्लायव्हील बोल्ट सैल ट्रॅक्टर',
    'severity': 'orange',
    'category': 'engine',
    'steps': [
      {
        'stepEn':
            'Check engine mounts and frame bolts for cracks; torque to spec if loose.',
        'stepMr':
            'इंजिन माउंट आणि फ्रेम बोल्ट फटी तपासा; सैल असल्यास स्पेसप्रमाणे टॉर्क.',
        'stepOrder': 1,
      },
      {
        'stepEn':
            'Inspect fan for missing blade or bent shroud; stop if wobble visible—fan can detach.',
        'stepMr':
            'फॅनला ब्लेड कमी किंवा श्राऊड वाकले — हलणे दिसल्यास थांबवा, फॅन उडू शकतो.',
        'stepOrder': 2,
      },
      {
        'stepEn':
            'If after clutch job, verify pilot bearing and alignment—return to installer.',
        'stepMr':
            'क्लच कामानंतर पायलट बेअरिंग व अलाइनमेंत — इंस्टॉलरकडे परत जा.',
        'stepOrder': 3,
      },
    ],
  },
  {
    'titleEn': 'Headlights or Work Lights Not Working',
    'titleMr': 'हेडलाइट किंवा वर्क लाइट चालत नाहीत',
    'descriptionEn':
        'One or all lamps dead; flicker over bumps; fuse pops when turning lights on.',
    'descriptionMr':
        'एक किंवा सर्व दिवे बंद; खड्ड्यात चमकणे; लाइट लावताच फ्यूज उडते.',
    'keywordsEn':
        'headlight bulb fuse relay switch wiring connector tail lamp tractor 12v',
    'keywordsMr':
        'हेडलाइट बल्ब फ्यूज रिले स्विच वायरिंग कनेक्टर टेल लॅम्प ट्रॅक्टर',
    'severity': 'green',
    'category': 'lights',
    'steps': [
      {
        'stepEn':
            'Check main light switch and dashboard dimmer if fitted; try high and low beam.',
        'stepMr':
            'मुख्य लाइट स्विच आणि डिमर तपासा; हाय/लो बीम चाचणी.',
        'stepOrder': 1,
      },
      {
        'stepEn':
            'Replace blown fuse with same amp rating only; if blows again, find short before next fuse.',
        'stepMr':
            'फक्त समान अॅम्प फ्यूज बदला; पुन्हा उडत असल्यास शॉर्ट शोधा.',
        'stepOrder': 2,
      },
      {
        'stepEn':
            'Wiggle harness at steering column and fenders—corrosion common at bullet connectors.',
        'stepMr':
            'स्टीयरिंग कॉलम व फेंडरजवळ हार्नेस हलवा — बुलेट कनेक्टरवर करोशन.',
        'stepOrder': 3,
      },
    ],
  },
  {
    'titleEn': 'Air Filter Chokes Power / Black Dust in Service',
    'titleMr': 'वायु फिल्टरमुळे पॉवर कमी / सेव्हिसमध्ये काळी धूळ',
    'descriptionEn':
        'Engine feels weak in dust season; filter minder red; lots of crop dust in fields.',
    'descriptionMr':
        'धुळीच्या हंगामात इंजिन कमजोर; फिल्टर इंडिकेटर लाल; शेतात पिकाची धूळ जास्त.',
    'keywordsEn':
        'air filter restriction dust chaff power loss service primary secondary tractor',
    'keywordsMr':
        'वायु फिल्टर अडथळा धूळ कचरा पॉवर कमी सर्व्हिस प्रायमरी सेकंदरी ट्रॅक्टर',
    'severity': 'orange',
    'category': 'filters',
    'steps': [
      {
        'stepEn':
            'Stop in clean area; tap outer primary gently or replace per dust hours—not with compressed air if foam.',
        'stepMr':
            'स्वच्छ जागी थांबा; प्रायमरी हलके टॅप किंवा धुळीप्रमाणे बदला — फोमसाठी कॉम्प्रेस हवा नका.',
        'stepOrder': 1,
      },
      {
        'stepEn':
            'Check that precleaner/ejector works and rain cap faces rear on road travel.',
        'stepMr':
            'प्रिक्लीनर/इजेक्टर चालतो का आणि रेन कॅप रस्त्यावर मागे आहे का तपासा.',
        'stepOrder': 2,
      },
      {
        'stepEn':
            'Never run without filter—even short trip scores cylinder walls with dust.',
        'stepMr':
            'फिल्टराशिवाय चालवू नका — लहान प्रवासही धुळीने सिलिंडर खराब करते.',
        'stepOrder': 3,
      },
    ],
  },
  {
    'titleEn': 'Water or Contamination in Diesel',
    'titleMr': 'डीझेलमध्ये पाणी किंवा प्रदूषण',
    'descriptionEn':
        'Engine sputters, dies under load after rain, or filter bowl shows milky layer.',
    'descriptionMr':
        'इंजिन खडखडतो, पावसानंतर भारावर बंद, किंवा फिल्टर बाउलमध्ये दूधासारखा थर.',
    'keywordsEn':
        'water in fuel diesel separator drain bowl algae tractor bad fuel tank',
    'keywordsMr':
        'इंधनात पाणी डीझेल सेपरेटर ड्रेन बाउल शैवाल ट्रॅक्टर खराब इंधन',
    'severity': 'red',
    'category': 'fuel',
    'steps': [
      {
        'stepEn':
            'Stop engine; drain water trap/sedimenter bowl until clear diesel flows—catch in safe container.',
        'stepMr':
            'इंजिन बंद; वॉटर ट्रॅप/सेडिमेंटर खाली साफ डीझेल येईपर्यंत सोडा — सुरक्षित भांड्यात.',
        'stepOrder': 1,
      },
      {
        'stepEn':
            'Replace fuel filter element; fill new filter with clean diesel before start.',
        'stepMr':
            'इंधन फिल्टर बदला; नवीन फिल्टर सुरू करण्यापूर्वी स्वच्छ डीझेलने भरा.',
        'stepOrder': 2,
      },
      {
        'stepEn':
            'If tank was filled from doubtful drum, pump tank bottom to waste and polish fuel professionally.',
        'stepMr':
            'संशयित ड्रमने भरले असल्यास तळातून काढून टाका; व्यावसायिकपणे इंधन साफ करा.',
        'stepOrder': 3,
      },
    ],
  },
  {
    'titleEn': 'Clutch Slipping / Burning Smell Under Load',
    'titleMr': 'क्लच घसरण / भाराखाली जळण्याचा वास',
    'descriptionEn':
        'RPM rises without speed increase on slopes; hot smell after heavy PTO or road haul.',
    'descriptionMr':
        'उतारावर वेगाशिवाय RPM वाढतो; जड PTO किंवा रस्त्यानंतर गरम वास.',
    'keywordsEn':
        'clutch slip smell plate worn adjustment overload tractor PTO',
    'keywordsMr':
        'क्लच स्लिप वास प्लेट घसरण समायोजन ओव्हरलोड ट्रॅक्टर PTO',
    'severity': 'red',
    'category': 'clutch',
    'steps': [
      {
        'stepEn':
            'Reduce load immediately—slip generates heat that glazes friction material.',
        'stepMr':
            'त्वरित भार कमी करा — घसरणामुळे घर्षण साहित्य ग्लेझ होते.',
        'stepOrder': 1,
      },
      {
        'stepEn':
            'Check free play again; oil on disc from engine leak causes slip—inspect rear main seal area.',
        'stepMr':
            'फ्री प्ले पुन्हा; डिस्कवर इंजिन लीकमुळे घसरण — मेन सील परिसर पहा.',
        'stepOrder': 2,
      },
      {
        'stepEn':
            'If slip continues on flat ground at moderate load, clutch pack needs replacement.',
        'stepMr':
            'समतल जमिनीवर मध्यम भारावरही घसरण — क्लच पॅक बदल लागेल.',
        'stepOrder': 3,
      },
    ],
  },
  {
    'titleEn': 'Gear Lever Hard to Shift / Stuck in One Gear',
    'titleMr': 'गियर लीव्हर जड / एका गियरात अडकले',
    'descriptionEn':
        'High effort to move lever, or stuck so tractor always drives in that gear; grinding if forced.',
    'descriptionMr':
            'लीव्हर हलवायला जोर लागतो किंवा अडकले — नेहमी त्या गियरात चालते; जबरदस्तीने खरखरणे.',
    'keywordsEn':
        'gear shift stuck fork synchronizer oil cold transmission tractor lever',
    'keywordsMr':
        'गियर शिफ्ट अडकले फॉर्क सिन्क्रोनायझर तेल थंड ट्रॅक्टर लीव्हर',
    'severity': 'orange',
    'category': 'transmission',
    'steps': [
      {
        'stepEn':
            'Clutch fully down, engine off—try rocking tractor to unload gear teeth gently.',
        'stepMr':
            'क्लच पूर्ण, इंजिन बंद — गियर दात हलके मोकळे करण्यास ट्रॅक्टर हलवा.',
        'stepOrder': 1,
      },
      {
        'stepEn':
            'Check oil level when warm; too thick cold oil can cause hard shift in winter.',
        'stepMr':
            'गरम अवस्थेत तेल पातळी; हिवाळ्यात जाड तेलामुळे जड शिफ्ट.',
        'stepOrder': 2,
      },
      {
        'stepEn':
            'If stuck with engine running risks damage—tow to workshop for cover removal.',
        'stepMr':
            'चालू इंजिनात अडकले तर नुकसान — खेचून कव्हर काढण्यास वर्कशॉप.',
        'stepOrder': 3,
      },
    ],
  },
  {
    'titleEn': 'Uneven Rear Tyre Wear',
    'titleMr': 'मागील टायरांचे असमान घसरण',
    'descriptionEn':
        'One side wears faster, centre scrub, or feather edges—often pressure, ballast, or alignment.',
    'descriptionMr':
        'एक बाजू लवकर घसरते, मध्य भाग खरखरतो किंवा किनार्‍या — दाब, बॅलस्ट किंवा अलाइनमेंट.',
    'keywordsEn':
        'tyre wear alignment toe camber ballast pressure dual tractor rear axle',
    'keywordsMr':
        'टायर घसरण अलाइनमेंट टो कॅम्बर बॅलस्ट दाब ड्युअल ट्रॅक्टर',
    'severity': 'green',
    'category': 'wheels',
    'steps': [
      {
        'stepEn':
            'Measure cold pressures both sides; match spec on tyre sidewall for load/speed.',
        'stepMr':
            'दोन्ही बाजूंना थंड दाब मोजा; भार/वेगानुसार साइडवॉलवरील स्पेक जुळवा.',
        'stepOrder': 1,
      },
      {
        'stepEn':
            'Inspect for bent axle, loose wheel bearings, or broken centre guide on duals.',
        'stepMr':
            'वाकलेला एक्सल, सैल बेअरिंग किंवा ड्युअल्सवरील गाइड तपासा.',
        'stepOrder': 2,
      },
      {
        'stepEn':
            'Rotate tyres per manual pattern if wear pattern uneven after pressure fix.',
        'stepMr':
            'दाब ठीक झाल्यानंतरही असमान — मॅन्युअलप्रमाणे रोटेशन करा.',
        'stepOrder': 3,
      },
    ],
  },
  {
    'titleEn': 'Fan or Alternator Belt Squealing',
    'titleMr': 'फॅन किंवा अल्टरनेटर बेल्टचा आवाज (स्क्वील)',
    'descriptionEn':
        'Sharp squeal on startup or when hydraulics load engine; dust on belt or shiny glaze.',
    'descriptionMr':
        'सुरुवातीला किंवा हायड्रॉलिक भारावर तीक्ष्ण आवाज; बेल्टवर धूळ किंवा चकाकी.',
    'keywordsEn':
        'belt squeal alternator fan tensioner pulley glaze tractor adjustment',
    'keywordsMr':
        'बेल्ट स्क्वील अल्टरनेटर फॅन टेन्शनर पुल्ली ट्रॅक्टर',
    'severity': 'orange',
    'category': 'belts',
    'steps': [
      {
        'stepEn':
            'Spray water on belt briefly—if noise stops, slip/tension issue. Adjust to spec deflection.',
        'stepMr':
            'थोडे पाणी फवारले तर आवाज थांबला तर स्लिप/तणाव — स्पेक डिफ्लेक्शनने समायोजन.',
        'stepOrder': 1,
      },
      {
        'stepEn':
            'Inspect pulleys for chips and alignment; replace glazed belt—do not use belt dressing long term.',
        'stepMr':
            'पुल्लीवर तुकडे व अलाइनमेंट; चकाकी बेल्ट बदला — बेल्ट ड्रेसिंग दीर्घकाळ वापरू नका.',
        'stepOrder': 2,
      },
      {
        'stepEn':
            'If alternator bearing noisy when belt off, replace alternator before belt fails.',
        'stepMr':
            'बेल्ट काढल्यावर अल्टरनेटर बेअरिंग आवाज — बेल्ट तुटण्यापूर्वी बदला.',
        'stepOrder': 3,
      },
    ],
  },
  {
    'titleEn': 'Diesel Fuel Filter Clogged / Tractor Loses Power',
    'titleMr': 'डीझेल फिल्टर अडकले / पॉवर कमी होते',
    'descriptionEn':
        'Power returns briefly after filter change then fades; restriction lamp if fitted.',
    'descriptionMr':
        'फिल्टर बदलल्यावर थोडा वेळ पॉवर परत येते मग कमी; प्रतिबंध दिवा असल्यास.',
    'keywordsEn':
        'fuel filter restriction water algae tractor low power element bowl',
    'keywordsMr':
        'इंधन फिल्टर अडथळा पाणी शैवाल ट्रॅक्टर कमी पॉवर एलिमेंट बाउल',
    'severity': 'orange',
    'category': 'fuel',
    'steps': [
      {
        'stepEn':
            'Replace primary and secondary elements per hours; note arrow direction on spin-on.',
        'stepMr':
            'तासानुसार प्रायमरी/सेकंदरी बदला; स्पिन-ऑनवरील बाण दिशा लक्षात ठेवा.',
        'stepOrder': 1,
      },
      {
        'stepEn':
            'Fill new filter with clean diesel, prime hand pump until firm resistance—avoid dry start.',
        'stepMr':
            'नवीन फिल्टर स्वच्छ डीझेलने भरा, हाताने प्राइम करा — कोरडी सुरुवात टाळा.',
        'stepOrder': 2,
      },
      {
        'stepEn':
            'If repeated clogging, tank may need cleaning—stop using suspect fuel source.',
        'stepMr':
            'वारंवार अडकले तर टाकी साफ लागेल — संशयित इंधन स्रोत वापरू नका.',
        'stepOrder': 3,
      },
    ],
  },
  {
    'titleEn': 'Engine Knocking / Pinking Under Load',
    'titleMr': 'भाराखाली इंजिन ठोकणे / पिंकिंग',
    'descriptionEn':
        'Metallic rattle that worse uphill; may follow bad fuel or wrong timing.',
    'descriptionMr':
        'धातू खडखड उतारावर वाढते; खराब इंधन किंवा चुकीचे टायमिंग नंतर.',
    'keywordsEn':
        'knock pinking detonation fuel quality timing injector tractor load',
    'keywordsMr':
        'ठोकणे पिंकिंग डेटोनेशन इंधन गुणवत्ता टायमिंग इंजेक्टर ट्रॅक्टर',
    'severity': 'red',
    'category': 'engine',
    'steps': [
      {
        'stepEn':
            'Use correct cetane diesel from trusted pump; drain suspect fuel if tank recently filled.',
        'stepMr':
            'विश्वासू पंपावरून योग्य सिटेन डीझेल; नुकतेच भरले असल्यास संशयित काढा.',
        'stepOrder': 1,
      },
      {
        'stepEn':
            'Reduce load/RPM immediately—severe knock can hole piston.',
        'stepMr':
            'त्वरित भार/RPM कमी — जोरदार नॉक पिस्टन भोक करू शकतो.',
        'stepOrder': 2,
      },
      {
        'stepEn':
            'If knock persists on light load, scan injectors and pump timing with workshop tools.',
        'stepMr':
            'हलक्या भारावरही नॉक — इंजेक्टर आणि पंप टायमिंग वर्कशॉप साधने.',
        'stepOrder': 3,
      },
    ],
  },
  {
    'titleEn': 'Hydraulic Lift Weak / Hitch Creeps Down',
    'titleMr': 'हायड्रॉलिक लिफ्ट कमजोर / हिच खाली घसरते',
    'descriptionEn':
        'Implement drifts down when engine running; lift is slow with normal RPM and oil warm.',
    'descriptionMr':
        'इंजिन चालू असताना अंमलबजावणी खाली घसरते; तेल गरम आणि सामान्य RPM वर उचलणे हळू.',
    'keywordsEn':
        'hydraulic lift drift down internal leak control valve cylinder tractor hitch',
    'keywordsMr':
        'हायड्रॉलिक लिफ्ट खाली घसरण अंतर्गत लीक कंट्रोल व्हॉल्व्ह सिलिंडर हिच',
    'severity': 'orange',
    'category': 'hydraulic',
    'steps': [
      {
        'stepEn':
            'Warm oil, raise hitch fully, shut engine—if fast drop, leak on cylinder or drop valve.',
        'stepMr':
            'तेल गरम, हिच पूर्ण वर, इंजिन बंद — जलद खाली = सिलिंडर किंवा ड्रॉप व्हॉल्व्ह लीक.',
        'stepOrder': 1,
      },
      {
        'stepEn':
            'Check draft sensing linkage not holding valve mid-travel incorrectly.',
        'stepMr':
            'ड्राफ्ट सेन्सिंग लिंकेज चुकीचे मध्यस्थानात व्हॉल्व्ह धरत नाही तपासा.',
        'stepOrder': 2,
      },
      {
        'stepEn':
            'Internal pump wear needs pressure test—book workshop if creep unsafe for transport.',
        'stepMr':
            'पंप घसरण दाब चाचणी — वाहतुकीस असुरक्षित क्रीप असल्यास वर्कशॉप.',
        'stepOrder': 3,
      },
    ],
  },
  {
    'titleEn': 'Three-Point Hitch Will Not Lower',
    'titleMr': 'थ्री-पॉइंट हिच खाली येत नाही',
    'descriptionEn':
        'Lever moved to lower but arms stay up; may rise when engine off if trapped pressure.',
    'descriptionMr':
        'खाली लीव्हर दिला तरी आर्म वरच राहतात; दाब अडकला असल्यास इंजिन बंदही वर येऊ शकतात.',
    'keywordsEn':
        'hitch stuck up lowering valve lock draft control tractor position control',
    'keywordsMr':
        'हिच वर अडकले खाली व्हॉल्व्ह लॉक ड्राफ्ट कंट्रोल ट्रॅक्टर',
    'severity': 'orange',
    'category': 'hydraulic',
    'steps': [
      {
        'stepEn':
            'Verify external lock pins removed and implement not binding on stops.',
        'stepMr':
            'बाह्य लॉक पिन काढले आणि अंमलबजावणी स्टॉपवर अडकले नाही तपासा.',
        'stepOrder': 1,
      },
      {
        'stepEn':
            'Move draft/position levers through full travel; rock hydraulic control to free stuck spool.',
        'stepMr':
            'ड्राफ्ट/पोझिशन लीव्हर पूर्ण फिरवा; स्पूल मोकळा करण्यास नियंत्रण हलवा.',
        'stepOrder': 2,
      },
      {
        'stepEn':
            'If arms still locked up with load, do not hammer linkages—relieve pressure safely per manual.',
        'stepMr':
            'भारासह अडकले तर लिंकेज हॅमर नका — मॅन्युअलप्रमाणे दाब सुरक्षित सोडा.',
        'stepOrder': 3,
      },
    ],
  },
  {
    'titleEn': 'Starter Clicks / Engine Does Not Crank',
    'titleMr': 'स्टार्टर क्लिक करतो / क्रॅंक होत नाही',
    'descriptionEn':
        'Single click or rapid clicks from solenoid; lights dim heavily; may work after cooling.',
    'descriptionMr':
        'सोलेनॉइड एक किंवा वेगवान क्लिक; दिवे खूप कमकुवत; थंड झाल्यावर चालू शकते.',
    'keywordsEn':
        'starter click solenoid relay battery cable earth tractor crank',
    'keywordsMr':
        'स्टार्टर क्लिक सोलेनॉइड रिले बॅटरी केबल अर्थ ट्रॅक्टर क्रॅंक',
    'severity': 'orange',
    'category': 'electrical',
    'steps': [
      {
        'stepEn':
            'Tap starter lightly with wooden handle while turning key—stuck brushes may free once.',
        'stepMr':
            'की फिरवताना स्टार्टरवर लाकडाने हलके टॅप — ब्रश अडकले तर एकदा मोकळे होतील.',
        'stepOrder': 1,
      },
      {
        'stepEn':
            'Jump-start from good battery with thick cables—if cranks, your battery or connections are weak.',
        'stepMr':
            'जाड केबलने चांगल्या बॅटरीशी जंप — क्रॅंक झाल्यास आपली बॅटरी/जोडणी कमकुवत.',
        'stepOrder': 2,
      },
      {
        'stepEn':
            'If jump does not spin starter, bench test starter/solenoid—replace as unit if bad.',
        'stepMr':
            'जंपनेही फिरत नाही — स्टार्टर/सोलेनॉइड बेंच चाचणी; खराब असल्यास संच बदला.',
        'stepOrder': 3,
      },
    ],
  },
  {
    'titleEn': 'Radiator Blocked With Chaff / Overheats in Harvest',
    'titleMr': 'रेडिएटर कचऱ्याने अडकले / कापणीत अतिताप',
    'descriptionEn':
        'Fine straw packs between fins; temperature rises only in dry crop conditions.',
    'descriptionMr':
            'ओल्या नसलेल्या पिकात तंतू फिनमध्ये भरतात; तापमान फक्त कोरड्या पिकात वाढते.',
    'keywordsEn':
        'radiator chaff straw blockage fins overheating harvest tractor cleaning',
    'keywordsMr':
        'रेडिएटर कचरा तंतू अडथळा फिन अतिताप कापणी ट्रॅक्टर सफाई',
    'severity': 'orange',
    'category': 'cooling',
    'steps': [
      {
        'stepEn':
            'Stop and blow out from engine side outward with low-pressure air—avoid bending fins.',
        'stepMr':
            'थांबा आणि इंजिन बाजूने बाहेर कमी दाबाच्या हवेने फुंका — फिन वाकवू नका.',
        'stepOrder': 1,
      },
      {
        'stepEn':
            'Install fine mesh screen in front seasonally; clean nightly during heavy chaff work.',
        'stepMr':
            'हंगामी पुढे जाळी लावा; जड कचरा कामात रोज रात्री साफ करा.',
        'stepOrder': 2,
      },
      {
        'stepEn':
            'Verify fan shroud not damaged—recirculation of hot air worsens overheating.',
        'stepMr':
            'फॅन श्राऊड नुकसानग्रस्त नाही — गरम हवा पुन्हा फिरल्यास अतिताप वाढतो.',
        'stepOrder': 3,
      },
    ],
  },
  {
    'titleEn': 'Drawbar Loose / Implement Sways on Road',
    'titleMr': 'ड्रॉबार सैल / रस्त्यावर अंमलबजावणी हलते',
    'descriptionEn':
        'Clunk when starting/stopping; pin ovalled or bolts loose; trailer wanders behind tractor.',
    'descriptionMr':
        'सुरू/थांबवताना खडखड; पिन ओव्हल किंवा बोल्ट सैल; ट्रेलर मागे भटकतो.',
    'keywordsEn':
        'drawbar hitch pin sway trailer implement bolts tractor safety chain',
    'keywordsMr':
        'ड्रॉबार हिच पिन हलणे ट्रेलर अंमलबजावणी बोल्ट ट्रॅक्टर सुरक्षा साखळी',
    'severity': 'green',
    'category': 'hitch',
    'steps': [
      {
        'stepEn':
            'Torque drawbar carrier bolts to spec; replace ovalled pin with correct grade pin only.',
        'stepMr':
            'ड्रॉबार कॅरियर बोल्ट स्पेसप्रमाणे टॉर्क; ओव्हल पिन योग्य ग्रेडने बदला.',
        'stepOrder': 1,
      },
      {
        'stepEn':
            'Check safety chain rated for gross weight; cross chains under tongue.',
        'stepMr':
            'एकूण वजनानुसार सुरक्षा साखळी; साखळ्या जिभेखाली क्रॉस करा.',
        'stepOrder': 2,
      },
      {
        'stepEn':
            'For heavy towed loads, consider swinging drawbar locked straight—follow manual limits.',
        'stepMr':
            'जड खेचसाठी ड्रॉबर सरळ लॉक — मॅन्युअल मर्यादा पाळा.',
        'stepOrder': 3,
      },
    ],
  },
];
