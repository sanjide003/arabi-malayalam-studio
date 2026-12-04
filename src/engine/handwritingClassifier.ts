import { stripDiacritics } from './arabiMalayalamEngine';
import { LEXICON } from './suggestionEngine';

export interface Point {
  x: number;
  y: number;
}

export interface Stroke {
  color: string;
  size: number;
  points: Point[];
  isDot: boolean;
}

export interface HandwritingCandidate {
  arabi: string;
  hint: string;
  isWord?: boolean;
}

export interface WordRecognitionResult {
  primaryWord: string;
  glyphCount: number;
  candidates: HandwritingCandidate[];
}

interface GlyphCluster {
  strokes: Stroke[];
  dots: Stroke[];
  minX: number;
  maxX: number;
  minY: number;
  maxY: number;
  centerX: number;
  midY: number;
}

function getBounds(pts: Point[]) {
  let minX = Infinity;
  let maxX = -Infinity;
  let minY = Infinity;
  let maxY = -Infinity;
  for (const p of pts) {
    if (p.x < minX) minX = p.x;
    if (p.x > maxX) maxX = p.x;
    if (p.y < minY) minY = p.y;
    if (p.y > maxY) maxY = p.y;
  }
  return {
    minX,
    maxX,
    minY,
    maxY,
    w: Math.max(maxX - minX, 1),
    h: Math.max(maxY - minY, 1),
    centerX: (minX + maxX) / 2,
    midY: (minY + maxY) / 2,
  };
}

function classifyCluster(cluster: GlyphCluster): HandwritingCandidate[] {
  const dots = cluster.dots;
  const bodies = cluster.strokes;
  const source = bodies.length > 0 ? bodies : dots;
  const allPts = source.flatMap((s) => s.points);
  if (allPts.length === 0) return [];

  const { w, h, midY } = getBounds(allPts);
  const ratio = w / h;

  let dotsAbove = 0;
  let dotsBelow = 0;
  for (const d of dots) {
    if (d.points[0].y < midY) {
      dotsAbove++;
    } else {
      dotsBelow++;
    }
  }

  const dotCount = dots.length;

  if (dotCount >= 3 && dotsBelow >= 3 && dotsAbove >= 1) {
    return [
      { arabi: 'ڿ', hint: 'nja' },
      { arabi: 'چ', hint: 'cha' },
      { arabi: 'پ', hint: 'pa' },
      { arabi: 'ۺ', hint: 'Sha' },
    ];
  }
  if (dotCount >= 3 && dotsBelow >= 2) {
    return [
      { arabi: 'پ', hint: 'pa' },
      { arabi: 'چ', hint: 'cha' },
      { arabi: 'ڿ', hint: 'nja' },
      { arabi: 'پھ', hint: 'pha' },
    ];
  }
  if (dotCount >= 3 && dotsAbove >= 2) {
    return [
      { arabi: 'ش', hint: 'sha' },
      { arabi: 'ژ', hint: 'zha' },
      { arabi: 'ۺ', hint: 'Sha' },
      { arabi: 'ث', hint: 'th' },
    ];
  }
  if (dotCount === 2 && dotsAbove >= 1) {
    return [
      { arabi: 'ت', hint: 'tha' },
      { arabi: 'ڗ', hint: 'Da' },
      { arabi: 'ق', hint: 'qa' },
      { arabi: 'تھ', hint: 'thha' },
    ];
  }
  if (dotCount === 2 && dotsBelow >= 1) {
    return [
      { arabi: 'ي', hint: 'ya' },
      { arabi: 'پ', hint: 'pa' },
      { arabi: 'ب', hint: 'ba' },
    ];
  }
  if (dotCount === 1 && dotsBelow === 1) {
    return [
      { arabi: 'ب', hint: 'ba' },
      { arabi: 'ڊ', hint: 'Ta' },
      { arabi: 'ڔ', hint: 'ra' },
      { arabi: 'ڹ', hint: 'Na' },
      { arabi: 'ج', hint: 'ja' },
    ];
  }
  if (dotCount === 1 && dotsAbove === 1) {
    return [
      { arabi: 'ن', hint: 'na' },
      { arabi: 'ض', hint: 'La' },
      { arabi: 'غ', hint: 'nga' },
      { arabi: 'ف', hint: 'fa' },
      { arabi: 'ز', hint: 'za' },
    ];
  }
  if (bodies.length === 1 && ratio < 0.45) {
    return [
      { arabi: 'ا', hint: 'aa' },
      { arabi: 'ل', hint: 'la' },
      { arabi: 'ڔ', hint: 'ra' },
      { arabi: 'ر', hint: 'Ra' },
    ];
  }
  if (bodies.length === 1 && ratio > 1.75) {
    return [
      { arabi: 'س', hint: 'sa' },
      { arabi: 'ب', hint: 'ba' },
      { arabi: 'ت', hint: 'tha' },
      { arabi: 'ک', hint: 'ka' },
      { arabi: 'د', hint: 'da' },
    ];
  }
  if (bodies.length >= 2) {
    return [
      { arabi: 'ک', hint: 'ka' },
      { arabi: 'گ', hint: 'ga' },
      { arabi: 'کھ', hint: 'kha' },
      { arabi: 'گھ', hint: 'gha' },
      { arabi: 'بھ', hint: 'bha' },
    ];
  }

  const first = source[0].points[0];
  const lastPts = source[source.length - 1].points;
  const last = lastPts[lastPts.length - 1];
  const dist = Math.hypot(last.x - first.x, last.y - first.y);
  const isClosed = dist < Math.max(w, h) * 0.38;

  if (isClosed) {
    return [
      { arabi: 'م', hint: 'ma' },
      { arabi: 'و', hint: 'va' },
      { arabi: 'ه', hint: 'ha' },
      { arabi: 'د', hint: 'da' },
    ];
  }

  return [
    { arabi: 'د', hint: 'da' },
    { arabi: 'ر', hint: 'Ra' },
    { arabi: 'ک', hint: 'ka' },
    { arabi: 'ل', hint: 'la' },
    { arabi: 'س', hint: 'sa' },
    { arabi: 'ح', hint: 'ha' },
  ];
}

