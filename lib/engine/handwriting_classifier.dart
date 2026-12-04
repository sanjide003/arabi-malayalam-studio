import 'dart:math';
import 'dart:ui';
import 'arabi_malayalam_engine.dart';
import 'suggestion_engine.dart';

class Stroke {
  final Color color;
  final double width;
  final List<Offset> points;
  bool isDot;

  Stroke(this.color, this.width, this.points, {this.isDot = true});
}

class HandwritingCandidate {
  final String arabi;
  final String hint;
  final bool isWord;

  const HandwritingCandidate({
    required this.arabi,
    required this.hint,
    this.isWord = false,
  });
}

class WordRecognitionResult {
  final String primaryWord;
  final int glyphCount;
  final List<HandwritingCandidate> candidates;

  const WordRecognitionResult({
    required this.primaryWord,
    required this.glyphCount,
    required this.candidates,
  });
}

class _Bounds {
  final double minX;
  final double maxX;
  final double minY;
  final double maxY;
  final double w;
  final double h;
  final double centerX;
  final double midY;

  const _Bounds({
    required this.minX,
    required this.maxX,
    required this.minY,
    required this.maxY,
    required this.w,
    required this.h,
    required this.centerX,
    required this.midY,
  });
}

class _GlyphCluster {
  final List<Stroke> strokes;
  final List<Stroke> dots;
  double minX;
  double maxX;
  double minY;
  double maxY;
  double centerX;
  double midY;

  _GlyphCluster({
    required this.strokes,
    required this.dots,
    required this.minX,
    required this.maxX,
    required this.minY,
    required this.maxY,
    required this.centerX,
    required this.midY,
  });
}

class HandwritingWordRecognizer {
  static _Bounds _getBounds(Iterable<Offset> pts) {
    double minX = double.infinity;
    double maxX = -double.infinity;
    double minY = double.infinity;
    double maxY = -double.infinity;
    for (final p in pts) {
      if (p.dx < minX) minX = p.dx;
      if (p.dx > maxX) maxX = p.dx;
      if (p.dy < minY) minY = p.dy;
      if (p.dy > maxY) maxY = p.dy;
    }
    return _Bounds(
      minX: minX,
      maxX: maxX,
      minY: minY,
      maxY: maxY,
      w: max(maxX - minX, 1.0),
      h: max(maxY - minY, 1.0),
      centerX: (minX + maxX) / 2.0,
      midY: (minY + maxY) / 2.0,
    );
  }

