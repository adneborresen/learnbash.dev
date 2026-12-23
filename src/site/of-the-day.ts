/** One item a day, the same for everyone, and each once before any returns. */
export function ofTheDay<T>(items: T[], now = new Date()): T | undefined {
  // Whole days since 1970 on the visitor's own calendar.
  const day = Math.floor(Date.UTC(now.getFullYear(), now.getMonth(), now.getDate()) / 86_400_000);
  // Steps of a size without a common factor visit every item, not in the order of the list.
  const factor = (a: number, b: number): number => (b === 0 ? a : factor(b, a % b));
  let step = Math.max(1, Math.floor(items.length * 0.618));
  while (factor(step, items.length) !== 1) step++;
  return items[(day * step) % items.length];
}
