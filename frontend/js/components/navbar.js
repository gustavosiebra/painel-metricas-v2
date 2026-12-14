// navbar — reutilizado por todas as telas autenticadas (Doc. 17: componente navbar).

import { navigate } from "../router.js";
import { signOut, updateDisplayName } from "../services/authService.js";
import { getState, setState } from "../state.js";

// Navegação agrupada por MOMENTO DE USO (06/08/2026, discutido e aprovado pelo
// usuário). Antes eram 10 links soltos, todos com o mesmo peso visual — e o
// Catálogo, que se mexe uma vez por mês, ocupava o mesmo espaço que Nova
// Sessão, usada todo dia. Frequência medida no banco antes de decidir:
// 175 sessões, 15 erros, 2 simulados, 3 concursos, 1 catálogo global.
//
// Critério do agrupamento: não é por tipo de dado, é por quando se usa.
//   Nova Sessão / Revisar — todo dia, ficam diretos
//   Registros — o que já aconteceu (consulta e correção)
//   Escopo   — a montagem do que se vai estudar (raro, mas estruturante)
//   Histórico — leitura semanal, direto por ser um só
//
// Ordem escolhida pelo usuário em 06/08/2026: primeiro o que se FAZ (Nova
// Sessão), depois o que se DECIDE (Revisar), por último o que se OLHA
// (Registros, Escopo, Histórico).
//
// Prioridade saiu da navegação (06/08/2026). Não foi só reorganização: a tela
// listava os 1125 cadernos do catálogo global e 1065 deles (94,7%) nunca
// tinham sido estudados, então o ranking era dominado por linhas sem dado —
// "Access 2010" aparecia em 7º lugar pra um candidato a Engenheiro Civil. A
// pergunta que ela tentava responder ("o que ainda não toquei") tem lugar
// melhor na aba Cobertura do Edital, que conhece o escopo real. A rota segue
// registrada em app.js: links antigos continuam funcionando, só não é mais
// oferecida. Ver priorityPage.js.
// 10/12/2026 (pedido do usuário): "Revisar" saiu do menu — a fila vive no
// Dashboard ("Revisar agora") e a rota /revisar segue válida. Entrou "Mapa"
// (Mapa de Estudo ao vivo, por concurso). "Erros" saiu do grupo Registros
// (rota e dados intactos; poucos registros e nenhum desde 10/11).
// 10/12/2026 (pedido do usuário): menu enxuto. Uso diário no topo (Nova Sessão,
// Mapa, Histórico, Registros); cadastro e parâmetros, que mudam pouco, ficam
// em "Configuração". O ⚙ solto saiu: Parâmetros agora é item do grupo.
const LINKS_DIRETOS_ANTES = [
  { path: "/sessoes/nova", label: "Nova Sessão" },
  { path: "/mapa", label: "Mapa" },
  { path: "/historico", label: "Histórico" },
];
const LINKS_DIRETOS_DEPOIS = [];

const GRUPOS = [
  {
    label: "Registros",
    itens: [
      { path: "/sessoes", label: "Sessões" },
      { path: "/simulados", label: "Simulados" },
    ],
  },
  {
    label: "Configuração",
    itens: [
      { path: "/planejamento", label: "Planejamento" },
      { path: "/catalogo", label: "Catálogo" },
      { path: "/edital", label: "Edital" },
      { path: "/parametros", label: "Parâmetros" },
    ],
  },
];

// 14/12/2026 (pedido do usuário): no celular o menu vira uma gaveta lateral
// (estilo de app: itens grandes com ícone, item ativo com barra à esquerda,
// seções recolhíveis, usuário e Sair no rodapé). No computador nada muda:
// ícones, cabeçalho e rodapé da gaveta ficam escondidos por CSS (>640px).
// Ícones de linha inline (24x24, traço currentColor) — sem biblioteca nem imagem.
const ICONES = {
  "/dashboard": '<path d="M3 9l9-7 9 7v11a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z"/><path d="M9 22V12h6v10"/>',
  "/sessoes/nova": '<circle cx="12" cy="12" r="10"/><path d="M12 8v8M8 12h8"/>',
  "/mapa": '<path d="M1 6v16l7-4 8 4 7-4V2l-7 4-8-4-7 4z"/><path d="M8 2v16M16 6v16"/>',
  "/historico": '<circle cx="12" cy="12" r="10"/><path d="M12 6v6l4 2"/>',
  "/sessoes": '<path d="M8 6h13M8 12h13M8 18h13M3 6h.01M3 12h.01M3 18h.01"/>',
  "/simulados": '<path d="M16 4h2a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2H6a2 2 0 0 1-2-2V6a2 2 0 0 1 2-2h2"/><rect x="8" y="2" width="8" height="4" rx="1"/><path d="M9 14l2 2 4-4"/>',
  "/planejamento": '<rect x="3" y="4" width="18" height="18" rx="2"/><path d="M16 2v4M8 2v4M3 10h18"/>',
  "/catalogo": '<path d="M4 19.5A2.5 2.5 0 0 1 6.5 17H20"/><path d="M6.5 2H20v20H6.5A2.5 2.5 0 0 1 4 19.5v-15A2.5 2.5 0 0 1 6.5 2z"/>',
  "/edital": '<path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"/><path d="M14 2v6h6M16 13H8M16 17H8M10 9H8"/>',
  "/parametros": '<path d="M4 21v-7M4 10V3M12 21v-9M12 8V3M20 21v-5M20 12V3M1 14h6M9 8h6M17 16h6"/>',
};
const icone = (path) =>
  `<span class="nav-ico" aria-hidden="true"><svg viewBox="0 0 24 24" width="22" height="22" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">${ICONES[path] || ""}</svg></span>`;

