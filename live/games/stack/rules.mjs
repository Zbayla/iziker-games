// The rules of Stack, with no graphics, so they can be tested alone. Same rules as games/Stack (Swift).
// Positions and widths are in units where the first slab is 1 wide and centred on 0.
const PERFECT = 0.03;
const TRAVEL = 1.25;
const STREAK_FOR_GROWTH = 5;

export const newTower = () => ({ slabs: [{ x: 0, width: 1 }], streak: 0 });
export const top = (tower) => tower.slabs[tower.slabs.length - 1];
export const score = (tower) => tower.slabs.length - 1;

/** Seconds for the moving slab to cross once. Gets quicker as the tower grows. */
export const crossingTime = (points) => Math.max(0.75, 1.7 - points * 0.022);

/** Where the moving slab is, `time` seconds after it appeared. Sides alternate. */
export function movingX(points, time) {
  const phase = (time / crossingTime(points)) % 2;
  const sweep = phase < 1 ? phase : 2 - phase;
  const x = -TRAVEL + sweep * 2 * TRAVEL;
  return points % 2 === 0 ? x : -x;
}

/** Returns { result: 'perfect' | 'trimmed' | 'missed', tower, cut }. */
export function drop(tower, x) {
  const below = top(tower);
  if (Math.abs(x - below.x) <= PERFECT) {
    const streak = tower.streak + 1;
    const grow = streak % STREAK_FOR_GROWTH === 0 ? 0.08 : 0;
    const slab = { x: below.x, width: Math.min(1, below.width + grow) };
    return { result: 'perfect', tower: { slabs: [...tower.slabs, slab], streak } };
  }
  const half = below.width / 2;
  const left = Math.max(x, below.x) - half;
  const right = Math.min(x, below.x) + half;
  if (right <= left) return { result: 'missed', tower: { ...tower, streak: 0 }, cut: { x, width: below.width } };
  const width = right - left;
  const cutWidth = below.width - width;
  const cut = { x: x > below.x ? right + cutWidth / 2 : left - cutWidth / 2, width: cutWidth };
  return { result: 'trimmed', tower: { slabs: [...tower.slabs, { x: (left + right) / 2, width }], streak: 0 }, cut };
}
