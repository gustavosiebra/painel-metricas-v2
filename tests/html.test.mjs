import test from "node:test";
import assert from "node:assert/strict";
import { escapeHtml } from "../frontend/js/utils/html.js";

test("escapa & < > aspas duplas e simples", () => {
  assert.equal(escapeHtml(`a&b <x> "q" it's`), "a&amp;b &lt;x&gt; &quot;q&quot; it&#39;s");
});

test("nome com aspas não consegue fechar um atributo (auditoria S8/C2)", () => {
  const nome = 'x" onfocus="alert(1)';
  const html = `<input value="${escapeHtml(nome)}">`;
  // dentro do valor não sobra nenhuma aspa dupla crua além das que fecham o atributo
  assert.equal((html.match(/"/g) || []).length, 2);
});

test("null, undefined e números", () => {
  assert.equal(escapeHtml(null), "");
  assert.equal(escapeHtml(undefined), "");
  assert.equal(escapeHtml(0), "0");
  assert.equal(escapeHtml(5.5), "5.5");
});
