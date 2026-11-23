import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';

// Debug-only HTTP probe. It never uses the real Firebase session or API keys.
// The invalid App Check marker exercises emulator behavior ONLY; it is not
// attestation and must never be used against a real Firebase endpoint.
Future<Map<String, dynamic>>? _localSession;

Future<Map<String, dynamic>> _postLocal(
  int port,
  String path,
  Map<String, dynamic> body, {
  Map<String, String> headers = const {},
}) async {
  final client = HttpClient()
    ..connectionTimeout = const Duration(seconds: 10);
  try {
    final uri = Uri.parse('http://127.0.0.1:$port$path');
    final request = await client.postUrl(uri);
    request.headers.contentType = ContentType.json;
    headers.forEach((name, value) => request.headers.set(name, value));
    request.write(jsonEncode(body));
    final response = await request.close();
    final text = await utf8.decoder.bind(response).join();
    return jsonDecode(text) as Map<String, dynamic>;
  } finally {
    client.close(force: true);
  }
}

Future<Never> runLocalGatewayProbe(Map<String, dynamic> data) async {
  if (!kDebugMode ||
      !(const bool.fromEnvironment('PREMIUM_AI_LOCAL_TEST') ||
          const bool.fromEnvironment('BABY_NAMES_LOCAL_TEST'))) {
    throw StateError('Local Gateway probe is allowed only in debug test mode.');
  }
  // A total deadline also bounds reading the local server response.
  return await _runProbe(data).timeout(const Duration(seconds: 25));
}

Future<Never> _runProbe(Map<String, dynamic> data) async {
  Map<String, dynamic> session;
  try {
    _localSession ??= _postLocal(
      9099,
      '/identitytoolkit.googleapis.com/v1/accounts:signUp?key=local-test',
      {'returnSecureToken': true},
    );
    session = await _localSession!;
    if (session['idToken'] is! String) {
      throw StateError('Local authentication failed.');
    }
  } catch (_) {
    _localSession = null;
    rethrow;
  }

  final response = await _postLocal(
    5001,
    '/demo-shtatzania-ime/us-central1/premiumAiGateway',
    {'data': data},
    headers: {
      'Authorization': 'Bearer ${session['idToken']}',
      'X-Firebase-AppCheck': 'invalid-local-test-token',
    },
  );
  final error = response['error'];
  if (error is! Map) {
    throw StateError('Unexpected local Gateway response; no AI result used.');
  }
  final status = error['status'];
  final message = error['message'];
  debugPrint('LOCAL_PREMIUM_AI ${data['feature']}/${data['operation']}: '
      '$status - $message');
  // Deliberately surface the disabled-execution result in the existing UI.
  // Never return invented baby names and never fall back to Gemini.
  throw StateError('LOCAL TEST: $status - $message');
}