  static List<HandwritingCandidate> _classifyCluster(_GlyphCluster cluster) {
    final dots = cluster.dots;
    final bodies = cluster.strokes;
    final source = bodies.isNotEmpty ? bodies : dots;
    final allPts = source.expand((s) => s.points).toList();
    if (allPts.isEmpty) return const [];

    final b = _getBounds(allPts);
    final ratio = b.w / b.h;

    int dotsAbove = 0;
    int dotsBelow = 0;
    for (final d in dots) {
      if (d.points.first.dy < b.midY) {
        dotsAbove++;
      } else {
        dotsBelow++;
      }
    }

    final dotCount = dots.length;

    if (dotCount >= 3 && dotsBelow >= 3 && dotsAbove >= 1) {
      return const [
        HandwritingCandidate(arabi: 'ڿ', hint: 'nja'),
        HandwritingCandidate(arabi: 'چ', hint: 'cha'),
        HandwritingCandidate(arabi: 'پ', hint: 'pa'),
        HandwritingCandidate(arabi: 'ۺ', hint: 'Sha'),
      ];
    } else if (dotCount >= 3 && dotsBelow >= 2) {
      return const [
        HandwritingCandidate(arabi: 'پ', hint: 'pa'),
        HandwritingCandidate(arabi: 'چ', hint: 'cha'),
        HandwritingCandidate(arabi: 'ڿ', hint: 'nja'),
        HandwritingCandidate(arabi: 'پھ', hint: 'pha'),
      ];
    } else if (dotCount >= 3 && dotsAbove >= 2) {
      return const [
        HandwritingCandidate(arabi: 'ش', hint: 'sha'),
        HandwritingCandidate(arabi: 'ژ', hint: 'zha'),
        HandwritingCandidate(arabi: 'ۺ', hint: 'Sha'),
        HandwritingCandidate(arabi: 'ث', hint: 'th'),
      ];
    } else if (dotCount == 2 && dotsAbove >= 1) {
      return const [
        HandwritingCandidate(arabi: 'ت', hint: 'tha'),
        HandwritingCandidate(arabi: 'ڗ', hint: 'Da'),
        HandwritingCandidate(arabi: 'ق', hint: 'qa'),
        HandwritingCandidate(arabi: 'تھ', hint: 'thha'),
      ];
    } else if (dotCount == 2 && dotsBelow >= 1) {
      return const [
        HandwritingCandidate(arabi: 'ي', hint: 'ya'),
        HandwritingCandidate(arabi: 'پ', hint: 'pa'),
        HandwritingCandidate(arabi: 'ب', hint: 'ba'),
      ];
    } else if (dotCount == 1 && dotsBelow == 1) {
      return const [
        HandwritingCandidate(arabi: 'ب', hint: 'ba'),
        HandwritingCandidate(arabi: 'ڊ', hint: 'Ta'),
        HandwritingCandidate(arabi: 'ڔ', hint: 'ra'),
        HandwritingCandidate(arabi: 'ڹ', hint: 'Na'),
        HandwritingCandidate(arabi: 'ج', hint: 'ja'),
      ];
    } else if (dotCount == 1 && dotsAbove == 1) {
      return const [
        HandwritingCandidate(arabi: 'ن', hint: 'na'),
        HandwritingCandidate(arabi: 'ض', hint: 'La'),
        HandwritingCandidate(arabi: 'غ', hint: 'nga'),
        HandwritingCandidate(arabi: 'ف', hint: 'fa'),
        HandwritingCandidate(arabi: 'ز', hint: 'za'),
      ];
    } else if (bodies.length == 1 && ratio < 0.45) {
      return const [
        HandwritingCandidate(arabi: 'ا', hint: 'aa'),
        HandwritingCandidate(arabi: 'ل', hint: 'la'),
        HandwritingCandidate(arabi: 'ڔ', hint: 'ra'),
        HandwritingCandidate(arabi: 'ر', hint: 'Ra'),
      ];
    } else if (bodies.length == 1 && ratio > 1.75) {
      return const [
        HandwritingCandidate(arabi: 'س', hint: 'sa'),
        HandwritingCandidate(arabi: 'ب', hint: 'ba'),
        HandwritingCandidate(arabi: 'ت', hint: 'tha'),
        HandwritingCandidate(arabi: 'ک', hint: 'ka'),
        HandwritingCandidate(arabi: 'د', hint: 'da'),
      ];
    } else if (bodies.length >= 2) {
      return const [
        HandwritingCandidate(arabi: 'ک', hint: 'ka'),
        HandwritingCandidate(arabi: 'گ', hint: 'ga'),
        HandwritingCandidate(arabi: 'کھ', hint: 'kha'),
        HandwritingCandidate(arabi: 'گھ', hint: 'gha'),
        HandwritingCandidate(arabi: 'بھ', hint: 'bha'),
      ];
    }

    final first = source.first.points.first;
    final last = source.last.points.last;
    final isClosed = (last - first).distance < max(b.w, b.h) * 0.38;

    if (isClosed) {
      return const [
        HandwritingCandidate(arabi: 'م', hint: 'ma'),
        HandwritingCandidate(arabi: 'و', hint: 'va'),
        HandwritingCandidate(arabi: 'ه', hint: 'ha'),
        HandwritingCandidate(arabi: 'د', hint: 'da'),
      ];
    }

    return const [
      HandwritingCandidate(arabi: 'د', hint: 'da'),
      HandwritingCandidate(arabi: 'ر', hint: 'Ra'),
      HandwritingCandidate(arabi: 'ک', hint: 'ka'),
      HandwritingCandidate(arabi: 'ل', hint: 'la'),
      HandwritingCandidate(arabi: 'س', hint: 'sa'),
      HandwritingCandidate(arabi: 'ح', hint: 'ha'),
    ];
  }

  static List<HandwritingCandidate> _scoreLexiconMatches(
    List<List<HandwritingCandidate>> glyphCandidates,
  ) {
    final glyphCount = glyphCandidates.length;
    if (glyphCount < 2) return const [];

    final optionSets = glyphCandidates
        .map((list) => list.map((c) => c.arabi).toSet())
        .toList();
    final List<(String, String, int)> scored = [];

    for (final entry in SuggestionEngine.lexicon) {
      final base =
          SuggestionEngine.stripDiacritics(entry.$3).replaceAll(RegExp(r'\s+'), '');
      if (base.isEmpty) continue;
      final lenDiff = (base.length - glyphCount).abs();
      if (lenDiff > 2) continue;

      int matchScore = 0;
      final minLen = min(base.length, glyphCount);
      for (int idx = 0; idx < minLen; idx++) {
        if (optionSets[idx].contains(base[idx])) {
          matchScore += glyphCandidates[idx].first.arabi == base[idx] ? 3 : 2;
        }
      }

      if (matchScore >= max(2, minLen)) {
        scored.add((entry.$3, entry.$1, matchScore - lenDiff));
      }
    }

    scored.sort((a, b) => b.$3.compareTo(a.$3));
    return scored
        .take(3)
        .map((e) => HandwritingCandidate(arabi: e.$1, hint: e.$2, isWord: true))
        .toList();
  }

