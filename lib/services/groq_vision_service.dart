import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:http/http.dart' as http;
import 'package:internet_connection_checker/internet_connection_checker.dart';

/// Groq Cloud vision (Llama 4 Scout). Set at build time:
/// `flutter run --dart-define=GROQ_API_KEY=your_key`
///
/// Docs: https://console.groq.com/docs/vision
class GroqVisionService {
  GroqVisionService._();
  static final GroqVisionService instance = GroqVisionService._();

  static const String _apiKey = String.fromEnvironment(
    'GROQ_API_KEY',
    defaultValue: '',
  );
  static const String _model = 'meta-llama/llama-4-scout-17b-16e-instruct';
  static const _url = 'https://api.groq.com/openai/v1/chat/completions';

  /// Base64 request body limit per Groq docs (~4MB); we stay under ~3.2M chars.
  static const int _base64SafetyChars = 3_200_000;

  static bool get isConfigured => _apiKey.isNotEmpty;

  static Future<bool> hasUsableInternet() async {
    return InternetConnectionChecker.instance.hasConnection;
  }

  /// Sends JPEG bytes + farmer text to Groq; returns assistant text to merge into search box.
  Future<String> analyzeTractorPhoto({
    required Uint8List imageBytes,
    required String farmerTextHint,
    required bool useMarathi,
  }) async {
    if (!isConfigured) {
      throw StateError(
        'GROQ_API_KEY missing. Build with: flutter run --dart-define=GROQ_API_KEY=gsk_...',
      );
    }

    final jpeg = await _compressUnderGroqLimit(imageBytes);
    final dataUrl =
        'data:image/jpeg;base64,${base64Encode(jpeg)}';

    final base = useMarathi
        ? 'यंत्रमित्र एआय: हा फोटो शेतकऱ्याच्या ट्रॅक्टर किंवा शेती यंत्राच्या समस्येचा आहे. दृश्यमान सूचना (तेल, धूर, गळती, तुटलेले भाग, दिवे) आणि खालील वर्णन एकत्र विचारात घ्या.'
        : 'YantraMitra AI: this photo relates to a farmer tractor or farm machinery problem. Use visible clues (oil, smoke, leaks, damage, warning lights) together with the farmer note below.';

    final hint = farmerTextHint.trim();
    final instruction = useMarathi
        ? '$base\n\nशेतकऱ्याचे वर्णन (रिक्त असू शकते): "$hint"\n\n'
            'प्रतिसाद: (1) शोधासाठी इंग्रजी कीवर्ड्स स्वल्प, स्वल्पाने विभक्त, '
            '(2) मराठी कीवर्ड्स देवनागरी स्वल्प, स्वल्पाने विभक्त, '
            '(3) एक ओळ: संभाव्य विभाग (इंजिन/हायड्रॉलिक/इ.). फक्त मजकूर, १८० शब्दांपेक्षा कमी.'
        : '$base\n\nFarmer note (may be empty): "$hint"\n\n'
            'Reply with: (1) short comma-separated English search keywords, '
            '(2) short comma-separated Marathi keywords in Devanagari, '
            '(3) one line: likely category (engine/hydraulic/etc). Plain text only, under 180 words.';

    final body = <String, dynamic>{
      'model': _model,
      'temperature': 0.35,
      'max_completion_tokens': 450,
      'messages': [
        {
          'role': 'user',
          'content': [
            {'type': 'text', 'text': instruction},
            {
              'type': 'image_url',
              'image_url': {'url': dataUrl},
            },
          ],
        },
      ],
    };

    final resp = await http
        .post(
          Uri.parse(_url),
          headers: {
            'Authorization': 'Bearer $_apiKey',
            'Content-Type': 'application/json; charset=utf-8',
          },
          body: utf8.encode(jsonEncode(body)),
        )
        .timeout(const Duration(seconds: 90));

    if (resp.statusCode != 200) {
      throw Exception('Groq ${resp.statusCode}: ${utf8.decode(resp.bodyBytes)}');
    }

    final map = jsonDecode(utf8.decode(resp.bodyBytes)) as Map<String, dynamic>;
    final choices = map['choices'] as List<dynamic>?;
    if (choices == null || choices.isEmpty) {
      throw Exception('Groq returned no choices');
    }
    final msg = choices.first['message'] as Map<String, dynamic>?;
    final text = (msg?['content'] as String?)?.trim() ?? '';
    if (text.isEmpty) {
      throw Exception('Empty response from Groq');
    }
    return text;
  }

  Future<Uint8List> _compressUnderGroqLimit(Uint8List raw) async {
    var quality = 82;
    var current = raw;

    for (var attempt = 0; attempt < 10; attempt++) {
      final compressed = await FlutterImageCompress.compressWithList(
        current,
        minWidth: 960,
        minHeight: 960,
        quality: quality,
        format: CompressFormat.jpeg,
      );

      if (compressed.isNotEmpty) {
        current = Uint8List.fromList(compressed);
      }

      final b64Len = base64Encode(current).length;
      if (b64Len < _base64SafetyChars) {
        return current;
      }
      quality = (quality - 12).clamp(22, 100);
    }
    return current;
  }
}
