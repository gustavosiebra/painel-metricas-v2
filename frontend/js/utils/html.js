// Escape de HTML único do painel (auditoria 16/12/2026, C2/S8).
//
// Escapa & < > " ' — as aspas importam porque vários templates colocam o valor
// dentro de atributos (data-edit-nome="${escapeHtml(...)}"): a versão antiga, feita
// com textContent/innerHTML, NÃO escapava aspas e deixava um nome com " fechar o
// atributo e injetar outro (XSS). null e undefined viram texto vazio.
const MAPA = { "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" };

export function escapeHtml(valor) {
  return String(valor ?? "").replace(/[&<>"']/g, (c) => MAPA[c]);
}