  static WordRecognitionResult recognizeWord(List<Stroke> strokes) {
    if (strokes.isEmpty) {
      return const WordRecognitionResult(
        primaryWord: '',
        glyphCount: 0,
        candidates: [],
      );
    }

    final dots = strokes.where((s) => s.isDot).toList();
    final bodyStrokes = strokes.where((s) => !s.isDot).toList();

    if (bodyStrokes.isEmpty) {
      final b = _getBounds(dots.expand((d) => d.points));
      final cl = _GlyphCluster(
        strokes: [],
        dots: dots,
        minX: b.minX,
        maxX: b.maxX,
        minY: b.minY,
        maxY: b.maxY,
        centerX: b.centerX,
        midY: b.midY,
      );
      final cands = _classifyCluster(cl);
      return WordRecognitionResult(
        primaryWord: cands.isNotEmpty ? cands.first.arabi : '',
        glyphCount: 1,
        candidates: cands,
      );
    }

    final items = bodyStrokes.map((s) => (s, _getBounds(s.points))).toList();
    items.sort((a, b) => b.$2.maxX.compareTo(a.$2.maxX));

    final List<_GlyphCluster> clusters = [];
    for (final (stroke, b) in items) {
      _GlyphCluster? match;
      for (final cl in clusters) {
        final overlap = min(cl.maxX, b.maxX) - max(cl.minX, b.minX);
        final minW = min(cl.maxX - cl.minX, b.w);
        final isVerticalBarOverlap = overlap >= max(4.0, minW * 0.32);
        final isSmallMarkNear = max(b.w, b.h) < 26.0 && overlap > -8.0;
        if (isVerticalBarOverlap || isSmallMarkNear) {
          match = cl;
          break;
        }
      }

      if (match != null) {
        match.strokes.add(stroke);
        match.minX = min(match.minX, b.minX);
        match.maxX = max(match.maxX, b.maxX);
        match.minY = min(match.minY, b.minY);
        match.maxY = max(match.maxY, b.maxY);
        match.centerX = (match.minX + match.maxX) / 2.0;
        match.midY = (match.minY + match.maxY) / 2.0;
      } else {
        clusters.add(_GlyphCluster(
          strokes: [stroke],
          dots: [],
          minX: b.minX,
          maxX: b.maxX,
          minY: b.minY,
          maxY: b.maxY,
          centerX: b.centerX,
          midY: b.midY,
        ));
      }
    }

    clusters.sort((a, b) => b.centerX.compareTo(a.centerX));

    for (final dot in dots) {
      final dx = dot.points.first.dx;
      _GlyphCluster bestCluster = clusters.first;
      double bestDist = double.infinity;

      for (final cl in clusters) {
        final inside = dx >= cl.minX - 16 && dx <= cl.maxX + 16;
        final dist = inside
            ? (dx - cl.centerX).abs() * 0.25
            : (dx - cl.centerX).abs();
        if (dist < bestDist) {
          bestDist = dist;
          bestCluster = cl;
        }
      }

      bestCluster.dots.add(dot);
    }

    final perGlyph = clusters.map(_classifyCluster).toList();

    if (perGlyph.length == 1) {
      final cands = perGlyph.first;
      return WordRecognitionResult(
        primaryWord: cands.isNotEmpty ? cands.first.arabi : '',
        glyphCount: 1,
        candidates: cands,
      );
    }

    final primaryWord =
        perGlyph.map((c) => c.isNotEmpty ? c.first.arabi : '').join();
    final List<HandwritingCandidate> candidates = [];
    final Set<String> seen = {};

    void pushCand(HandwritingCandidate c) {
      if (c.arabi.isEmpty || seen.contains(c.arabi)) return;
      seen.add(c.arabi);
      candidates.add(c);
    }

    pushCand(HandwritingCandidate(
      arabi: primaryWord,
      hint: perGlyph.map((c) => c.isNotEmpty ? c.first.hint : '').join(),
      isWord: true,
    ));

    for (final lexMatch in _scoreLexiconMatches(perGlyph)) {
      pushCand(lexMatch);
    }

    for (int g = 0; g < perGlyph.length && candidates.length < 7; g++) {
      if (perGlyph[g].length < 2) continue;
      final alt = perGlyph[g][1];
      final altWord = List.generate(
        perGlyph.length,
        (idx) => idx == g
            ? alt.arabi
            : (perGlyph[idx].isNotEmpty ? perGlyph[idx].first.arabi : ''),
      ).join();
      final altHint = List.generate(
        perGlyph.length,
        (idx) => idx == g
            ? alt.hint
            : (perGlyph[idx].isNotEmpty ? perGlyph[idx].first.hint : ''),
      ).join();
      pushCand(HandwritingCandidate(arabi: altWord, hint: altHint, isWord: true));
    }

    return WordRecognitionResult(
      primaryWord: primaryWord,
      glyphCount: perGlyph.length,
      candidates: candidates,
    );
  }
}
