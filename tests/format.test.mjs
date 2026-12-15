import test from "node:test";
import assert from "node:assert/strict";
import { formatPct, formatDeltaPct } from "../frontend/js/utils/format.js";

test("formatPct: duas casas; vazio vira traço", () => {
  assert.equal(formatPct(68.8667), "68.87%");
  assert.equal(formatPct(0), "0.00%");
  assert.equal(formatPct(null), "—");
  assert.equal(formatPct(undefined), "—");
  assert.equal(formatPct(NaN), "—");
});

test("formatDeltaPct: sinal explícito", () => {
  assert.equal(formatDeltaPct(1.234), "+1.23 p.p.");
  assert.equal(formatDeltaPct(-0.5), "-0.50 p.p.");
  assert.equal(formatDeltaPct(0), "0.00 p.p.");
  assert.equal(formatDeltaPct(null), "—");
});
