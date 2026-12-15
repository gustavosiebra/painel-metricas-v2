// Tela Histórico (Fase 7) — evolução temporal por disciplina e comparação
// entre bancas/concursos. Consome views da Fase 5/7; nenhum cálculo novo aqui.

import { renderNavbar, wireNavbar } from "../components/navbar.js";
import { listDisciplines } from "../services/catalogService.js";
import {
  getEvolucaoMensal,
  getMediaMovelSemanal,
  getComparativoBanca,
  getComparativoConcurso,
} from "../services/historyService.js";
import { formatPct, formatDeltaPct } from "../utils/format.js";
import { calcularTendencia, ultimosMeses, MIN_N_JANELA } from "../utils/tendencia.js";
import { escapeHtml } from "../utils/html.js";

const charts = {};

export async function renderHistoryPage(container) {
  container.innerHTML = `
    <div class="app-shell">
      <div style="flex:1; display:flex; flex-direction:column;">
        ${renderNavbar("/historico")}
        <main class="app-content">
          <h2 class="form-title">Histórico</h2>
          <div id="geral-section"><p>Carregando visão geral…</p></div>
          <div class="card card--form" style="margin-bottom:16px;">
            <div class="form-field">
              <label for="discipline-filter">Disciplina</label>
              <select id="discipline-filter"><option value="">Carregando…</option></select>
            </div>
          </div>
          <div id="discipline-section"><p style="color:var(--color-text-muted);">Selecione uma disciplina para ver a evolução.</p></div>
          <div id="comparativos-section"><p>Carregando comparativos…</p></div>
        </main>
      </div>
    </div>
  `;
  wireNavbar(container);

  const geralSection = container.querySelector("#geral-section");
  const disciplineFilter = container.querySelector("#discipline-filter");
  const disciplineSection = container.querySelector("#discipline-section");
  const comparativosSection = container.querySelector("#comparativos-section");

  let disciplines = [];
  try {
    disciplines = await listDisciplines();
  } catch (err) {
    disciplineSection.innerHTML = `<div class="alert alert--error">Erro ao carregar disciplinas: ${escapeHtml(err.message)}</div>`;
    return;
  }

  disciplineFilter.innerHTML = `<option value="">Selecione…</option>${disciplines
    .map((d) => `<option value="${d.id}">${escapeHtml(d.name)}</option>`)
    .join("")}`;

  disciplineFilter.addEventListener("change", () => renderDisciplineSection(disciplineFilter.value));

  await renderGeral();
  await renderComparativos();

  // Visão geral: todas as disciplinas de uma vez (evolução mensal + tendência).
  // Os números vêm de v_evolucao_mensal; a regra da tendência está em utils/tendencia.js.
  async function renderGeral() {
    let linhas;
    try {
      linhas = await getEvolucaoMensal(null);
    } catch (err) {
      geralSection.innerHTML = `<div class="alert alert--error">Erro ao carregar a visão geral: ${escapeHtml(err.message)}</div>`;
      return;
    }
    if (linhas.length === 0) {
      geralSection.innerHTML = "";
      return;
    }

    const porDisc = new Map();
    const total = new Map();
    for (const r of linhas) {
      if (!porDisc.has(r.discipline_id)) porDisc.set(r.discipline_id, { nome: r.disciplina_nome, meses: [] });
      porDisc.get(r.discipline_id).meses.push(r);
      const k = String(r.mes).slice(0, 7);
      const t = total.get(k) || { mes: r.mes, questoes_total: 0, acertos_total: 0 };
      t.questoes_total += Number(r.questoes_total) || 0;
      t.acertos_total += Number(r.acertos_total) || 0;
      total.set(k, t);
    }

    const grupos = [{ nome: "Todas as disciplinas", meses: [...total.values()], destaque: true }];
    const ordenadas = [...porDisc.values()]
      .map((g) => ({ ...g, soma: g.meses.reduce((a, m) => a + (Number(m.questoes_total) || 0), 0) }))
      .sort((a, b) => b.soma - a.soma);
    grupos.push(...ordenadas);

    const janela = ultimosMeses(8);
    const trs = grupos.map((g) => linhaGeral(g, janela)).join("");
    geralSection.innerHTML = `
      <div class="card" style="margin-bottom:16px;">
        <h3 style="margin-top:0;">Todas as disciplinas: evolução e tendência</h3>
        <div style="overflow-x:auto;">
          <table class="data-table">
            <tr><th>Disciplina</th><th>Questões</th><th>Evolução (8 meses)</th><th>Último mês</th><th>Tendência</th></tr>
            ${trs}
          </table>
        </div>
        <p style="color:var(--color-text-muted); font-size:13px; margin-bottom:0;">
          Evolução: % de acerto de cada mês. Tendência: acerto dos 2 últimos meses contra os 2 anteriores, com questões somadas.
          Só aparece ↑ ou ↓ se a diferença for distinguível de ruído (90% de confiança) e houver ao menos ${MIN_N_JANELA} questões
          em cada janela; senão fica "estável" ou "poucos dados". Mede acerto em questões, simulados, provas e discursivas.
        </p>
      </div>
    `;
  }

  function linhaGeral(g, janela) {
    const porMes = new Map(g.meses.map((m) => [String(m.mes).slice(0, 7), m]));
    const valores = janela.map((k) => {
      const m = porMes.get(k);
      return m && Number(m.questoes_total) > 0 ? (100 * Number(m.acertos_total)) / Number(m.questoes_total) : null;
    });
    const totalQ = g.meses.reduce((a, m) => a + (Number(m.questoes_total) || 0), 0);

    const comDado = g.meses
      .filter((m) => Number(m.questoes_total) > 0)
      .sort((a, b) => String(a.mes).localeCompare(String(b.mes)));
    const ultimo = comDado[comDado.length - 1];
    const ultimoTxt = ultimo
      ? `${formatPct((100 * Number(ultimo.acertos_total)) / Number(ultimo.questoes_total))} <span style="color:var(--color-text-muted);">(${ultimo.questoes_total} q, ${String(ultimo.mes).slice(5, 7)}/${String(ultimo.mes).slice(0, 4)})</span>`
      : "—";

    const t = calcularTendencia(g.meses);
    let tendTxt;
    if (t.direcao === "insuficiente") {
      tendTxt = `<span style="color:var(--color-text-muted);">poucos dados</span>`;
    } else {
      const rotulo = { alta: "↑ melhorando", queda: "↓ piorando", estavel: "→ estável" }[t.direcao];
      const cor = { alta: "var(--color-success)", queda: "var(--color-error)", estavel: "var(--color-text-muted)" }[t.direcao];
      tendTxt = `<span style="color:${cor}; font-weight:600;">${rotulo}</span> <span style="color:var(--color-text-muted);">${escapeHtml(formatDeltaPct(t.delta))}</span>`;
    }
    const dica =
      t.recente.pct != null && t.anterior.pct != null
        ? `2 últimos meses: ${formatPct(t.recente.pct)} (${t.recente.q} q) · 2 anteriores: ${formatPct(t.anterior.pct)} (${t.anterior.q} q)`
        : `2 últimos meses: ${t.recente.q} q · 2 anteriores: ${t.anterior.q} q`;

    return `
      <tr${g.destaque ? ' style="font-weight:600; background:var(--color-bg);"' : ""}>
        <td>${escapeHtml(g.nome)}</td>
        <td>${totalQ}</td>
        <td>${sparkline(valores, janela)}</td>
        <td>${ultimoTxt}</td>
        <td title="${escapeHtml(dica)}">${tendTxt}</td>
      </tr>
    `;
  }

  async function renderDisciplineSection(disciplineId) {
    if (!disciplineId) {
      disciplineSection.innerHTML = `<p style="color:var(--color-text-muted);">Selecione uma disciplina para ver a evolução.</p>`;
      return;
    }
    disciplineSection.innerHTML = `<p>Carregando…</p>`;
    let evolucao, mediaMovel;
    try {
      [evolucao, mediaMovel] = await Promise.all([getEvolucaoMensal(disciplineId), getMediaMovelSemanal(disciplineId)]);
    } catch (err) {
      disciplineSection.innerHTML = `<div class="alert alert--error">Erro: ${escapeHtml(err.message)}</div>`;
      return;
    }

    disciplineSection.innerHTML = `
      <div class="card" style="margin-bottom:16px;">
        <h3 style="margin-top:0;">Evolução Mensal</h3>
        ${evolucao.length === 0 ? '<p style="color:var(--color-text-muted);">Sem dado mensurável nessa disciplina ainda.</p>' : '<canvas id="chart-evolucao-mensal" height="80"></canvas>'}
      </div>
      <div class="card" style="margin-bottom:16px;">
        <h3 style="margin-top:0;">Média Móvel Semanal</h3>
        ${mediaMovel.length === 0 ? '<p style="color:var(--color-text-muted);">Sem dado mensurável nessa disciplina ainda.</p>' : '<canvas id="chart-media-movel" height="80"></canvas>'}
      </div>
    `;

    if (evolucao.length > 0) {
      renderBarChart("chart-evolucao-mensal", disciplineSection.querySelector("#chart-evolucao-mensal"), {
        labels: evolucao.map((e) => e.mes),
        label: "% acerto no mês",
        data: evolucao.map((e) => e.pct_acerto),
      });
    }
    if (mediaMovel.length > 0) {
      renderLineChart("chart-media-movel", disciplineSection.querySelector("#chart-media-movel"), {
        labels: mediaMovel.map((d) => d.dia),
        datasets: [
          { label: "% acerto do dia", data: mediaMovel.map((d) => d.pct_acerto_dia), borderColor: "#9fb3d1", borderDash: [4, 4], pointRadius: 2, tension: 0.2 },
          { label: "Média móvel 7 dias", data: mediaMovel.map((d) => d.media_movel_7d), borderColor: "#1f3864", borderWidth: 2, pointRadius: 2, tension: 0.2 },
        ],
      });
    }
  }

  async function renderComparativos() {
    let porBanca, porConcurso;
    try {
      [porBanca, porConcurso] = await Promise.all([
        getComparativoBanca(),
        getComparativoConcurso(),
      ]);
    } catch (err) {
      comparativosSection.innerHTML = `<div class="alert alert--error">Erro ao carregar comparativos: ${escapeHtml(err.message)}</div>`;
      return;
    }

    comparativosSection.innerHTML = `
      <div class="card" style="margin-bottom:16px;">
        <h3 style="margin-top:0;">Comparativo por Banca</h3>
        <p style="color:var(--color-text-muted); font-size:13px; margin-top:0;">Bruto = acertos ÷ questões. Wilson = estimativa conservadora (limite inferior, 90% de confiança): fica abaixo do bruto, e a diferença encolhe quanto mais questões.</p>
        ${renderComparativoTable(porBanca, "banca_nome")}
      </div>
      <div class="card" style="margin-bottom:16px;">
        <h3 style="margin-top:0;">Comparativo por Concurso</h3>
        ${renderComparativoTable(porConcurso, "concurso_nome")}
      </div>
    `;
  }

  // 11/12/2026 (pedido do usuário): bloco "Transferência entre Concursos" removido — nunca era consultado
  // e comparava Wilson de amostras pequenas (10 a 20 questões) entre concursos. A view
  // v_transferencia_caderno e getTransferenciaCadernos() seguem existindo, sem uso na tela.

  function renderComparativoTable(rows, nameKey) {
    if (rows.length === 0) {
      return `<p style="color:var(--color-text-muted);">Nenhuma sessão com esse dado informado ainda.</p>`;
    }
    const trs = rows
      .map(
        (r) => `
        <tr>
          <td>${escapeHtml(r[nameKey])}</td>
          <td>${r.questoes_total > 0 ? formatPct((100 * r.acertos_total) / r.questoes_total) : "—"}</td>
          <td>${formatPct(r.wilson_pct)}</td>
          <td>${r.questoes_total}</td>
        </tr>
      `
      )
      .join("");
    return `
      <div style="overflow-x:auto;">
        <table class="data-table data-table--fixed">
          <colgroup><col style="width:46%"><col style="width:18%"><col style="width:18%"><col style="width:18%"></colgroup>
          <tr><th>Nome</th><th>Bruto</th><th title="Limite inferior com 90% de confiança: desconta o efeito de poucas questões">Wilson</th><th>Questões</th></tr>
          ${trs}
        </table>
      </div>
    `;
  }
}

