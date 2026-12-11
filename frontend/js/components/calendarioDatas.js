// Calendário "Datas importantes" do Dashboard (10/12/2026).
// Cada dia mostra pontos por evento (vermelho = prova, azul = demais, cinza = minha data).
// Dias com 2+ eventos ganham fundo destacado; na lista, eventos a até 3 dias de outro
// recebem o aviso "perto de outra data".

import { listEventos, criarEvento, setStatusEvento } from "../services/eventosService.js";

const MESES = ["Janeiro", "Fevereiro", "Março", "Abril", "Maio", "Junho", "Julho", "Agosto", "Setembro", "Outubro", "Novembro", "Dezembro"];
const COR = { prova: "#dc3a52", minha: "#7a8699" };
const corDe = (tipo) => COR[tipo] || "#1296b0";
const esc = (s) => String(s ?? "").replace(/[&<>"']/g, (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" }[c]));

const iso = (d) => `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, "0")}-${String(d.getDate()).padStart(2, "0")}`;
const br = (s) => `${s.slice(8, 10)}/${s.slice(5, 7)}/${s.slice(0, 4)}`;
const diasEntre = (a, b) => Math.round((new Date(b + "T00:00:00") - new Date(a + "T00:00:00")) / 86400000);

export function htmlCalendarioBase() {
  return `<section class="cal-card" id="cal-datas"><p style="color:var(--color-text-muted);">Carregando datas…</p></section>`;
}