export function renderNavbar(activeRoute) {
  const { user, isAdmin, displayName } = getState();
  const shownName = displayName || user?.email || "";

  const link = (l, extraClasse = "") =>
    `<a href="#${l.path}" class="nav-link${extraClasse}${activeRoute === l.path ? " nav-link--active" : ""}" data-path="${l.path}">${icone(l.path)}<span class="nav-link__txt">${l.label}</span></a>`;

  const grupoHtml = (g) => {
    const temAtivo = g.itens.some((i) => i.path === activeRoute);
    return `
      <div class="nav-group${temAtivo ? " nav-group--tem-ativo" : ""}">
        <button type="button" class="nav-link nav-group__btn${temAtivo ? " nav-link--active" : ""}" aria-expanded="false" aria-haspopup="true">
          <span class="nav-link__txt">${g.label}</span><span class="nav-group__seta" aria-hidden="true">▾</span>
        </button>
        <div class="nav-dropdown">
          ${g.itens.map((i) => link(i, " nav-dropdown__item")).join("")}
        </div>
      </div>`;
  };

  // Nova Sessão é a ação mais frequente do app, mas fica como link comum
  // (06/08/2026, pedido do usuário): a versão em botão destacado poluía uma
  // barra que é toda de links limpos.
  const navHtml = [
    ...LINKS_DIRETOS_ANTES.map((l) => link(l)),
    ...GRUPOS.map(grupoHtml),
    ...LINKS_DIRETOS_DEPOIS.map((l) => link(l)),
  ].join("");

  // Só a gaveta mobile usa estes três blocos (cabeçalho, "Página Inicial",
  // rodapé); o CSS os esconde em telas largas.
  const inicioHtml = link({ path: "/dashboard", label: "Página Inicial" }, " nav-link--so-gaveta");
  const gavetaCabecalho = `
    <div class="nav-drawer__head">
      <strong>Painel de Métricas</strong>
      <button type="button" class="nav-drawer__close" data-nav-close aria-label="Fechar menu">✕</button>
    </div>`;
  const gavetaRodape = `
    <div class="nav-drawer__foot">
      <div class="nav-drawer__user">
        <span class="nav-drawer__name" data-edit-name title="Toque para editar o nome de exibição">${escapeHtml(shownName)}</span>
        <span class="nav-drawer__role">${isAdmin ? "Admin" : "Aluno"}</span>
      </div>
      <button type="button" class="nav-drawer__logout" data-logout>Sair</button>
    </div>`;

  return `
    <header class="app-topbar">
      <div class="navbar-left">
        <button type="button" id="nav-toggle" class="nav-toggle" aria-label="Abrir menu" aria-expanded="false" aria-controls="app-nav">☰</button>
        <a href="#/dashboard" class="nav-link nav-link--brand${activeRoute === "/dashboard" ? " nav-link--active" : ""}" data-path="/dashboard"><strong>Painel de Métricas</strong></a>
        <div class="nav-backdrop" data-nav-close></div>
        <nav class="app-nav" id="app-nav">${gavetaCabecalho}${inicioHtml}${navHtml}${gavetaRodape}</nav>
      </div>
      <div class="navbar-right">
        <span id="display-name-label" class="navbar-name" data-edit-name title="Clique para editar o nome de exibição">${escapeHtml(shownName)}</span>
        <span style="margin-right:16px;">${isAdmin ? " (admin)" : ""}</span>
        <button id="logout-btn" class="btn-link" data-logout style="color:#fff;">Sair</button>
      </div>
    </header>
  `;
}

