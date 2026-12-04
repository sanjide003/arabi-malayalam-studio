import 'package:flutter_test/flutter_test.dart';
import 'package:arabi_malayalam_studio/engine/arabi_malayalam_engine.dart';
import 'package:arabi_malayalam_studio/engine/manglish_engine.dart';

void main() {
  test('All 14 Malayalam to Arabi-Malayalam unit tests pass', () {
    for (final (ml, expected) in ArabiMalayalamEngine.unitTestCases) {
      expect(ArabiMalayalamEngine.malayalamToArabi(ml), expected, reason: 'Failed for $ml');
    }
  });

  test('Manglish to Arabi-Malayalam pipeline works accurately', () {
    expect(
      ArabiMalayalamEngine.malayalamToArabi(ManglishEngine.toMalayalam('dukkham')),
      'دُهْکَھمْ',
    );
    expect(
      ArabiMalayalamEngine.malayalamToArabi(ManglishEngine.toMalayalam('bhakthi')),
      'بَھکْتِ',
    );
    expect(
      ArabiMalayalamEngine.malayalamToArabi(ManglishEngine.toMalayalam('buddhi')),
      'بُد\u0651\u0650ھ',
    );
  });

  test('Smart keyboard diacritic insertion places Fatha before ھ', () {
    final (updated, _) = ArabiMalayalamEngine.smartInsert('کھ', 2, 2, '\u064E');
    expect(updated, 'کَھ');
  });
}