function scoreLexiconWordMatches(
  glyphCandidates: HandwritingCandidate[][],
): HandwritingCandidate[] {
  const glyphCount = glyphCandidates.length;
  if (glyphCount < 2) return [];

  const optionSets = glyphCandidates.map(
    (cands) => new Set(cands.map((c) => c.arabi)),
  );
  const scored: Array<{ arabi: string; hint: string; score: number }> = [];

  for (const [mg, , ar] of LEXICON) {
    const base = stripDiacritics(ar).replace(/\s+/g, '');
    if (!base) continue;
    const lenDiff = Math.abs(base.length - glyphCount);
    if (lenDiff > 2) continue;

    let matchScore = 0;
    const minLen = Math.min(base.length, glyphCount);
    for (let idx = 0; idx < minLen; idx++) {
      if (optionSets[idx].has(base[idx])) {
        matchScore += glyphCandidates[idx][0].arabi === base[idx] ? 3 : 2;
      }
    }

    if (matchScore >= Math.max(2, minLen)) {
      scored.push({
        arabi: ar,
        hint: mg,
        score: matchScore - lenDiff,
      });
    }
  }

  scored.sort((a, b) => b.score - a.score);
  return scored
    .slice(0, 3)
    .map(({ arabi, hint }) => ({ arabi, hint, isWord: true }));
}

