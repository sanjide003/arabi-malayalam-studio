import 'package:flutter_test/flutter_test.dart';
import 'package:arabi_malayalam_studio/engine/arabi_malayalam_engine.dart';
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
    final suggestions = SuggestionEngine.getSuggestions(
      arabiText: 'اَس\u0651\u064Eلَامُ ',
      manglishText: 'assalamu ',
      activeTab: 0,
    );
    expect(suggestions.any((s) => s.manglish == 'alaikum'), isTrue);
  });
}
