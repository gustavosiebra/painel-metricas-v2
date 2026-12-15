import test from "node:test";
import assert from "node:assert/strict";
import { fetchAll } from "../frontend/js/utils/fetchAll.js";

// builder falso: imita .range(de, ate) do supabase-js sobre uma lista em memória
function fabrica(linhas, { falhaNaChamada = -1 } = {}) {
  let chamadas = 0;
  const montar = () => ({
    range: async (de, ate) => {
      chamadas++;
      if (chamadas === falhaNaChamada) return { data: null, error: { message: "falhou" } };
      return { data: linhas.slice(de, ate + 1), error: null };
    },
  });
  return { montar, chamadas: () => chamadas };
}
const lista = (n) => Array.from({ length: n }, (_, id) => ({ id }));

test("junta várias páginas sem repetir nem perder linhas", async () => {
  const f = fabrica(lista(2347));
  const { data, error } = await fetchAll(f.montar);
  assert.equal(error, null);
  assert.equal(data.length, 2347);
  assert.equal(new Set(data.map((x) => x.id)).size, 2347);
  assert.equal(f.chamadas(), 3);
});

test("exatamente 1000 linhas pede uma segunda página (vazia) e termina", async () => {
  const f = fabrica(lista(1000));
  const { data } = await fetchAll(f.montar);
  assert.equal(data.length, 1000);
  assert.equal(f.chamadas(), 2);
});

test("vazio", async () => {
  const f = fabrica([]);
  const { data } = await fetchAll(f.montar);
  assert.deepEqual(data, []);
  assert.equal(f.chamadas(), 1);
});

test("erro numa página devolve { data: null, error } sem dados parciais", async () => {
  const f = fabrica(lista(2500), { falhaNaChamada: 2 });
  const r = await fetchAll(f.montar);
  assert.equal(r.data, null);
  assert.equal(r.error.message, "falhou");
});
