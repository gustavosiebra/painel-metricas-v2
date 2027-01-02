// Tela "Mapa" (10/12/2026) — Mapa de Estudo ao vivo, por concurso.
//
// Mesma estrutura e visual dos Mapas em HTML (validados em 10/12/2026), mas
// com os números vivos vindos do banco. Duas fontes:
//   - exam_map_config (JSON curado por concurso): textos, edital verticalizado,
//     incidência do TEC, listas "mais cobrado" e "fora do edital", pendências.
//   - banco (vivo): nível no painel por disciplina (v_diagnostico_disciplina),
//     horas, questões da banca (SÓ sessões com a banca como única; multibanca
//     não separa a banca por questão e não entra), dias até a prova.
// Para mudar texto/edital/TEC: atualizar o config (migration), não o código.

import { exportarHtml } from "../utils/exportarHtml.js";
import { renderNavbar, wireNavbar } from "../components/navbar.js";
import { getMapaConcurso, listConcursosAtivos, getConcursoAtivo, setConcursoAtivo, SEM_DISC } from "../services/concursoService.js";
import { navigate } from "../router.js";
import { escapeHtml as esc } from "../utils/html.js";
import { calcularCobertura, totalCobertura } from "../utils/cobertura.js";

const CSS = `
.mapa{color:#1c2733;font-size:14px}
.mapa h1{font-size:22px;margin:0 0 2px}
.mapa h2{font-size:17px;margin:26px 0 6px;border-left:5px solid #1f4e79;padding-left:8px}
.mapa .sub{color:#5b6b7b;margin-bottom:10px}
.mapa .cards{display:grid;grid-template-columns:repeat(auto-fit,minmax(170px,1fr));gap:10px}
.mapa .card{background:#fff;border-radius:8px;padding:10px 12px;border-top:4px solid #1f4e79;box-shadow:0 1px 3px #0001}
.mapa .card .k{font-size:11px;color:#5b6b7b;text-transform:uppercase}
.mapa .card .v{font-size:24px;font-weight:700}
.mapa .card .d{font-size:12px;color:#5b6b7b}
.mapa .card.r{border-top-color:#c0392b}.mapa .card.a{border-top-color:#e0a100}.mapa .card.g{border-top-color:#2e8b57}
.mapa .tw{overflow-x:auto;margin-bottom:8px;-webkit-overflow-scrolling:touch}
.mapa table{border-collapse:collapse;width:100%;background:#fff;box-shadow:0 1px 3px #0001;min-width:560px}
.mapa th{background:#1f4e79;color:#fff;text-align:left;padding:6px 8px;font-size:12px}
.mapa td{padding:5px 8px;border-bottom:1px solid #e6ebf0;vertical-align:middle}
.mapa tr.disc td{background:#e8eef5;border-top:2px solid #1f4e79}
/* 27/12/2026: no computador, colunas de número/barra não quebram linha (antes o % caía embaixo da barra e a linha ficava alta). No celular volta a quebrar. */
@media(min-width:901px){.mapa .nw{white-space:nowrap}}
.mapa .n{text-align:right}.mapa .sm{font-size:11px;color:#5b6b7b}.mapa .it{width:90px}
.mapa .bar{display:inline-block;width:90px;height:10px;background:#e3e8ee;border-radius:5px;vertical-align:middle;overflow:hidden;outline:none}.mapa .bar[data-tip]{cursor:pointer}
.mapa-dica{position:fixed;z-index:9999;transform:translateX(-50%);background:#1c2733;color:#fff;font-size:12px;font-weight:600;padding:4px 9px;border-radius:6px;pointer-events:none;box-shadow:0 2px 6px #0004;white-space:nowrap}
.mapa details.det{margin-top:22px;background:#fff;border-radius:6px;box-shadow:0 1px 3px #0001;padding:6px 12px}
.mapa details.det summary{cursor:pointer;font-weight:600;color:#1f4e79;padding:4px 0}
.mapa details.det h4{margin:12px 0 2px;font-size:13px;color:#1f4e79}
.mapa details.det p{margin:0 0 4px;font-size:12.5px;color:#3a4856}
.mapa .bar i{display:block;height:100%}
.mapa .bar.g i{background:#2e8b57}.mapa .bar.a i{background:#e0a100}.mapa .bar.r i{background:#c0392b}.mapa .bar.b i{background:#2f6fb0}
.mapa .nd{color:#8a96a3;font-style:italic;font-size:12px}
.mapa .zero{color:#c0392b;font-size:12px;font-weight:600}
.mapa .warn{color:#e0a100}
.mapa .tag{font-size:10px;padding:2px 6px;border-radius:9px;color:#fff;white-space:nowrap}
.mapa .tag.e{background:#1f4e79}.mapa .tag.g{background:#6b4fa0}
.mapa .box{background:#fff;border-left:5px solid #e0a100;padding:8px 12px;margin:8px 0;border-radius:4px;box-shadow:0 1px 3px #0001}
.mapa .two{display:grid;grid-template-columns:1fr 1fr;gap:12px}
.mapa ol{margin:4px 0 0 18px;padding:0}.mapa li{margin:3px 0}
.mapa .sel{display:flex;gap:8px;align-items:center;margin:0 0 14px;flex-wrap:wrap}
.mapa .sel select{max-width:100%;padding:7px 10px;border:1px solid #d0d7de;border-radius:6px;font-size:14px;background:#fff;color:#1c2733}
.mapa .sel{padding-bottom:10px;border-bottom:1px solid #e1e6ec}
@media(max-width:720px){.mapa .two{grid-template-columns:1fr}.mapa .card .v{font-size:20px}}
/* Celular (10/12/2026): sem rolagem lateral, como nas demais páginas. Tabelas encolhem
   à largura da tela (texto quebra) e fontes diminuem. 15/12/2026 (pedido do usuário): as barras
   voltaram no celular, finas e em linha própria acima do número (antes eram escondidas). */
@media(max-width:600px){
.mapa{overflow-x:hidden;max-width:100%}
.mapa .cards{grid-template-columns:repeat(2,minmax(0,1fr))}
.mapa .card{min-width:0;overflow-wrap:anywhere}
.mapa .tw{overflow-x:visible}
.mapa .tw table{min-width:0!important;width:100%;table-layout:auto}
.mapa th,.mapa td{padding:4px 5px;font-size:11.5px;overflow-wrap:anywhere;word-break:break-word}
.mapa th{font-size:10.5px}
.mapa .bar{display:block;width:100%;max-width:64px;height:7px;margin:0 0 3px}
.mapa .it{width:auto}
.mapa h2{font-size:15px}
.mapa h1{font-size:19px}
.mapa .sel select{width:100%}
}
`;

