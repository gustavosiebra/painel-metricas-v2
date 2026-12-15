import test from "node:test";
import assert from "node:assert/strict";
import { calcularCobertura, totalCobertura } from "../frontend/js/utils/cobertura.js";

const item = (pos, n, extra = {}) => ({ a: `item ${pos}`, it: `${pos}`, n, pos, ...extra });
const secoes = [
  { tipo: "e", grupos: [{ nome: "g1", itens: [item(1, 10), item(2, 5), item(3, 5), item(4, 0)] }] },
  { tipo: "g", grupos: [{ nome: "g2", itens: [item(10, 4), item(11, 6), { a: "sem classificação", it: "-", n: 3, pos: null }] }] },
];

test("conta por itens: já pratiquei (q>=1) e prática boa (q>=30)", () => {
  const porTopico = new Map([
    [1, { q: 120, qa: 100, ac: 70 }], // prática boa
    [2, { q: 29, qa: 29, ac: 20 }],   // praticado, não chega a 30
    [3, { q: 0, qa: 0, ac: 0 }],      // vinculado sem questões
    // 4: sem vínculo
    [10, { q: 30, qa: 30, ac: 20 }],  // exatamente 30 = prática boa
  ]);
  const cob = calcularCobertura(secoes, porTopico);
  assert.deepEqual(cob.e, { N: 4, t: 2, a: 1, W: 20, Wt: 15, Wa: 10, semVinc: 1, semPeso: 1 });
  // g: item sem pos e sem lvl não é item do edital; 11 não tem vínculo
  assert.deepEqual(cob.g, { N: 2, t: 1, a: 1, W: 10, Wt: 4, Wa: 4, semVinc: 1, semPeso: 0 });
  assert.deepEqual(totalCobertura(cob), { N: 6, t: 3, a: 2, semVinc: 2, semPeso: 1 });
});

test("volume (q) conta caderno_erros; o item só com revisão de erros já aparece como praticado", () => {
  const cob = calcularCobertura(
    [{ tipo: "e", grupos: [{ nome: "g", itens: [item(1, 1)] }] }],
    new Map([[1, { q: 12, qa: 0, ac: 0 }]])
  );
  assert.equal(cob.e.t, 1);
});

test("nível fixo (lvl) substitui a medição e conta como vinculado", () => {
  const cob = calcularCobertura(
    [{ tipo: "e", grupos: [{ nome: "g", itens: [{ a: "x", it: "1", n: 2, pos: null, lvl: { q: 40, ac: 30 } }] }] }],
    new Map()
  );
  assert.equal(cob.e.N, 1);
  assert.equal(cob.e.a, 1);
  assert.equal(cob.e.semVinc, 0);
});

test("config vazia não quebra", () => {
  const cob = calcularCobertura([], new Map());
  assert.equal(cob.e.N + cob.g.N, 0);
});