export function recognizeHandwritingWord(
  strokes: Stroke[],
): WordRecognitionResult {
  if (strokes.length === 0) {
    return { primaryWord: '', glyphCount: 0, candidates: [] };
  }

  const dots = strokes.filter((s) => s.isDot);
  const bodyStrokes = strokes.filter((s) => !s.isDot);

  if (bodyStrokes.length === 0) {
    const singleCluster: GlyphCluster = {
      strokes: [],
      dots,
      ...getBounds(dots.flatMap((d) => d.points)),
    };
    const cands = classifyCluster(singleCluster);
    return {
      primaryWord: cands[0]?.arabi ?? '',
      glyphCount: 1,
      candidates: cands,
    };
  }

  // Group body strokes into horizontal glyph clusters
  const items = bodyStrokes.map((s) => ({
    stroke: s,
    bounds: getBounds(s.points),
  }));

  // Sort right-to-left by maxX before clustering
  items.sort((a, b) => b.bounds.maxX - a.bounds.maxX);

  const clusters: GlyphCluster[] = [];
  for (const item of items) {
    const b = item.bounds;
    const match = clusters.find((cl) => {
      const overlap = Math.min(cl.maxX, b.maxX) - Math.max(cl.minX, b.minX);
      const minW = Math.min(cl.maxX - cl.minX, b.w);
      const isVerticalBarOverlap = overlap >= Math.max(4, minW * 0.32);
      const isSmallMarkNear = Math.max(b.w, b.h) < 26 && overlap > -8;
      return isVerticalBarOverlap || isSmallMarkNear;
    });

    if (match) {
      match.strokes.push(item.stroke);
      match.minX = Math.min(match.minX, b.minX);
      match.maxX = Math.max(match.maxX, b.maxX);
      match.minY = Math.min(match.minY, b.minY);
      match.maxY = Math.max(match.maxY, b.maxY);
      match.centerX = (match.minX + match.maxX) / 2;
      match.midY = (match.minY + match.maxY) / 2;
    } else {
      clusters.push({
        strokes: [item.stroke],
        dots: [],
        minX: b.minX,
        maxX: b.maxX,
        minY: b.minY,
        maxY: b.maxY,
        centerX: b.centerX,
        midY: b.midY,
      });
    }
  }

  // Sort clusters Right-to-Left for Arabic/Arabi-Malayalam reading order
  clusters.sort((a, b) => b.centerX - a.centerX);

  // Attach each nuqta dot to its horizontally closest glyph cluster
  for (const dot of dots) {
    const dx = dot.points[0].x;
    let bestCluster = clusters[0];
    let bestDist = Infinity;

    for (const cl of clusters) {
      const inside = dx >= cl.minX - 16 && dx <= cl.maxX + 16;
      const dist = inside ? Math.abs(dx - cl.centerX) * 0.25 : Math.abs(dx - cl.centerX);
      if (dist < bestDist) {
        bestDist = dist;
        bestCluster = cl;
      }
    }

    bestCluster.dots.push(dot);
  }

  const perGlyph = clusters.map((cl) => classifyCluster(cl));

  // Single glyph written: return direct letter choices (with base + fatha options)
  if (perGlyph.length === 1) {
    const cands = perGlyph[0];
    return {
      primaryWord: cands[0]?.arabi ?? '',
      glyphCount: 1,
      candidates: cands,
    };
  }

  // Multi-glyph word written: assemble primary word + alternates + lexicon matches
  const primaryWord = perGlyph.map((c) => c[0]?.arabi ?? '').join('');
  const candidates: HandwritingCandidate[] = [];
  const seen = new Set<string>();

  const pushCand = (c: HandwritingCandidate) => {
    if (!c.arabi || seen.has(c.arabi)) return;
    seen.add(c.arabi);
    candidates.push(c);
  };

  pushCand({
    arabi: primaryWord,
    hint: perGlyph.map((c) => c[0]?.hint ?? '').join(''),
    isWord: true,
  });

  // Lexicon fuzzy matches
  for (const lexMatch of scoreLexiconWordMatches(perGlyph)) {
    pushCand(lexMatch);
  }

  // Generate up to 3 single-glyph swap variants for ambiguous letters
  for (let g = 0; g < perGlyph.length && candidates.length < 7; g++) {
    const alt = perGlyph[g][1];
    if (!alt) continue;
    const altWord = perGlyph
      .map((c, idx) => (idx === g ? alt.arabi : c[0]?.arabi ?? ''))
      .join('');
    const altHint = perGlyph
      .map((c, idx) => (idx === g ? alt.hint : c[0]?.hint ?? ''))
      .join('');
    pushCand({ arabi: altWord, hint: altHint, isWord: true });
  }

  return {
    primaryWord,
    glyphCount: perGlyph.length,
    candidates,
  };
}