export async function renderMapaPage(container) {
  container.innerHTML = `
    <div class="app-shell">
      <div style="flex:1; display:flex; flex-direction:column;">
        ${renderNavbar("/mapa")}
        <main class="app-content"><style>${CSS}</style><div class="mapa" id="mapa-content"><p>Carregando…</p></div></main>
      </div>
    </div>
  `;
  wireNavbar(container);
  const content = container.querySelector("#mapa-content");
  // Dica da barra: toque/clique abre, qualquer outro toque fecha.
  // Computador: passar o mouse mostra e sair esconde (sem clicar). Celular: toque.
  content.addEventListener("mouseover", (e) => { if (e.sourceCapabilities?.firesTouchEvents) return; const b = e.target.closest?.(".bar[data-tip]"); if (b) mostrarDica(b, true); });
  content.addEventListener("mouseout", (e) => { if (e.target.closest?.(".bar[data-tip]")) mostrarDica(null); });
  content.addEventListener("click", (e) => { if (e.pointerType === "mouse") return; mostrarDica(e.target.closest?.(".bar[data-tip]") || null); });
  content.addEventListener("keydown", (e) => { if ((e.key === "Enter" || e.key === " ") && e.target.dataset?.tip) { e.preventDefault(); mostrarDica(e.target); } });

  let concursos;
  try {
    concursos = await listConcursosAtivos();
  } catch (err) {
    content.innerHTML = `<div class="alert alert--error">Erro ao carregar concursos: ${esc(err.message)}</div>`;
    return;
  }
  if (!concursos.length) {
    content.innerHTML = `<div class="box">Nenhum concurso ativo com edital carregado.</div>`;
    return;
  }
  let ativo = getConcursoAtivo();
  if (!concursos.some((c) => c.id === ativo)) ativo = concursos[0].id;

  const seletor = `<div class="sel"><label for="mapa-concurso"><b>Concurso</b></label>
    <select id="mapa-concurso">${concursos.map((c) => `<option value="${c.id}"${c.id === ativo ? " selected" : ""}>${esc(c.name)}</option>`).join("")}</select>
    <button id="mapa-exportar" class="btn" style="width:auto; margin-left:auto; padding:8px 16px; background:var(--color-surface); color:var(--color-primary); border:1px solid var(--color-border);">Exportar HTML</button></div>`;
  const wire = () => {
    const sel = content.querySelector("#mapa-concurso");
    if (sel) sel.addEventListener("change", () => { setConcursoAtivo(sel.value); navigate("/mapa"); });
    content.querySelector("#mapa-exportar")?.addEventListener("click", () => exportarHtml(container.querySelector(".app-content"), { titulo: "Mapa de Estudo — " + (concursos.find((c) => c.id === ativo)?.name || ""), arquivo: "Mapa_Estudo_" + (concursos.find((c) => c.id === ativo)?.name || "concurso"), remover: [".sel"] }));
  };

  let dados;
  try {
    dados = await getMapaConcurso(ativo);
  } catch (err) {
    content.innerHTML = `${seletor}<div class="alert alert--error">Erro ao montar o Mapa: ${esc(err.message)}</div>`;
    wire();
    return;
  }
  if (!dados.config) {
    content.innerHTML = `${seletor}<div class="box">Este concurso ainda não tem Mapa configurado (exam_map_config).</div>`;
    wire();
    return;
  }
  try {
    content.innerHTML = seletor + montar(dados);
  } catch (err) {
    content.innerHTML = `${seletor}<div class="alert alert--error">Erro ao desenhar o Mapa: ${esc(err.message)}</div>`;
  }
  wire();
}

