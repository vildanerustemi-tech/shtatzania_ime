import 'dart:convert';

class PremiumAiMedia {
  static Map<String, dynamic> prepare(List<int> bytes) {
    if (bytes.isEmpty || bytes.length > 4 * 1024 * 1024) {
      throw ArgumentError('Choose a file up to 4 MiB.');
    }

    String mime;

    if (bytes.length >= 3 &&
        bytes[0] == 0xff && bytes[1] == 0xd8 && bytes[2] == 0xff) {
      mime = 'image/jpeg';
    } else if (bytes.length >= 8 &&
        bytes.take(8).join(',') == '137,80,78,71,13,10,26,10') {
      mime = 'image/png';
    } else if (bytes.length >= 12 &&
        String.fromCharCodes(bytes.sublist(0, 4)) == 'RIFF' &&
        String.fromCharCodes(bytes.sublist(8, 12)) == 'WEBP') {
      mime = 'image/webp';
    } else if (bytes.length >= 5 &&
        String.fromCharCodes(bytes.sublist(0, 5)) == '%PDF-') {
      mime = 'application/pdf';
    } else {
      throw ArgumentError('Unsupported file. Use JPEG, PNG, WebP or PDF.');
    }

    return {
      'mimeType': mime,
      'data': base64Encode(bytes),
    };
  }
}
