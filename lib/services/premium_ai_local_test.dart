import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'premium_ai_local_stub.dart'
    if (dart.library.io) 'premium_ai_local_io.dart' as transport;

/// Opt-in local preflight. It never returns generated content.
class PremiumAiLocalTest {
  static const enabled = bool.fromEnvironment('PREMIUM_AI_LOCAL_TEST') ||
      bool.fromEnvironment('BABY_NAMES_LOCAL_TEST');

  static Future<Never> request({
    required String feature,
    required String operation,
    required String language,
    required Map<String, dynamic> input,
  }) {
    if (!kDebugMode || !enabled) {
      throw StateError('Local AI test requires a debug build and test flag.');
    }
    // Do not silently interpret an unknown locale as free Albanian.
    final languageCode = language.toLowerCase().split(RegExp('[-_]')).first;
    if (languageCode != 'sq' && languageCode != 'en') {
      throw ArgumentError('Local AI test supports only sq and en.');
    }
    return transport.runLocalGatewayProbe({
      'feature': feature,
      'operation': operation,
      'language': languageCode,
      'input': input,
    });
  }

  static Map<String, dynamic> media(List<int> bytes) {
    if (!kDebugMode || !enabled) {
      throw StateError('Local media preparation requires debug test mode.');
    }
    if (bytes.isEmpty || bytes.length > 4 * 1024 * 1024) {
      throw ArgumentError('For local testing, choose a file up to 4 MiB.');
    }
    String mime;
    if (bytes.length >= 3 &&
        bytes[0] == 0xff && bytes[1] == 0xd8 && bytes[2] == 0xff) {
      mime = 'image/jpeg';
    } else if (bytes.length >= 8 &&
        bytes.take(8).join(',') == '137,80,78,71,13,10,26,10') {
      mime = 'image/png';
    } else if (bytes.length >= 12 &&
        ascii.decode(bytes.sublist(0, 4), allowInvalid: true) == 'RIFF' &&
        ascii.decode(bytes.sublist(8, 12), allowInvalid: true) == 'WEBP') {
      mime = 'image/webp';
    } else if (bytes.length >= 5 &&
        ascii.decode(bytes.sublist(0, 5), allowInvalid: true) == '%PDF-') {
      mime = 'application/pdf';
    } else {
      throw ArgumentError('Local test supports JPEG, PNG, WebP or scan PDF.');
    }
    return {'mimeType': mime, 'data': base64Encode(bytes)};
  }
}