// ---------- helpers de formato (iguais aos do HTML) ----------
const cor = (p) => (p >= 75 ? "g" : p >= 60 ? "a" : "r");
const fmt = (v, d = 0) => Number(v).toFixed(d).replace(".", ",");
// Toque (celular) ou passar o mouse (computador) na barra mostra a porcentagem — útil quando a célula só tem números.
function barra(p, cls, tip) {
  // Só tem dica quando a célula mostra apenas números (tip informado); onde a % já aparece, a barra fica sem dica.
  const a = tip ? ` tabindex="0" data-tip="${esc(tip)}"` : "";
  return `<span class="bar ${cls || cor(p)}"${a}><i style="width:${Math.max(0, Math.min(100, Math.round(p)))}%"></i></span>`;
}
let dicaTimer = null;
function mostrarDica(barEl, fixa) {
  document.querySelectorAll(".mapa-dica").forEach((n) => n.remove());
  clearTimeout(dicaTimer);
  if (!barEl) return;
  const r = barEl.getBoundingClientRect();
  const d = document.createElement("div");
  d.className = "mapa-dica";
  d.textContent = barEl.dataset.tip || "";
  d.style.left = `${Math.max(8, r.left + r.width / 2)}px`;
  d.style.top = `${Math.max(8, r.top - 32)}px`;
  document.body.appendChild(d);
  if (!fixa) dicaTimer = setTimeout(() => d.remove(), 2500);
}
function nivel(ac, tot) {
  if (!tot) return `<span class="nd">sem dado</span>`;
  const p = (100 * ac) / tot;
  const w = tot >= 30 ? "" : ` <span class="warn" title="menos de 30 questões">⚠</span>`;
  return `${barra(p)} <b>${fmt(p)}%</b> <span class="sm">${ac}/${tot}</span>${w}`;
}
function inc(n, mx, tot) {
  if (n == null) return `<span class="nd">sem categoria no TEC</span>`;
  if (n === 0) return `<span class="zero">0 no TEC</span>`;
  return `${barra((100 * n) / mx, "b")} <b>${n}</b> <span class="sm">${fmt((100 * n) / tot, 1)}%</span>`;
}