// Mini gráfico de linha (SVG) com o % de acerto mensal; meses sem dado quebram a linha.
function sparkline(valores, meses) {
  const W = 120;
  const H = 30;
  const pad = 4;
  const passo = (W - 2 * pad) / (valores.length - 1);
  const y = (v) => H - pad - (v / 100) * (H - 2 * pad);
  let caminho = "";
  let anteriorNulo = true;
  const pontos = [];
  valores.forEach((v, i) => {
    if (v == null) {
      anteriorNulo = true;
      return;
    }
    const x = pad + i * passo;
    caminho += `${anteriorNulo ? "M" : "L"}${x.toFixed(1)},${y(v).toFixed(1)} `;
    anteriorNulo = false;
    pontos.push(`<circle cx="${x.toFixed(1)}" cy="${y(v).toFixed(1)}" r="2.2" fill="#1f3864"><title>${escapeHtml(meses[i])}: ${formatPct(v)}</title></circle>`);
  });
  if (pontos.length === 0) return `<span style="color:var(--color-text-muted);">—</span>`;
  return `<svg width="${W}" height="${H}" viewBox="0 0 ${W} ${H}" role="img" aria-label="Evolução mensal do % de acerto">
    <line x1="${pad}" y1="${y(70).toFixed(1)}" x2="${W - pad}" y2="${y(70).toFixed(1)}" stroke="#e2e4e9" stroke-dasharray="3 3"/>
    <path d="${caminho.trim()}" fill="none" stroke="#1f3864" stroke-width="1.6"/>
    ${pontos.join("")}
  </svg>`;
}

function renderBarChart(key, canvas, { labels, label, data }) {
  if (charts[key]) {
    charts[key].destroy();
  }
  charts[key] = new Chart(canvas, {
    type: "bar",
    data: { labels, datasets: [{ label, data, backgroundColor: "#2e5395" }] },
    options: {
      responsive: true,
      scales: { y: { min: 0, max: 100, ticks: { callback: (v) => formatPct(v) } } },
      plugins: { tooltip: { callbacks: { label: (ctx) => `${ctx.dataset.label}: ${formatPct(ctx.parsed.y)}` } } },
    },
  });
}

function renderLineChart(key, canvas, { labels, datasets }) {
  if (charts[key]) {
    charts[key].destroy();
  }
  charts[key] = new Chart(canvas, {
    type: "line",
    data: { labels, datasets },
    options: {
      responsive: true,
      scales: { y: { min: 0, max: 100, ticks: { callback: (v) => formatPct(v) } } },
      plugins: { tooltip: { callbacks: { label: (ctx) => `${ctx.dataset.label}: ${formatPct(ctx.parsed.y)}` } } },
    },
  });
}

