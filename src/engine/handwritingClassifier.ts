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
}

export function classifyHandwritingStrokes(
  strokes: Stroke[],
): HandwritingCandidate[] {
  if (strokes.length === 0) return [];

  const dots = strokes.filter((s) => s.isDot);
  const bodyStrokes = strokes.filter((s) => !s.isDot);
  const source = bodyStrokes.length > 0 ? bodyStrokes : strokes;
  const allPts = source.flatMap((s) => s.points);
  if (allPts.length === 0) return [];

  let minX = Infinity;
  let maxX = -Infinity;
  let minY = Infinity;
  let maxY = -Infinity;
  for (const p of allPts) {
    if (p.x < minX) minX = p.x;
    if (p.x > maxX) maxX = p.x;
    if (p.y < minY) minY = p.y;
    if (p.y > maxY) maxY = p.y;
  }

  const w = Math.max(maxX - minX, 1);
  const h = Math.max(maxY - minY, 1);
  const ratio = w / h;
  const midY = (minY + maxY) / 2;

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
      { arabi: 'ڿَ', hint: 'nja' },
      { arabi: 'چَ', hint: 'cha' },
      { arabi: 'پَ', hint: 'pa' },
      { arabi: 'ۺَ', hint: 'Sha' },
    ];
  }
  if (dotCount >= 3 && dotsBelow >= 2) {
    return [
      { arabi: 'پَ', hint: 'pa' },
      { arabi: 'چَ', hint: 'cha' },
      { arabi: 'ڿَ', hint: 'nja' },
      { arabi: 'پَھ', hint: 'pha' },
    ];
  }
  if (dotCount >= 3 && dotsAbove >= 2) {
    return [
      { arabi: 'شَ', hint: 'sha' },
      { arabi: 'ژَ', hint: 'zha' },
      { arabi: 'ۺَ', hint: 'Sha' },
      { arabi: 'ثَ', hint: 'th' },
    ];
  }
  if (dotCount === 2 && dotsAbove >= 1) {
    return [
      { arabi: 'تَ', hint: 'tha' },
      { arabi: 'ڗَ', hint: 'Da' },
      { arabi: 'قَ', hint: 'qa' },
      { arabi: 'تَھ', hint: 'thha' },
    ];
  }
  if (dotCount === 2 && dotsBelow >= 1) {
    return [
      { arabi: 'يَ', hint: 'ya' },
      { arabi: 'پَ', hint: 'pa' },
      { arabi: 'بَ', hint: 'ba' },
    ];
  }
  if (dotCount === 1 && dotsBelow === 1) {
    return [
      { arabi: 'بَ', hint: 'ba' },
      { arabi: 'ڊَ', hint: 'Ta' },
      { arabi: 'ڔَ', hint: 'ra' },
      { arabi: 'ڹَ', hint: 'Na' },
      { arabi: 'جَ', hint: 'ja' },
    ];
  }
  if (dotCount === 1 && dotsAbove === 1) {
    return [
      { arabi: 'نَ', hint: 'na' },
      { arabi: 'ضَ', hint: 'La' },
      { arabi: 'غَ', hint: 'nga' },
      { arabi: 'فَ', hint: 'fa' },
      { arabi: 'زَ', hint: 'za' },
    ];
  }
  if (bodyStrokes.length === 1 && ratio < 0.45) {
    return [
      { arabi: 'ا', hint: 'aa' },
      { arabi: 'اَ', hint: 'a' },
      { arabi: 'لَ', hint: 'la' },
      { arabi: 'ڔَ', hint: 'ra' },
      { arabi: 'رَ', hint: 'Ra' },
    ];
  }
  if (bodyStrokes.length === 1 && ratio > 1.75) {
    return [
      { arabi: 'سَ', hint: 'sa' },
      { arabi: 'بَ', hint: 'ba' },
      { arabi: 'تَ', hint: 'tha' },
      { arabi: 'کَ', hint: 'ka' },
      { arabi: 'دَ', hint: 'da' },
    ];
  }
  if (bodyStrokes.length >= 2) {
    return [
      { arabi: 'کَ', hint: 'ka' },
      { arabi: 'گَ', hint: 'ga' },
      { arabi: 'کَھ', hint: 'kha' },
      { arabi: 'گَھ', hint: 'gha' },
      { arabi: 'بَھ', hint: 'bha' },
    ];
  }

  const first = source[0].points[0];
  const lastPts = source[source.length - 1].points;
  const last = lastPts[lastPts.length - 1];
  const dist = Math.hypot(last.x - first.x, last.y - first.y);
  const isClosed = dist < Math.max(w, h) * 0.38;

  if (isClosed) {
    return [
      { arabi: 'مَ', hint: 'ma' },
      { arabi: 'وَ', hint: 'va' },
      { arabi: 'هَ', hint: 'ha' },
      { arabi: 'اٗ', hint: 'o' },
      { arabi: 'دَ', hint: 'da' },
    ];
  }

  return [
    { arabi: 'دَ', hint: 'da' },
    { arabi: 'رَ', hint: 'Ra' },
    { arabi: 'کَ', hint: 'ka' },
    { arabi: 'لَ', hint: 'la' },
    { arabi: 'سَ', hint: 'sa' },
    { arabi: 'حَ', hint: 'ha' },
  ];
}