function montar({ exam, config: cfg, diagPorNome, porDisc, porTopico }) {
  const agg = (nomes) => {
    let ac = 0, q = 0;
    for (const n of nomes || []) {
      const d = diagPorNome.get(n);
      if (d) { ac += Number(d.acertos_total); q += Number(d.questoes_total); }
    }
    return { ac, q };
  };
  const discsEdital = new Set();
  for (const r of cfg.ded.rows) if (r.disc) discsEdital.add(r.disc);
  for (const s of cfg.secoes) for (const g of s.grupos) for (const n of g.nivel?.discs || []) discsEdital.add(n);
  for (const r of cfg.prio.rows) for (const n of r.discs || []) discsEdital.add(n);
  const hDisc = (n) => porDisc.get(n)?.horasTotal || 0;

  // ---- cards ----
  const dias = exam.examDate ? Math.ceil((new Date(exam.examDate + "T12:00:00") - new Date()) / 86400000) : null;
  const rowsDisc = [...new Set(cfg.ded.rows.map((r) => r.disc).filter(Boolean))];
  const cards = cfg.cards
    .map((c) => {
      let v = c.v, d = c.d;
      if (c.live === "nivel") {
        const { ac, q } = agg(rowsDisc);
        v = q ? `${fmt((100 * ac) / q)}%` : "—";
        d = `${ac}/${q} ${c.d}`;
      } else if (c.live === "banca") {
        let q = 0, ac = 0;
        for (const x of porDisc.values()) { q += x.qBancaUnica; ac += x.acBancaUnica; }
        v = q ? `${q} q · ${fmt((100 * ac) / q)}%` : "0 q";
        d = `${ac} acertos; ${c.d}`;
      } else if (c.live === "horas") {
        let hc = 0, ht = 0;
        for (const [n, x] of porDisc.entries()) {
          hc += x.horasConcurso;
          if (discsEdital.has(n) && !(cfg.horas?.ignorar || []).includes(n)) ht += x.horasTotal;
        }
        v = `${fmt(hc, 1)} h`;
        d = `neste concurso · ${fmt(ht, 1)} h nas disciplinas do edital (todo o histórico)`;
      } else if (c.live === "dias") {
        v = dias == null ? "—" : dias >= 0 ? `${dias} dias` : "prova realizada";
        d = [exam.examDate ? exam.examDate.split("-").reverse().join("/") : "", c.d2].filter(Boolean).join(" · ");
      }
      return `<div class="card ${c.cls || ""}"><div class="k">${esc(c.k)}</div><div class="v">${esc(v)}</div><div class="d">${esc(d)}</div></div>`;
    })
    .join("");

  // ---- 0. situação: onde estou (cobertura) e como estou (nível, horas, questões) ----
  // 15/12/2026 (pedido do usuário). Substitui os cards "Meu nível" e "Horas de estudo".
  // Cobertura é por ITEM do edital, usando as questões dos cadernos vinculados ao item (porTopico)
  // ou o nível fixo da config (i.lvl). Peso = incidência no TEC (i.n). Item sem vínculo conta como não visto.
  const cob = calcularCobertura(cfg.secoes, porTopico);
  const tot = totalCobertura(cob);
  // Uma única base em todas as linhas: ITENS do edital (16/12/2026: antes as linhas eram ponderadas pelo
  // TEC e o Total por itens, o que misturava escalas). O peso pelo TEC vai numa frase abaixo da tabela.
  const celCob = (x, n) => {
    const p = x.N ? (100 * x[n]) / x.N : 0;
    return `${barra(p, "b", `${fmt(p)}% dos itens`)} <b>${x[n]} de ${x.N}</b> <span class="sm">itens</span>`;
  };
  const linhaCob = (rot, tag, x) =>
    `<tr><td>${tag ? `<span class="tag ${tag}">${rot}</span>` : `<b>${rot}</b>`}<td>${celCob(x, "t")}<td>${celCob(x, "a")}</tr>`;
  const pesoTec = (k, n) => (cob[k].W ? fmt((100 * cob[k][n]) / cob[k].W) : "—");
  const sCob = `<h2>Cobertura do edital</h2>
    <div class="sub">Quantos assuntos do edital você já treinou com questões (soma de todos os cadernos do assunto). Toque na barra para ver a porcentagem.</div>
    <div class="tw"><table><thead><tr><th>Bloco<th>Já pratiquei<br><span class="sm" style="color:#fff">1 ou mais questões no assunto</span><th>Prática boa<br><span class="sm" style="color:#fff">30 ou mais questões no assunto</span></thead>
      ${linhaCob("ESPECÍFICAS", "e", cob.e)}${linhaCob("GERAIS", "g", cob.g)}${linhaCob("Total", "", tot)}</table></div>
    <div class="sub">Do que mais cai na banca, já pratiquei: específicas <b>${pesoTec("e", "Wt")}%</b> · gerais <b>${pesoTec("g", "Wt")}%</b>. ${tot.semVinc} de ${tot.N} itens sem caderno vinculado contam como não praticados.</div>`;

  const tagDe = (k) => cfg.ded.rows.filter((r) => r.tag === k && r.disc);
  const somaDisc = (rows, f) => [...new Set(rows.map((r) => r.disc))].reduce((a, n) => a + (porDisc.get(n)?.[f] || 0), 0);
  const nomesDisc = (rows) => [...new Set(rows.map((r) => r.disc))];
  const aggRows = (rows) => agg(nomesDisc(rows));
  let hcTot = 0, qcTot = 0, acTot = 0;
  for (const x of porDisc.values()) { hcTot += x.horasConcurso; qcTot += x.qConcurso; acTot += x.acConcurso; }
  const horasUteis = (rows) => nomesDisc(rows).filter((n) => !(cfg.horas?.ignorar || []).includes(n)).reduce((a, n) => a + hDisc(n), 0);
  const hcSemDisc = hcTot - somaDisc(tagDe("e"), "horasConcurso") - somaDisc(tagDe("g"), "horasConcurso");
  const linhaSit = (rot, tag, rows, total) => {
    const lv = total ? agg(rowsDisc) : aggRows(rows);
    const hc = total ? hcTot : somaDisc(rows, "horasConcurso");
    const qc = total ? qcTot : somaDisc(rows, "qConcurso");
    const ac = total ? acTot : somaDisc(rows, "acConcurso");
    const hu = total ? horasUteis(cfg.ded.rows.filter((r) => r.disc)) : horasUteis(rows);
    return `<tr><td>${tag ? `<span class="tag ${tag}">${rot}</span>` : `<b>${rot}</b>`}<td>${nivel(lv.ac, lv.q)}<td>${qc ? nivel(ac, qc) : `<span class="nd">0 questões</span>`}<td class="n">${fmt(hc, 1)} h<td class="n">${fmt(hu, 1)} h</tr>`;
  };
  const sSit = `<h2>Acertos e horas</h2>
    <div class="tw"><table><thead><tr><th>Bloco<th>Acertos<br><span class="sm" style="color:#fff">todas as bancas</span><th>Acertos<br><span class="sm" style="color:#fff">só neste concurso</span><th class="n">Horas<br><span class="sm" style="color:#fff">neste concurso</span><th class="n">Horas<br><span class="sm" style="color:#fff">nas matérias do edital</span></thead>
      ${linhaSit("ESPECÍFICAS", "e", tagDe("e"))}${linhaSit("GERAIS", "g", tagDe("g"))}${linhaSit("Total", "", null, true)}</table></div>
    <div class="sub">Horas "neste concurso" incluem ${fmt(Math.max(0, hcSemDisc), 1)} h sem disciplina (flashcards, correção). Horas "nas matérias" = todo o histórico, de qualquer concurso.</div>`;

  // ---- 1. dedicação e nível ----
  const banca = (r) => {
    if (r.bancaTexto) return `<span class="nd">${esc(r.bancaTexto)}</span>`;
    const ds = r.discs || (r.disc ? [r.disc] : []);
    if (!ds.length) return `<span class="nd">0 questões</span>`;
    let q = 0, ac = 0;
    for (const d of ds) { const a = porDisc.get(d) || { qBancaUnica: 0, acBancaUnica: 0 }; q += a.qBancaUnica; ac += a.acBancaUnica; }
    if (r.bancaSemDisc) {
      const s = porDisc.get(SEM_DISC);
      if (s) { q += s.qBancaUnica; ac += s.acBancaUnica; }
    }
    if (!q) return `<span class="nd">0 questões</span>`;
    return nivel(ac, q);
  };
  // 27/12/2026: linhas com o mesmo "grupo" na configuração aparecem juntas na tabela "Acertos por disciplina"
  // (soma de horas e acertos); os demais blocos continuam usando cada disciplina separada.
  const dedLinhas = [];
  const grupos = new Map();
  for (const r of cfg.ded.rows) {
    if (r.grupo && grupos.has(r.grupo)) { grupos.get(r.grupo).discs.push(r.disc); continue; }
    const l = { ...r, discs: r.disc ? [r.disc] : [] };
    if (r.grupo) grupos.set(r.grupo, l);
    dedLinhas.push(l);
  }

  const ded = dedLinhas
    .map((r) => {
      const dg = r.discs.length ? agg(r.discs) : { ac: 0, q: 0 };
      const h = r.discs.reduce((t, d) => t + hDisc(d), 0);
      // Uma coluna só (15/12/2026): o nome da disciplina no painel é o principal (é de onde vêm os
      // números); o item do edital aparece embaixo, em cinza, só quando o texto é diferente.
      const norm = (t) => String(t || "").normalize("NFD").replace(/[̀-ͯ]/g, "").toLowerCase().trim();
      const nome = r.grupo
        ? `<b>${esc(r.grupo)}</b>`
        : r.disc
        ? `<b>${esc(r.disc)}</b>${norm(r.disc) !== norm(r.edital) ? `<div class="sm">${esc(r.edital)}</div>` : ""}`
        : `${esc(r.edital)}<div class="nd">(não existe no painel)</div>`;
      return `<tr><td><span class="tag ${r.tag}">${esc(r.bloco)}</span><td>${nome}<td class="n">${h ? fmt(h, 1) + " h" : `<span class="nd">—</span>`}<td>${banca(r)}<td>${nivel(dg.ac, dg.q)}</tr>`;
    })
    .join("");
  const s1 = `<h2>Acertos por disciplina</h2>
    <div class="tw"><table><thead><tr><th>Bloco<th>Disciplina<th class="n">Horas<th>${esc(cfg.ded.bancaCol)}<th>Acertos<br><span class="sm" style="color:#fff">todas as bancas</span></thead>${ded}</table></div>`;

  // ---- prioridade ----
  const P = cfg.prio;
  const lin = P.rows.map((r) => {
    let u = null, f = r.fonte || "";
    // 27/12/2026 (pedido do usuário): acerto da prioridade usa só questões da banca do concurso (FCC),
    // em sessões de banca única (mesma base da coluna "só neste concurso" de Acertos por disciplina).
    // Só quando prio.soBanca = true na configuração (Maranhão); sem a opção, vale o nível geral do painel (todas as bancas).
    if (r.discs && P.soBanca) {
      let q = 0, ac = 0;
      for (const d of r.discs) { const a = porDisc.get(d); if (a) { q += a.qBancaUnica; ac += a.acBancaUnica; } }
      u = q ? (100 * ac) / q : null;
      f = q ? `${ac}/${q} q ${exam.boardName || "da banca"}` : "";
    } else if (r.discs) { const a = agg(r.discs); u = a.q ? (100 * a.ac) / a.q : null; }
    else if (r.pct != null) u = r.pct;
    const e = r.q != null && u != null ? r.q * (1 - u / 100) : null;
    const mult = r.mult ?? P.mult; // peso por linha (ex.: Contagem tem pesos 3, 2 e 1 por bloco)
    return { ...r, u, f, e, gp: e != null ? e * mult : null, pot: r.q != null ? r.q * mult : null };
  });
  lin.sort((a, b) => (b.gp ?? -1) - (a.gp ?? -1));
  const prio = lin
    .map((l) => `<tr><td>${esc(l.nome)}<td class="n">${l.q != null ? fmt(l.q, 1) : `<span class="nd">0 no TEC</span>`}<td>${
      l.u != null
        ? `${barra(l.u)} <b>${fmt(l.u)}%</b> <span class="sm">${esc(l.f)}</span>`
        : `<span class="nd">sem dado${l.pot ? ` (até ${fmt(l.pot, P.dec)} pt em jogo)` : ""}</span>`
    }<td class="n">${l.e != null ? `<b>${fmt(l.e, 1)}</b> <span class="sm">q = ${fmt(l.gp, P.dec)} pt</span>` : "—"}${
      P.notaEsperada ? `<td class="n">${l.u != null ? `<b>${fmt((l.q * l.u / 100) * (l.mult ?? P.mult), 2)}</b> <span class="sm">de ${fmt(l.q * (l.mult ?? P.mult), 2)}</span>` : l.pot ? `<span class="nd">sem dado (até ${fmt(l.pot, 2)})</span>` : "—"}` : ""
    }</tr>`)
    .join("");
  // 27/12/2026 (pedido do usuário): a tabela mostra questões a ganhar (erros previstos), com o ganho em pontos
  // só como referência; a ordem continua pelo ganho em pontos, porque específica e geral têm pesos diferentes.
  // Nota esperada: só quando a configuração tem prio.notaEsperada = true (mult = pontos por questão na nota final).
  let sNota = "", linTotal = "";
  if (P.notaEsperada) {
    let pts = 0, mxCom = 0, emJogo = 0, qSem = 0, qCom = 0;
    for (const l of lin) {
      if (l.q == null) continue;
      const m = l.mult ?? P.mult;
      if (l.u != null) { pts += (l.q * l.u / 100) * m; mxCom += l.q * m; qCom += l.q; }
      else { emJogo += l.q * m; qSem += l.q; }
    }
    const cen = mxCom ? pts + (pts / mxCom) * emJogo : null;
    const qTot = qCom + qSem;
    const eTot = lin.reduce((a, l) => a + (l.e || 0), 0);
    const gTot = lin.reduce((a, l) => a + (l.gp || 0), 0);
    linTotal = `<tr style="font-weight:700"><td>Total (soma da pontuação)<td class="n">${fmt(qTot, 0)}<td><span class="sm">${qCom} q com dado</span><td class="n">${fmt(eTot, 1)} <span class="sm">q = ${fmt(gTot, P.dec)} pt</span><td class="n">${fmt(pts, 2)} <span class="sm">de ${fmt(mxCom + emJogo, 2)}${emJogo ? ` (+${fmt(emJogo, 2)} sem dado)` : ""}</span></tr>`;
    sNota = `<div class="sub"><b>Nota esperada hoje (${P.soBanca ? `só acertos ${esc(exam.boardName || "da banca")}` : "acertos de todas as bancas"}):</b>
      piso <b>${fmt(pts, 2)}</b> · central <b>${cen != null ? fmt(cen, 2) : "—"}</b> · teto <b>${fmt(pts + emJogo, 2)}</b> (${esc(P.notaEscala || "escala 0 a 10")}).
      ${qCom} de ${qCom + qSem} questões têm dado; as outras ${qSem} (até ${fmt(emJogo, 2)} pt em jogo) entram no central com o mesmo acerto das demais, no piso com 0% e no teto com 100%.
      Estimativa: questões por matéria não constam do edital.</div>`;
  }
  const sPrio = `<h2>Prioridade — questões a ganhar</h2>
    <div class="sub">Onde cada hora rende mais, em questões até 100% de acerto. Ordem pelo ganho em pontos (específica vale mais que geral). Valores estimados (cálculo em Fontes e observações).</div>
    <div class="tw"><table><thead><tr><th>${esc(P.col1)}<th class="n">Questões<br><span class="sm" style="color:#fff">na prova</span><th>Meu acerto<th class="n">Questões<br><span class="sm" style="color:#fff">que perco hoje</span>${P.notaEsperada ? `<th class="n">Pontos<br><span class="sm" style="color:#fff">que tenho hoje</span>` : ""}</thead>${prio}${linTotal}</table></div>${sNota}`;

  // ---- 2 e 3. edital verticalizado ----
  const secoes = cfg.secoes
    .map((s) => {
      let h = "";
      for (const g of s.grupos) {
        const tec = g.itens.reduce((a, i) => a + (i.n || 0), 0);
        const todosNulos = g.itens.every((i) => i.n == null);
        const cab3 = tec
          ? `<b>${tec}</b> <span class="sm">no TEC (${fmt((100 * tec) / s.den, 1)}% de ${s.den})</span>`
          : todosNulos ? `<span class="nd">sem categoria no TEC</span>` : `<span class="zero">0 no TEC</span>`;
        let niv = `<span class="nd">sem dado</span>`;
        if (g.nivel?.discs) { const a = agg(g.nivel.discs); niv = nivel(a.ac, a.q); }
        else if (g.nivel?.qp) niv = `${barra(g.nivel.qp[1])} <b>${fmt(g.nivel.qp[1])}%</b> <span class="sm">${g.nivel.qp[0]} q no painel</span>`;
        else if (!g.nivel && !g.diag) {
          // 01/01/2027: grupo sem regra própria de nível (ex.: Licitação de obras no Maranhão) soma os itens, com os mesmos
          // números que cada item mostra abaixo (valor fixo da configuração, quando existe; senão o dos cadernos ligados).
          let sq = 0, sa = 0;
          for (const i of g.itens) {
            const t = i.pos != null ? porTopico.get(i.pos) : null;
            if (i.lvl) { sq += i.lvl.q; sa += i.lvl.ac; }
            else if (t && t.q) { sq += t.qa; sa += t.ac; }
          }
          if (sq) niv = `${nivel(sa, sq)} <span class="sm">· soma dos itens</span>`;
        }
        if (g.diag) niv += ` <span class="sm">diag. frio: ${esc(g.diag)}</span>`;
        h += `<tr class="disc"><td><b>${esc(g.nome)}</b> <span class="sm">${esc(g.res)}</span><td class="nw">${cab3}<td class="nw">${niv}</tr>`;
        const mx = Math.max(1, ...g.itens.map((i) => i.n || 0));
        for (const i of g.itens) {
          const t = i.pos != null ? porTopico.get(i.pos) : null;
          const lv = i.lvl
            ? `${barra((100 * i.lvl.ac) / i.lvl.q)} <b>${fmt((100 * i.lvl.ac) / i.lvl.q)}%</b> <span class="sm">${i.lvl.ac}/${i.lvl.q} · ${esc(i.lvl.src)} ⚠</span>`
            : t && t.q
              ? `${nivel(t.ac, t.qa)} <span class="sm">· ${t.nSess} sessão(ões)</span>`
              : `<span class="nd">a registrar</span>`;
          h += `<tr><td>${esc(i.a)}<td class="nw">${inc(i.n, mx, s.den)}<td class="sm nw">${lv}</tr>`;
        }
      }
      return `<h2>${esc(s.title)}</h2>
        <div class="tw"><table><thead><tr><th>Assunto<th>${esc(s.col3)}<th>Meu acerto</thead>${h}</table></div>`;
    })
    .join("");

  // ---- 4. mais cobrado ----
  const topTab = (t) => {
    const mx = Math.max(1, ...t.rows.map((r) => r[1]));
    return `<div><b>${esc(t.t)}</b><div class="tw"><table style="min-width:300px"><thead><tr><th>Assunto<th>Quanto cai (% de ${t.den})</thead>${t.rows
      .map(([a, n]) => `<tr><td>${esc(a)}<td>${barra((100 * n) / mx, "b")} <b>${n}</b> <span class="sm">${fmt((100 * n) / t.den, 1)}%</span></tr>`)
      .join("")}</table></div></div>`;
  };
  const s4 = cfg.top.esq.rows.length || cfg.top.dir.rows.length
    ? `<h2>O que a banca mais cobra</h2><div class="two">${topTab(cfg.top.esq)}${topTab(cfg.top.dir)}</div>`
    : `<h2>O que a banca mais cobra</h2><div class="sub">Sem dado do TEC para esta banca ainda.</div>`;

  // ---- 5. fora do edital ----
  const lista = (rows) =>
    `<div class="tw"><table style="min-width:300px"><thead><tr><th>Assunto<th class="n">Questões</thead>${rows.map((r) => `<tr><td>${esc(r.a)}<td class="n"><b>${r.n}</b></tr>`).join("")}</table></div>`;
  let s5;
  if (!cfg.fora.cols && !(cfg.fora.single || []).length) {
    s5 = `<h2>Cai na banca, fora do edital</h2><div class="sub">Sem dado do TEC para esta banca ainda.</div>`;
  } else if (cfg.fora.cols) {
    const [c1, c2, c3] = cfg.fora.cols;
    s5 = `<h2>Cai na banca, fora do edital</h2><div class="two"><div><b>${esc(c1.t)}</b>${lista(c1.rows)}</div><div><b>${esc(c2.t)}</b>${lista(c2.rows)}<b>${esc(c3.t)}</b>${lista(c3.rows)}</div></div>`;
  } else {
    s5 = `<h2>Cai na banca, fora do edital</h2>${lista(cfg.fora.single)}`;
  }
  s5 += `<div class="sub">Decisão sua: estudar ou ignorar.</div>`;

  // ---- 6. horas fora do edital (vivo) ----
  const fora = [...porDisc.entries()]
    .filter(([n, v]) => n !== SEM_DISC && !discsEdital.has(n) && !(cfg.horas.ignorar || []).includes(n) && v.horasTotal > 0)
    .sort((a, b) => b[1].horasTotal - a[1].horasTotal);
  const hf = fora.reduce((a, [, v]) => a + v.horasTotal, 0);
  const hd = [...discsEdital].reduce((a, n) => a + hDisc(n), 0);
  const s6 = `<h2>Horas fora deste edital</h2>
    <div class="tw" style="max-width:640px"><table style="min-width:420px"><thead><tr><th>Disciplina no painel<th class="n">Horas<th>Acerto</thead>${fora
      .map(([n, v]) => { const a = agg([n]); return `<tr><td>${esc(n)}<td class="n">${fmt(v.horasTotal, 1)} h<td>${nivel(a.ac, a.q)}</tr>`; })
      .join("")}</table></div>
    <div class="sub">${fmt(hd, 1)} h neste edital contra ${fmt(hf, 1)} h fora: ${hd + hf ? fmt((100 * hd) / (hd + hf)) : 0}% do tempo registrado cai neste edital.</div>`;

  const pend = `<h2>Pendências</h2><ol>${cfg.pend.map((p) => `<li>${p}</li>`).join("")}</ol>`;

  // Textos longos (fontes, métodos, limites) ficam recolhidos aqui para a tela principal ficar limpa.
  const det = [
    ["Fontes", cfg.sub],
    ["Cores e símbolos", "Verde: 75% ou mais de acerto. Amarelo: 60% a 74%. Vermelho: abaixo de 60%. ⚠: menos de 30 questões (o percentual ainda é instável). Cinza: sem dado."],
    ["Cobertura do edital", "Conta os itens do edital que têm questões feitas nos cadernos vinculados a cada item. Item sem caderno vinculado conta como não praticado, mesmo que você tenha estudado a teoria. Sessões sem caderno (simulados, prova oficial) não entram. \"Prática boa\" é só volume (30 ou mais questões no assunto); não mede acerto, que está em Acertos por disciplina e nas tabelas do edital. \"Do que mais cai\" usa a contagem de questões do TEC como peso."],
    ["Acertos e horas", "\"Neste concurso\" conta só sessões marcadas com este concurso. \"Nas matérias do edital\" soma o que você estudou nas disciplinas do edital em qualquer concurso. \"Só a banca\" considera apenas sessões marcadas somente com ela; sessões multibanca não entram."],
    ["Acertos por disciplina", cfg.ded.nota],
    ["Prioridade", cfg.prio.nota],
    ...cfg.secoes.filter((s) => s.nota).map((s) => [s.title, s.nota]),
    ["O que a banca mais cobra", cfg.top.nota],
    ["Fora do edital", cfg.fora.box],
    ["Horas fora do edital", cfg.horas.box],
  ].filter(([, t]) => t);
  const detalhes = `<details class="det"><summary>Fontes e observações</summary>${det.map(([t, x]) => `<h4>${esc(t)}</h4><p>${esc(x)}</p>`).join("")}</details>`;

  const prova = exam.examDate ? `Prova ${exam.examDate.split("-").reverse().join("/")} · ` : "";
  return `<h1>${esc(cfg.title)}</h1><div class="sub">${prova}barras azuis = cobertura · verde, amarela e vermelha = acerto · cinza = sem dado</div><div class="cards">${cards}</div>${sCob}${sSit}${s1}${sPrio}${secoes}${s4}${s5}${s6}${pend}${detalhes}`;
}


