import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:arabi_malayalam_studio/engine/arabi_malayalam_engine.dart';
import 'package:arabi_malayalam_studio/engine/handwriting_classifier.dart';
import 'package:arabi_malayalam_studio/engine/manglish_engine.dart';
import 'package:arabi_malayalam_studio/engine/suggestion_engine.dart';

void main() {
  test('Manglish and Malayalam to Arabi-Malayalam conversion fixes', () {
    expect(ManglishEngine.toMalayalam('ambalam'), 'അമ്പലം');
    expect(ManglishEngine.toMalayalam('sambhavam'), 'സംഭവം');
    expect(ManglishEngine.toMalayalam('nell'), 'നെല്ല്');
    expect(
      ArabiMalayalamEngine.malayalamToArabi('എന്ത്'),
      isNot(contains('\u0D4D')),
    );
    expect(
      ArabiMalayalamEngine.malayalamToArabi('൧൨൩', arabicDigits: true),
      '١٢٣',
    );
  });

  test('Strict live suggestions match active input without unrelated padding', () {
    final afterSalam = SuggestionEngine.getSuggestions(
      arabiText: 'اَس\u0651\u064Eلَامُ ',
      manglishText: 'assalamu ',
      activeTab: 0,
    );
    expect(afterSalam.any((s) => s.manglish == 'alaikum'), isTrue);

    final prefixMatches = SuggestionEngine.getSuggestions(
      arabiText: 'پُسْتَ',
      manglishText: 'pust',
      activeTab: 0,
    );
    expect(prefixMatches.any((s) => s.isLiveWord), isTrue);
    expect(prefixMatches.any((s) => s.manglish == 'pusthakam'), isTrue);
    expect(prefixMatches.any((s) => s.manglish == 'assalamu'), isFalse);

    final unmatched = SuggestionEngine.getSuggestions(
      arabiText: 'زْ',
      manglishText: 'qqq',
      activeTab: 0,
    );
    expect(unmatched.where((s) => !s.isLiveWord), isEmpty);

    final trailingUnmapped = SuggestionEngine.getSuggestions(
      arabiText: 'قْقْقْ ',
      manglishText: 'qqq ',
      activeTab: 0,
    );
    expect(trailingUnmapped, isEmpty);
  });

  test('HandwritingWordRecognizer clusters multiple RTL glyphs into a word', () {
    // Right glyph (around x=220): vertical bar -> 'ا' / 'ل'
    final rightStroke = Stroke(
      Colors.black,
      4.0,
      const [Offset(220, 40), Offset(220, 120)],
      isDot: false,
    );
    // Left glyph (around x=80): wide stroke + 1 dot below -> 'ب'
    final leftStroke = Stroke(
      Colors.black,
      4.0,
      const [Offset(110, 80), Offset(60, 90), Offset(40, 80)],
      isDot: false,
    );
    final leftDot = Stroke(
      Colors.black,
      4.0,
      const [Offset(75, 115), Offset(76, 116)],
      isDot: true,
    );

    final res = HandwritingWordRecognizer.recognizeWord([
      rightStroke,
      leftStroke,
      leftDot,
    ]);
    expect(res.glyphCount, 2);
    expect(res.primaryWord.length, greaterThanOrEqualTo(2));
    expect(res.candidates.any((c) => c.isWord), isTrue);
  });
}
