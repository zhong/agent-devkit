export type DivResult =
  | { readonly ok: true; readonly value: number }
  | { readonly ok: false; readonly error: "division_by_zero" };

export function safeDiv(numerator: number, denominator: number): DivResult {
  if (denominator === 0) {
    return { ok: false, error: "division_by_zero" };
  }
  return { ok: true, value: numerator / denominator };
}
