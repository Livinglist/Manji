import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;

import 'package:kanji_dictionary/utils/string_extension.dart';

class GoogleApiProvider {
  static const String _endpoint = String.fromEnvironment('MANJI_OCR_ENDPOINT');

  /// Calls an authenticated backend which performs Google Vision OCR.
  /// Service account credentials belong on the backend, never in the app.
  static Future<String> extractTextFromImage(String image) async {
    if (_endpoint.isEmpty) {
      throw StateError(
        'Configure MANJI_OCR_ENDPOINT to enable text recognition.',
      );
    }
    final Uri endpoint = Uri.parse(_endpoint);
    if (endpoint.scheme != 'https') {
      throw StateError('MANJI_OCR_ENDPOINT must use HTTPS.');
    }
    final String? token = await FirebaseAuth.instance.currentUser?.getIdToken();
    if (token == null) throw StateError('Sign in to use text recognition.');
    final http.Response response = await http.post(
      endpoint,
      headers: <String, String>{
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode(<String, String>{'image': image}),
    );
    if (response.statusCode != 200) {
      throw StateError('Text recognition failed (${response.statusCode}).');
    }
    final Map<String, dynamic> result =
        jsonDecode(response.body) as Map<String, dynamic>;
    return result['text'] as String? ?? '';
  }

  static Future<List<String>> extractKanjiFromImage(String image) async =>
      (await extractTextFromImage(image)).getKanjis();
}
