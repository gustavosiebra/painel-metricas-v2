import test from "node:test";
import assert from "node:assert/strict";
import { calcularTendencia, ultimosMeses, MIN_N_JANELA } from "../frontend/js/utils/tendencia.js";

const HOJE = new Date(2026, 11, 15); // dezembro/2026

test("ultimosMeses: atravessa a virada de ano", () => {
  assert.deepEqual(ultimosMeses(4, new Date(2027, 0, 10)), ["2026-10", "2026-11", "2026-12", "2027-01"]);
});

test("insuficiente: janela com menos de 30 questões", () => {
  const r = calcularTendencia(
    [
      { mes: "2026-12-01", questoes_total: 20, acertos_total: 18 },
      { mes: "2026-09-01", questoes_total: 100, acertos_total: 50 },
    ],
    HOJE
  );
  assert.equal(r.direcao, "insuficiente");
  assert.equal(r.delta, null);
});

test("alta: salto grande com amostra grande", () => {
  const r = calcularTendencia(
    [
      { mes: "2026-10-01", questoes_total: 100, acertos_total: 50 },
      { mes: "2026-11-01", questoes_total: 100, acertos_total: 70 },
      { mes: "2026-12-01", questoes_total: 100, acertos_total: 70 },
    ],
    HOJE
  );
  // recente (nov+dez) = 140/200 = 70%; anterior (set+out) = 50/100 = 50%
  assert.equal(r.recente.pct, 70);
  assert.equal(r.anterior.pct, 50);
  assert.equal(r.direcao, "alta");
});

test("queda: sentido oposto", () => {
  const r = calcularTendencia(
    [
      { mes: "2026-09-01", questoes_total: 100, acertos_total: 80 },
      { mes: "2026-12-01", questoes_total: 100, acertos_total: 55 },
    ],
    HOJE
  );
  assert.equal(r.direcao, "queda");
});

test("estável: diferença de 10 p.p. com poucas questões não é distinguível de ruído", () => {
  const r = calcularTendencia(
    [
      { mes: "2026-10-01", questoes_total: MIN_N_JANELA, acertos_total: 15 },
      { mes: "2026-12-01", questoes_total: MIN_N_JANELA, acertos_total: 18 },
    ],
    HOJE
  );
  assert.ok(Math.abs(r.delta - 10) < 1e-9);
  assert.equal(r.direcao, "estavel");
});

test("soma acertos e questões, não média de percentuais", () => {
  const r = calcularTendencia(
    [
      { mes: "2026-11-01", questoes_total: 10, acertos_total: 10 },
      { mes: "2026-12-01", questoes_total: 90, acertos_total: 45 },
      { mes: "2026-09-01", questoes_total: 100, acertos_total: 50 },
    ],
    HOJE
  );
  assert.equal(r.recente.pct, 55); // 55/100, e não (100% + 50%) / 2
});
