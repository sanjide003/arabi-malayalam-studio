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
    expect(
      ArabiMalayalamEngine.malayalamToArabi(
        ManglishEngine.toMalayalam('assalamu alaikum'),
      ),
      '\u0627\u0644\u0633\u0651\u064E\u0644\u064E\u0627\u0645\u064F \u0639\u064E\u0644\u064E\u064A\u0652\u0643\u064F\u0645\u0652',
    );
    expect(
      ArabiMalayalamEngine.malayalamToArabi(
        ManglishEngine.toMalayalam('muhammad'),
      ),
      '\u0645\u064F\u062D\u064E\u0645\u0651\u064E\u062F',
    );
  });

  test('Single harakat replacement prevents stacking vowel marks', () {
    final withFatha = ArabiMalayalamEngine.smartInsert(
      'ب',
      1,
      1,
      ArabiMalayalamEngine.fatha,
    );
    expect(withFatha.$1, '\u0628\u064E');

    final replacedWithKasra = ArabiMalayalamEngine.smartInsert(
      withFatha.$1,
      withFatha.$2,
      withFatha.$2,
      ArabiMalayalamEngine.kasra,
    );
    expect(replacedWithKasra.$1, '\u0628\u0650');

    // Preserves Shadda while replacing harakat
    final shaddaAndDamma = ArabiMalayalamEngine.smartInsert(
      '\u0628\u0651\u064E',
      3,
      3,
      ArabiMalayalamEngine.damma,
    );
    expect(shaddaAndDamma.$1, '\u0628\u0651\u064F');
  });

  test('Strict live suggestions match active input without unrelated padding', () {
    final afterSalam = SuggestionEngine.getSuggestions(
      arabiText: '\u0627\u0644\u0633\u0651\u064E\u0644\u064E\u0627\u0645\u064F ',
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
