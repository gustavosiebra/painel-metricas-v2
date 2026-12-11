// Exporta uma área da tela como HTML único e autocontido (10/12/2026, pedido do usuário).
// Substitui a imagem PNG: texto e tabelas continuam vetoriais (nítidos em qualquer zoom),
// o arquivo abre em qualquer navegador e imprime em PDF com boa qualidade.
// - CSS: copiado de todas as folhas de estilo da página (inclui <style> inline).
// - Gráficos (<canvas>): viram <img> com o desenho atual, na mesma ordem da tela.
// - Sem scripts: é uma cópia dos números do momento da exportação, não o painel ao vivo.

function coletarCss() {
  let css = "";
  for (const folha of Array.from(document.styleSheets)) {
    try {
      for (const regra of Array.from(folha.cssRules)) css += regra.cssText + "\n";
    } catch {
      /* folha de outra origem: ignorada */
    }
  }
  return css;
}

const esc = (s) => String(s ?? "").replace(/[&<>"']/g, (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" }[c]));

/**
 * @param {Element} alvo        área a exportar (ex.: .app-content)
 * @param {object} opcoes
 * @param {string} opcoes.titulo         <title> e cabeçalho do arquivo
 * @param {string} opcoes.arquivo        nome base do arquivo (sem extensão)
 * @param {string[]} [opcoes.remover]    seletores a remover da cópia (botões, seletores)
 * @param {string[]} [opcoes.mostrar]    seletores a forçar visíveis na cópia
 */
export async function exportarHtml(alvo, { titulo, arquivo, remover = [], mostrar = [] }) {
  // Blocos escondidos (ex.: gráfico de Questões no toggle Horas/Questões) têm canvas com
  // tamanho 0 e saem em branco. Mostra-os de verdade por um instante, deixa o Chart.js
  // redimensionar, captura e restaura. A tela do usuário volta ao que era.
  const reveladas = [];
  for (const sel of mostrar) {
    alvo.querySelectorAll(sel).forEach((el) => {
      if (getComputedStyle(el).display === "none") {
        reveladas.push([el, el.style.display]);
        el.style.display = "block";
      }
    });
  }
  if (reveladas.length) {
    alvo.querySelectorAll("canvas").forEach((cv) => {
      try { window.Chart?.getChart(cv)?.resize(); } catch { /* ignora */ }
    });
    await new Promise((r) => requestAnimationFrame(() => requestAnimationFrame(r)));
  }
  // Gráfico recém-mostrado ainda está animando (barras em crescimento a partir de zero):
  // para a animação e redesenha no estado final antes de capturar.
  alvo.querySelectorAll("canvas").forEach((cv) => {
    try {
      const g = window.Chart?.getChart(cv);
      if (g) { g.stop(); g.update("none"); g.render(); }
    } catch { /* ignora */ }
  });

  const clone = alvo.cloneNode(true);

  // Gráficos: o clone do canvas vem vazio; troca cada um por <img> do canvas vivo correspondente.
  const vivos = Array.from(alvo.querySelectorAll("canvas"));
  const copias = Array.from(clone.querySelectorAll("canvas"));
  copias.forEach((cv, i) => {
    try {
      const img = document.createElement("img");
      img.src = vivos[i].toDataURL("image/png");
      img.style.cssText = "width:100%;height:100%;object-fit:contain;display:block";
      cv.replaceWith(img);
    } catch {
      cv.remove();
    }
  });

  for (const [el, anterior] of reveladas) el.style.display = anterior;
  for (const sel of remover) clone.querySelectorAll(sel).forEach((el) => el.remove());
  for (const sel of mostrar) clone.querySelectorAll(sel).forEach((el) => { el.style.display = "block"; });

  const agora = new Date();
  const dataISO = `${agora.getFullYear()}-${String(agora.getMonth() + 1).padStart(2, "0")}-${String(agora.getDate()).padStart(2, "0")}`;
  const html = `<!doctype html><html lang="pt-BR"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>${esc(titulo)}</title><style>${coletarCss()}
body{margin:0;background:#f5f6f8}.exportado-em{max-width:1100px;margin:0 auto;padding:12px 16px 0;font:12px system-ui,sans-serif;color:#5b6b7b}
@media print{body{background:#fff}}</style></head><body><div class="exportado-em">${esc(titulo)} — exportado em ${esc(agora.toLocaleString("pt-BR"))}</div><div class="app-shell"><div style="flex:1;min-width:0">${clone.outerHTML}</div></div></body></html>`;

  const blob = new Blob([html], { type: "text/html;charset=utf-8" });
  const a = document.createElement("a");
  a.href = URL.createObjectURL(blob);
  a.download = `${arquivo.replace(/[^\w-]+/g, "_")}_${dataISO}.html`;
  document.body.appendChild(a);
  a.click();
  a.remove();
  setTimeout(() => URL.revokeObjectURL(a.href), 1000);
}