export function wireNavbar(container) {
  const appNav = container.querySelector("#app-nav");
  const navToggle = container.querySelector("#nav-toggle");
  const MOBILE = "(max-width: 640px)";

  // Gaveta mobile: abre/fecha o menu e trava a rolagem da página por baixo
  // (classe no body; sem isso o conteúdo rola atrás da gaveta).
  const definirGaveta = (aberta) => {
    if (!appNav) return;
    appNav.classList.toggle("app-nav--open", aberta);
    document.body.classList.toggle("nav-aberta", aberta);
    if (navToggle) navToggle.setAttribute("aria-expanded", String(aberta));
  };
  if (navToggle && appNav) {
    navToggle.addEventListener("click", (e) => {
      e.stopPropagation();
      definirGaveta(!appNav.classList.contains("app-nav--open"));
    });
  }
  container.querySelectorAll("[data-nav-close]").forEach((el) =>
    el.addEventListener("click", (e) => {
      e.stopPropagation();
      definirGaveta(false);
    }),
  );
  // Página nova ou re-render: nunca herdar a trava de rolagem da tela anterior.
  document.body.classList.remove("nav-aberta");

  // Dropdowns por clique, não por hover: hover não existe em toque, e um menu
  // que abre sozinho ao passar o mouse atrapalha quem só está indo pro link
  // seguinte. No mobile o CSS ignora isso e mostra os grupos já abertos, como
  // seções — menu dentro de menu em tela pequena é armadilha.
  const grupos = [...container.querySelectorAll(".nav-group")];
  const fecharGrupos = (exceto) => {
    for (const g of grupos) {
      if (g === exceto) continue;
      g.classList.remove("nav-group--aberto");
      g.querySelector(".nav-group__btn")?.setAttribute("aria-expanded", "false");
    }
  };
  for (const g of grupos) {
    const btn = g.querySelector(".nav-group__btn");
    btn.addEventListener("click", (e) => {
      e.stopPropagation();
      const abrindo = !g.classList.contains("nav-group--aberto");
      fecharGrupos(g);
      g.classList.toggle("nav-group--aberto", abrindo);
      btn.setAttribute("aria-expanded", String(abrindo));
    });
  }
  // No celular, a seção do item ativo já abre expandida (a gaveta mostra só
  // seções recolhíveis; o usuário vê onde está sem tocar em nada).
  if (window.matchMedia(MOBILE).matches) {
    for (const g of grupos) {
      if (g.classList.contains("nav-group--tem-ativo")) {
        g.classList.add("nav-group--aberto");
        g.querySelector(".nav-group__btn")?.setAttribute("aria-expanded", "true");
      }
    }
  }
  // Clique fora fecha. Sem isso o dropdown fica aberto atravessando a tela
  // seguinte — mesmo bug que o menu mobile já teve em 13/07/2026. Dentro da
  // gaveta mobile o clique em área vazia não deve recolher as seções.
  document.addEventListener("click", (e) => {
    if (window.matchMedia(MOBILE).matches && e.target.closest?.(".app-nav")) return;
    fecharGrupos(null);
  });
  document.addEventListener("keydown", (e) => {
    if (e.key === "Escape") {
      fecharGrupos(null);
      definirGaveta(false);
    }
  });

  container.querySelectorAll(".nav-link[data-path]").forEach((el) => {
    el.addEventListener("click", (e) => {
      e.preventDefault();
      // Fecha o menu mobile e os dropdowns ao navegar (13/07/2026) — sem isso,
      // o menu aberto atravessava pra tela seguinte, sobrando visível por cima
      // do conteúdo novo até o usuário fechar manualmente.
      definirGaveta(false);
      fecharGrupos(null);
      navigate(el.dataset.path);
    });
  });

  container.querySelectorAll("[data-logout]").forEach((el) =>
    el.addEventListener("click", () => signOut()),
  );

  // Atalho inline de edição do nome (perfil ainda não tem tela própria).
  // Vale para o nome da barra (desktop) e o da gaveta (mobile).
  const nameLabels = [...container.querySelectorAll("[data-edit-name]")];
  for (const nameLabel of nameLabels) {
    nameLabel.addEventListener("click", async () => {
      const { user, displayName } = getState();
      if (!user) return;
      const newName = window.prompt("Nome de exibição:", displayName || "");
      if (newName === null) return;
      const trimmed = newName.trim();
      if (!trimmed || trimmed === displayName) return;
      try {
        await updateDisplayName(user.id, trimmed);
        setState({ displayName: trimmed });
        nameLabels.forEach((n) => (n.textContent = trimmed));
      } catch (err) {
        window.alert("Erro ao salvar nome: " + (err.message || "desconhecido"));
      }
    });
  }
}

function escapeHtml(str) {
  const div = document.createElement("div");
  div.textContent = str;
  return div.innerHTML;
}
