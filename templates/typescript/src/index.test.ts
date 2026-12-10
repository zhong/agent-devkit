import assert from "node:assert/strict";
import test from "node:test";
import { safeDiv } from "./index.ts";

test("safeDiv returns quotient for non-zero denominator", () => {
  assert.deepEqual(safeDiv(42, 6), { ok: true, value: 7 });
});

test("safeDiv rejects zero denominator", () => {
  assert.deepEqual(safeDiv(1, 0), { ok: false, error: "division_by_zero" });
});
