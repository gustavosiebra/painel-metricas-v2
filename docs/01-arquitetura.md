# Arquitetura

Aplicação web pessoal para acompanhar estudo para concursos: registra sessões de estudo e resultados de questões, calcula indicadores por disciplina/caderno/concurso e mostra o que estudar a seguir.

Estado verificado em 16/12/2026 (ver `06-auditoria-2026-12-16.md` para o que está pendente).

## Visão geral

```
Navegador (SPA estática)                     Supabase (projeto acejxzfrrlhhnxlzromf, us-east-2)
┌──────────────────────────┐   HTTPS/REST    ┌─────────────────────────────────────┐
│ frontend/                 │ ──────────────▶ │ Auth (e-mail + senha)               │
│  index.html + ES modules  │  chave anon     │ PostgREST → tabelas e views `public`│
│  router por hash (#/...)  │ ◀────────────── │ Postgres 17: RLS, views, funções    │
└──────────────────────────┘                 └─────────────────────────────────────┘
         ▲
         │ publicado por GitHub Actions (push em main → GitHub Pages)
   repositório GitHub (código + migrations + docs)
```

- **Sem servidor próprio.** Toda regra roda no navegador (JS) ou no banco (SQL: views e funções). Não há API intermediária.
- **Sem build.** HTML/CSS/JS puros, módulos ES nativos. Único passo de build: `scripts/inject-cache-version.mjs` acrescenta `?v=<sha>` aos imports na cópia publicada (o repositório nunca leva `?v=`).
- **A segurança é a RLS do Postgres.** A chave `sb_publishable_…` em `frontend/js/config.js` é pública por desenho; o que protege os dados são as políticas por `user_id`. Detalhes e falhas conhecidas em `04-seguranca.md`.

## Stack

| Camada | Tecnologia | Observação |
|---|---|---|
| Banco | PostgreSQL 17 (Supabase) | Extensões: `unaccent` (função `immutable_unaccent`) |
| Autenticação | Supabase Auth | E-mail + senha, recuperação de senha por e-mail |
| Frontend | HTML + CSS + JavaScript (ES modules) | Sem framework |
| Cliente Supabase | `@supabase/supabase-js` 2.120.0 | Local em `frontend/vendor/` desde 16/12/2026 (antes: `esm.sh`, S4) |
| Gráficos | Chart.js 4.4.4 | Local em `frontend/vendor/` |
| Exportar imagem | html2canvas 1.4.1 | Local em `frontend/vendor/` |
| Hospedagem | GitHub Pages | Publica a pasta `frontend/` |
| CI/CD | GitHub Actions (`deploy-pages.yml`) | 2 jobs: build e deploy |

## Estrutura do repositório

```
.github/workflows/deploy-pages.yml   publicação no Pages
changelog/CHANGELOG.md               histórico (mais recente no topo)
database/migrations/                 SQL aplicado no Supabase (ver 05 e auditoria D1/D6)
docs/                                esta documentação
frontend/
  index.html, reset-password.html, manifest.json (PWA)
  css/                               base, layout, components, print
  js/
    app.js                           registra rotas e inicia auth + router
    router.js                        roteador por hash
    auth.js, state.js                sessão e estado global mínimo
    supabaseClient.js, config.js     cliente e chave pública
    services/                        acesso a dados (uma responsabilidade por arquivo)
    pages/                           uma tela por arquivo
    components/                      navbar (gaveta no celular), calendário de datas
    utils/                           formatação (%), exportação HTML
  vendor/                            Chart.js, html2canvas
scripts/                             cache-busting e destravar Pages
tests/                               vazio (C1)
```

## Telas (rotas)