export async function montarCalendario(root) {
  const el = root.querySelector("#cal-datas");
  if (!el) return;
  let eventos;
  try {
    eventos = await listEventos();
  } catch (err) {
    el.innerHTML = `<p class="alert alert--error">Erro ao carregar datas: ${esc(err.message)}</p>`;
    return;
  }
  const hoje = iso(new Date());
  let ref = new Date();
  ref = new Date(ref.getFullYear(), ref.getMonth(), 1);
  let diaSel = null;
  let formAberto = false;

  const ativos = () => eventos.filter((e) => e.status !== "ignorado");
  const pendentes = () => ativos().filter((e) => e.status === "pendente");

  function eventosDoDia(d) {
    return ativos().filter((e) => e.date === d || (e.dateEnd && e.dateEnd === d));
  }

  // Lateral mostra só o mês exibido (10/12/2026, pedido do usuário); feitos ficam
  // na lista, esmaecidos; eventos que já passaram não aparecem na lista (só como ponto no dia). Clicar num dia filtra dentro do mês.
  function doMes() {
    const ini = iso(ref);
    const fim = iso(new Date(ref.getFullYear(), ref.getMonth() + 1, 0));
    const lista = ativos()
      .filter((e) => e.status === "pendente" && e.date <= fim && (e.dateEnd || e.date) >= ini && (e.dateEnd || e.date) >= hoje)
      .sort((a, b) => a.date.localeCompare(b.date));
    return diaSel ? lista.filter((e) => e.date === diaSel || e.dateEnd === diaSel) : lista;
  }

  function aviso(ev, todos) {
    const outros = todos.filter((o) => o.id !== ev.id && Math.abs(diasEntre(ev.date, o.date)) <= 3);
    if (!outros.length) return "";
    const mesmoDia = outros.some((o) => o.date === ev.date);
    return `<span class="cal-aviso">${mesmoDia ? "mesmo dia de outra data" : "perto de outra data"}</span>`;
  }

  function grade() {
    const y = ref.getFullYear();
    const m = ref.getMonth();
    const ultimo = new Date(y, m + 1, 0).getDate();
    const pad = ref.getDay();
    let cel = "";
    for (let i = 0; i < pad; i++) cel += `<span></span>`;
    for (let d = 1; d <= ultimo; d++) {
      const data = iso(new Date(y, m, d));
      const evs = eventosDoDia(data);
      const pontos = evs.slice(0, 4).map((e) => `<i style="background:${e.status === "feito" ? "#b8c0cc" : corDe(e.tipo)}"></i>`).join("");
      const cls = ["cal-dia", data === hoje ? "cal-dia--hoje" : "", evs.length >= 2 ? "cal-dia--multi" : "", evs.length ? "cal-dia--ev" : "", data === diaSel ? "cal-dia--sel" : ""].join(" ");
      cel += `<button type="button" class="${cls}" data-dia="${data}"><b>${d}</b><span class="cal-pontos">${pontos}</span></button>`;
    }
    return cel;
  }

  function render() {
    const lista = doMes();
    const todosPend = pendentes();
    const itens = lista.length
      ? lista
          .map((e) => {
            const quando = e.dateEnd && e.dateEnd !== e.date ? `${br(e.date).slice(0, 5)} a ${br(e.dateEnd).slice(0, 5)}/${e.dateEnd.slice(0, 4)}` : br(e.date);
            const d = diasEntre(hoje, e.date);
            const falta = e.status === "feito" ? "feito" : d < 0 ? (e.dateEnd && e.dateEnd >= hoje ? "em andamento" : "passou") : d === 0 ? "hoje" : d === 1 ? "amanhã" : `em ${d} dias`;
            return `<li class="cal-item${e.status === "feito" ? " cal-item--feito" : ""}">
              <i style="background:${e.status === "feito" ? "#b8c0cc" : corDe(e.tipo)}"></i>
              <div class="cal-item__txt"><strong>${esc(e.title)}</strong>
                <small>${e.examName ? esc(e.examName) + " · " : ""}${quando} · ${falta}</small>
                ${aviso(e, todosPend)}</div>
              ${e.status === "pendente" ? `<button type="button" class="cal-ok" data-feito="${e.id}" title="Marcar como feito">✓</button>` : ""}
            </li>`;
          })
          .join("")
      : `<li class="cal-vazio">${diaSel ? "Nenhuma data neste dia." : "Nenhuma data neste mês."}</li>`;
    el.innerHTML = `
      <div class="cal-grid">
        <div class="cal-esq">
          <h3 class="cal-titulo">DATAS IMPORTANTES</h3>
          <div class="cal-nav"><button type="button" data-mes="-1">‹</button><strong>${MESES[ref.getMonth()]} ${ref.getFullYear()}</strong><button type="button" data-mes="1">›</button></div>
          <div class="cal-sem"><span>D</span><span>S</span><span>T</span><span>Q</span><span>Q</span><span>S</span><span>S</span></div>
          <div class="cal-dias">${grade()}</div>
        </div>
        <div class="cal-dir">
          <button type="button" class="btn btn-secondary cal-minha" data-minha>+ MINHA DATA</button>
          ${formAberto ? `<form class="cal-form" data-form><input type="date" name="d" required value="${diaSel || hoje}"><input type="text" name="t" placeholder="Título" required maxlength="80"><button class="btn btn-primary" type="submit">Salvar</button></form>` : ""}
          <p class="cal-sub">${diaSel ? `DIA ${br(diaSel)} <a href="#" data-limpar>(limpar)</a>` : `EVENTOS DE ${MESES[ref.getMonth()].toUpperCase()}`}</p>
          <ul class="cal-lista">${itens}</ul>
        </div>
      </div>`;
    el.querySelectorAll("[data-mes]").forEach((b) => b.addEventListener("click", () => { ref = new Date(ref.getFullYear(), ref.getMonth() + Number(b.dataset.mes), 1); render(); }));
    el.querySelectorAll("[data-dia]").forEach((b) => b.addEventListener("click", () => { diaSel = diaSel === b.dataset.dia ? null : b.dataset.dia; render(); }));
    el.querySelector("[data-limpar]")?.addEventListener("click", (ev) => { ev.preventDefault(); diaSel = null; render(); });
    el.querySelector("[data-minha]")?.addEventListener("click", () => { formAberto = !formAberto; render(); });
    el.querySelectorAll("[data-feito]").forEach((b) => b.addEventListener("click", async () => {
      b.disabled = true;
      try { await setStatusEvento(b.dataset.feito, "feito"); eventos = await listEventos(); render(); } catch (err) { b.disabled = false; alert("Erro: " + err.message); }
    }));
    el.querySelector("[data-form]")?.addEventListener("submit", async (ev) => {
      ev.preventDefault();
      const f = ev.target;
      try { await criarEvento({ date: f.d.value, title: f.t.value.trim() }); eventos = await listEventos(); formAberto = false; render(); } catch (err) { alert("Erro: " + err.message); }
    });
  }
  render();
}
