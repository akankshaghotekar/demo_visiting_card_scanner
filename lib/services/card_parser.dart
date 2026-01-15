import '../models/visiting_card_model.dart';

class CardParser {
  static VisitingCardModel parse(String text) {
    return VisitingCardModel(
      email: _email(text),
      phone: _phone(text),
      website: _website(text),
      name: _name(text),
      // company: _company(text),
    );
  }

  static String? _email(String text) {
    final reg = RegExp(r'[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}');
    return reg.firstMatch(text)?.group(0);
  }

  static String? _phone(String text) {
    final cleaned = text.replaceAll(RegExp(r'[^\d+]'), '');
    final reg = RegExp(r'(\+91)?[6-9]\d{9}');
    return reg.firstMatch(cleaned)?.group(0);
  }

  static String? _website(String text) {
    final reg = RegExp(
      r'((https?:\/\/)?(www\.)?[a-zA-Z0-9-]+\s*(\.|dot)?\s*(com|in|org|net))',
      caseSensitive: false,
    );

    final match = reg.firstMatch(text);
    if (match == null) return null;

    String site = match.group(0)!;

    // Clean spaces and "dot"
    site = site
        .replaceAll(RegExp(r'\s+'), '')
        .replaceAll(RegExp(r'dot', caseSensitive: false), '.');

    return site;
  }

  static String? _name(String text) {
    final lines = text.split('\n');

    for (var line in lines) {
      line = line.trim();

      if (line.isEmpty) continue;

      // Ignore emails, phone, website lines
      if (line.contains('@') ||
          line.contains('www') ||
          RegExp(r'\d').hasMatch(line)) {
        continue;
      }

      // Name usually 2–4 words
      final words = line.split(' ');
      if (words.length >= 2 && words.length <= 4) {
        if (RegExp(r'^[A-Za-z .]+$').hasMatch(line)) {
          return line;
        }
      }
    }
    return null;
  }

  // static String? _company(String text) {
  //   final lines = text.split('\n');

  //   for (var line in lines) {
  //     final lower = line.toLowerCase();

  //     if (lower.contains('pvt') ||
  //         lower.contains('ltd') ||
  //         lower.contains('private') ||
  //         lower.contains('limited') ||
  //         lower.contains('technologies') ||
  //         lower.contains('solutions') ||
  //         lower.contains('services') ||
  //         lower.contains('consulting')) {
  //       return line.trim();
  //     }
  //   }

  //   // Fallback: take the LONGEST uppercase line
  //   String? fallback;
  //   int maxLen = 0;

  //   for (var line in lines) {
  //     if (line == line.toUpperCase() && line.length > maxLen) {
  //       fallback = line.trim();
  //       maxLen = line.length;
  //     }
  //   }

  //   return fallback;
  // }
}