| Rota | Arquivo | Para que serve |
|---|---|---|
| `#/login` | `loginPage.js` | Entrar, criar conta, recuperar senha |
| `#/dashboard` (e `#/`) | `dashboardPage.js` | KPIs, ranking de risco, próxima ação, tendência semanal, eficiência |
| `#/sessoes/nova` | `studyFormPage.js` | Registrar ou editar sessão de estudo (agregado por sessão) |
| `#/sessoes` | `sessionsPage.js` | Consultar, filtrar, editar, arquivar sessões |
| `#/historico` | `historyPage.js` | Evolução mensal por disciplina e comparativo por banca e por concurso |
| `#/prioridade` | `priorityPage.js` | Cadernos ordenados por prioridade de estudo |
| `#/revisar` | `filaPage.js` | Fila de revisão condicional |
| `#/erros` | `errorsPage.js` | Registro e gestão de erros por causa raiz |
| `#/simulados` | `simuladosPage.js` | Modelos de prova (templates), tentativas, notas e regras de corte |
| `#/edital` | `editalPage.js` | Conteúdo programático por concurso e cobertura por tópico |
| `#/mapa` | `mapaPage.js` | Mapa de Estudo ao vivo por concurso (ver `03`) |
| `#/planejamento` | `planningPage.js` | Datas de inscrição/prova, valor, calendário de eventos |
| `#/catalogo` | `catalogPage.js` | Concursos, bancas, disciplinas, cadernos e pesos |
| `#/parametros` | `parametersPage.js` | "Configurações": limiares, janelas, metas |

Código sem rota: `weightPage.js` (rota `/pesos` removida em 05/07/2026; lógica passou para o Catálogo) e `adminDictionaryPage.js` (nenhum import o referencia).

Proteção de rota: `auth.js` redireciona para `#/login` quando não há sessão. É só experiência de uso; a barreira real é a RLS.

## Camada de serviços

| Serviço | Responsabilidade |
|---|---|
| `authService` | login, cadastro, recuperação, `getProfile` (`is_admin`, `display_name`) |
| `studyService` | CRUD de sessões e resultados; exportação paginada |
| `dashboardService`, `capacidadeService`, `historyService` | indicadores e séries para Dashboard e Histórico |
| `catalogService`, `weightService`, `priorityService` | catálogo, pesos, prioridade |
| `editalService`, `concursoService` | edital, cobertura, dados agregados do Mapa, concurso ativo (`localStorage`) |
| `filaRevisaoService`, `errorService`, `simuladoService` | revisão, erros, simulados |
| `parameterService` | `user_parameters` e `risk_rules`; defaults de limiares |
| `eventosService` | `exam_events` (cronograma) |

Regra do projeto (princípio do Doc. 17, anotado nos arquivos): componentes de interface **não** acessam o banco diretamente; tudo passa por `services/`.

## Onde cada regra vive

| Tipo de regra | Local | Exemplo |
|---|---|---|
| Estatística e classificação | Banco (SQL) | `wilson_lower_bound`, `classify_diagnostico`, views `v_diagnostico_*` |
| Parâmetros | `user_parameters` (+ default no SQL e em `parameterService`) | `wilson_thresholds`, `janela_tendencia` |
| Montagem do Mapa | Frontend (`mapaPage.js`) + JSON em `exam_map_config` | cobertura por itens, prioridade por ganho |
| Edital e vínculos | Tabelas `exam_topics`, `exam_topic_question_sets` | tópico ↔ cadernos |

A duplicação e as divergências entre essas camadas estão em D3 da auditoria.

## Decisões de projeto registradas no código

- Porcentagem sempre com duas casas na maior parte das telas (`utils/format.js`); o Mapa usa 0 casas por escolha de leitura.
- Semana civil começando na segunda-feira (correção de 19/07/2026 no `dashboardService`).
- Deploy em 2 jobs por causa do erro "Multiple artifacts named github-pages" (ver `runbook-deploy-pages.md`).
- Cache-busting automático no deploy; proibido escrever `?v=` à mão (`regras-de-trabalho.md`).
- Layout do celular (≤ 640 px): menu em gaveta; desktop mantém a barra superior.
