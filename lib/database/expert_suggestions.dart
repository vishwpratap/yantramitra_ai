class ExpertSuggestion {
  final String tipEn;
  final String tipMr;

  const ExpertSuggestion({
    required this.tipEn,
    required this.tipMr,
  });

  String forLanguage(String language) => language == 'mr' ? tipMr : tipEn;
}

const List<ExpertSuggestion> expertSuggestions = [
  ExpertSuggestion(
    tipEn: 'Check engine oil level daily before first start; top up only with recommended grade.',
    tipMr: 'पहिल्या स्टार्टपूर्वी रोज इंजिन ऑइल लेव्हल तपासा; फक्त शिफारस केलेला ग्रेडच भरा.',
  ),
  ExpertSuggestion(
    tipEn: 'Clean air filter regularly in dusty fields to prevent power loss and black smoke.',
    tipMr: 'धुळीच्या शेतात पॉवर कमी होऊ नये म्हणून एअर फिल्टर नियमित स्वच्छ करा.',
  ),
  ExpertSuggestion(
    tipEn: 'Drain water from fuel sediment bowl every week to protect injectors and pump.',
    tipMr: 'इंजेक्टर व पंप सुरक्षित ठेवण्यासाठी आठवड्यातून एकदा फ्युएल सेडिमेंट बाउलमधील पाणी काढा.',
  ),
  ExpertSuggestion(
    tipEn: 'Maintain radiator fins clean and unobstructed, especially during harvest season.',
    tipMr: 'विशेषतः कापणीच्या काळात रेडिएटर फिन्स स्वच्छ आणि मोकळे ठेवा.',
  ),
  ExpertSuggestion(
    tipEn: 'Check tire pressure every 7 days; correct PSI improves mileage and reduces wear.',
    tipMr: 'दर ७ दिवसांनी टायर प्रेशर तपासा; योग्य PSI ने मायलेज वाढते आणि झीज कमी होते.',
  ),
  ExpertSuggestion(
    tipEn: 'Tighten wheel nuts in star pattern after any puncture repair or wheel removal.',
    tipMr: 'पंक्चर दुरुस्ती किंवा चाक काढल्यानंतर व्हील नट्स स्टार पॅटर्नने घट्ट करा.',
  ),
  ExpertSuggestion(
    tipEn: 'Grease all lubrication points on schedule to avoid premature bearing and joint failure.',
    tipMr: 'बेअरिंग व जॉइंट खराब होऊ नयेत म्हणून वेळापत्रकानुसार सर्व ग्रीस पॉइंट्सला ग्रीस करा.',
  ),
  ExpertSuggestion(
    tipEn: 'Do not overload implements beyond tractor rating; it damages clutch and transmission.',
    tipMr: 'ट्रॅक्टरच्या क्षमतेपेक्षा जास्त भार देऊ नका; क्लच आणि ट्रान्समिशनला नुकसान होते.',
  ),
  ExpertSuggestion(
    tipEn: 'Inspect hydraulic hoses for cracks and leaks before field operation.',
    tipMr: 'शेतात काम सुरू करण्यापूर्वी हायड्रॉलिक होजमध्ये क्रॅक किंवा गळती तपासा.',
  ),
  ExpertSuggestion(
    tipEn: 'Keep battery terminals clean and tight; apply petroleum jelly to reduce corrosion.',
    tipMr: 'बॅटरी टर्मिनल स्वच्छ व घट्ट ठेवा; गंज कमी करण्यासाठी पेट्रोलियम जेली लावा.',
  ),
  ExpertSuggestion(
    tipEn: 'Engage PTO only at low engine RPM, then increase gradually for safer operation.',
    tipMr: 'PTO कमी RPM वर सुरू करा आणि सुरक्षिततेसाठी हळूहळू RPM वाढवा.',
  ),
  ExpertSuggestion(
    tipEn: 'Record service dates for oil, filters, and brakes to avoid missed maintenance cycles.',
    tipMr: 'ऑइल, फिल्टर्स आणि ब्रेक सर्व्हिसच्या तारखा नोंदवा, मेंटेनन्स चुकू नये.',
  ),
];
