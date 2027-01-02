# Changelog

- 2026-12-27: Mapa: removida a coluna Item (numeros do edital) das tabelas do edital; tabela Acertos por disciplina aceita linhas agrupadas (campo grupo na configuracao); Maranhao agrupa Auditoria Governamental + Controle Externo (migration 20261227100000, so exam_map_config).

- 2027-01-02: Caderno "Georreferenciamento" dentro da disciplina PNFL (sem concurso, edital ou Mapa) para o estudo de georreferenciamento e sensoriamento remoto. Corrige a migration 20270102100000, que criou por engano a disciplina "Topografia e Georreferenciamento"; a 20270102110000 remove essa disciplina (sem nenhuma referencia) e cria o caderno.
- 2027-01-01: Mapa (mapaPage.js): grupo do edital sem regra de nivel na configuracao (nivel nulo, sem diag. frio) passa a mostrar a soma dos itens, com os mesmos numeros que cada item exibe; antes aparecia "sem dado" (caso: Licitacao de obras, Maranhao). Nenhuma configuracao ou dado alterado; outros grupos sem nivel nao tem dado de item e seguem como estavam.
- 2027-01-01: Mapa do Maranhao: linha "Geografia e Historia do Maranhao" nao tinha disciplina ligada (sempre "sem dado"); separada em Geografia (3 q) e Historia (2 q, divisao estimada) nas tabelas Prioridade e Acertos por disciplina; disciplina Auditoria Interna (11 sessoes, 50 q, FCC) incluida na linha de Auditoria e controle (migration 20270101120000, so exam_map_config).
- 2026-12-28: Itaitinga: caderno "Funcoes Sintaticas dos Pronomes Relativos" ligado ao item 9 (migration 20261228160000). Etica (item 55) fica sem vinculo: nao ha caderno do Decreto 1171.
- 2026-12-28: Itaitinga: 76 vinculos topico x caderno em 36 dos 55 itens do edital (migration 20261228150000, so insert em exam_topic_question_sets); "Meu acerto" por item passa a usar sessoes dos cadernos ligados. Varios vinculos sao inferencia (mapa aprovado pelo usuario); Mesclados, Diagnostico frio e normas de Curitiba ficaram fora.
- 2026-12-28: Mapa de Itaitinga recebe a incidencia do TEC/IDIB por item do edital, assuntos fora do edital e pendencias (migration 20261228140000, so exam_map_config).
- 2026-12-28: Novo concurso Prefeitura de Itaitinga 2027 (IDIB, Engenheiro Civil, prova 21/03/2027): banca IDIB, concurso, disciplinas, 55 itens do edital e config do Mapa (migrations 20261228100000, 110000 e 120000, so linhas novas). Mapa: opcoes prio.soBanca (acerto so da banca; Maranhao liga pela 20261228130000) e prio.notaEscala; secoes "O que a banca mais cobra" e "fora do edital" mostram aviso quando nao ha dado do TEC (mapaPage.js).
- 2026-12-27: Mapa: Prioridade (Maranhao) ganha coluna "Pontos que tenho hoje" e linha Total com a soma da pontuacao (mapaPage.js; opcao prio.notaEsperada ligada pela migration 20261227130000).
- 2026-12-27: Mapa: Licitacoes e contratos na Prioridade passa a usar o acerto FCC de Direito Administrativo (50 questoes, 64%); migration 20261227140000, so exam_map_config.
- 2026-12-27: Mapa: tabela Prioridade mostra questoes a ganhar (pontos so como referencia) em vez de colunas separadas e, quando prio.notaEsperada e true, exibe a nota esperada (piso, central, teto); Maranhao liga a opcao (mapaPage.js + migration 20261227130000, so exam_map_config).
- 2026-12-27: Mapa: tabela Prioridade usa so acerto da FCC (sessoes de banca unica) e as gerais viram 5 linhas por materia (questoes estimadas pela proporcao do TEC); Licitacoes sem percentual fixo (mapaPage.js + migration 20261227120000, so exam_map_config).
- 2026-12-27: Mapa: tabela Prioridade passa a incluir as 30 gerais (um bloco, peso 0,111 por questao contra 0,133 das especificas); so exam_map_config (migration 20261227110000).
- 2026-12-27: Mapa: no computador, colunas de barra/numero das tabelas do edital (Cai na FCC e Meu acerto) nao quebram linha; antes o percentual caia embaixo da barra e as linhas ficavam altas (mapaPage.js, classe nw; celular continua quebrando).

- 2026-12-15: Historico: filtro de disciplina ganha a opcao "Todas as disciplinas (agrupado)", com os mesmos graficos (evolucao mensal e media movel semanal) somando todas as disciplinas.

- 2026-12-16: Auditoria D5/C2: removidas 2.400 sessoes sinteticas da conta de teste (migration remove_dados_sinteticos_conta_teste); removidos weightPage.js e adminDictionaryPage.js (codigo morto).

- 2026-12-16: Conferidos pelo efeito no banco os 6 arquivos de migration sem registro: todos aplicados (ver database/migrations/DIVERGENCIAS.md).

- 2026-12-16: Fase 5 (auditoria D4): tabela analysis_notes (RLS por usuario) com COPIA dos 14 laudos de user_parameters (conferidos: 14 de 14 identicos). Nada removido de user_parameters; remocao aguarda decisao.

- 2026-12-16: CSP (meta) em index.html e reset-password.html; regra de cobertura do Mapa extraida para utils/cobertura.js; 13 testes de unidade (tests/), SQL de regressao (tests/sql/regressao.sql), scripts/verificar-anon.mjs e workflow .github/workflows/verificar.yml (testes + sintaxe + anon, push e toda segunda).

- 2026-12-16: Regras alinhadas (auditoria D3, migration params_padrao_unico_e_fuso): padroes de parametros em param_default() (70/55) para quem nao tem linha propria; media_movel_semanal() por dia de Fortaleza; caderno_erros fora do % de acerto do Mapa (fica no volume/cobertura).

- 2026-12-16: Leitura paginada (utils/fetchAll.js) em Mapa, Edital, Prioridade, Revisar, Dashboard e Capacidade: a tela Prioridade (1.596 linhas) e o contador de situacao (1.596 cadernos) estavam limitados a 1.000 linhas.

- 2026-12-16: Frontend: supabase-js local em vendor/ (versao 2.120.0, sem CDN); escapeHtml unico em utils/html.js (escapa aspas: corrige injecao via atributos HTML) em 20 arquivos; migrations: DIVERGENCIAS.md e copias do registrado em _registrado_no_banco/, 0125 e 0127 substituidas pelo aplicado.

- 2026-12-16: Seguranca (migration seguranca_views_e_grants): 10 views passam a security_invoker (antes qualquer usuario logado via dados de outro), anon sem acesso a tabelas/views/funcoes, TRUNCATE/TRIGGER/REFERENCES removidos de authenticated, politicas RLS com papel authenticated; exportadas 37 migrations que existiam so no banco; docs atualizados.

- 2026-12-16: Documentacao completa em docs/ (arquitetura, modelo de dados, regras e parametros, seguranca, operacao e recriacao, roadmap) e relatorio de auditoria (docs/06): achados de seguranca (10 views sem security_invoker expostas a anon), migrations ausentes no repositorio, paginacao e regras divergentes; README reescrito. Nenhuma alteracao de codigo ou banco.

- 2026-12-16: Mapa, Cobertura do edital: removida a coluna 'Dominado' (confusa); ficam 'Já pratiquei' e 'Prática boa' com rotulos 'no assunto'; explicacao em Fontes e observacoes sem Wilson (mapaPage.js).

- 2026-12-16: Mapa: nomes curtos e diretos (Cobertura do edital, Acertos e horas, Acertos por disciplina, Prioridade, Edital especificas/gerais, Cai na banca fora do edital); colunas e cards encurtados (migration 20261216100000); textos longos (fontes, metodos, Wilson) movidos para o bloco recolhivel 'Fontes e observacoes'; barra mostra a porcentagem ao tocar ou passar o mouse (mapaPage.js).

- 2026-12-16: Mapa, blocos de cobertura/situacao: cobertura passa a ser por itens em todas as linhas (Total incluso; antes linhas ponderadas pelo TEC e Total por itens), com 'x de N itens'; peso pelo TEC vira uma frase abaixo; titulos e colunas reescritos para nao parecer percentual de acerto (mapaPage.js).

- 2026-12-15: Mapa: novo bloco "Onde estou: cobertura do edital" (estudado, com amostra, consolidado, por gerais/especificas/total, ponderado pela incidencia no TEC) e "Como estou e quanto estudei" (nivel, questoes e horas neste concurso, horas uteis ao edital). Cards "Meu nivel" e "Horas de estudo" removidos dos 3 Mapas (migration 20261215100000; concursoService.js e mapaPage.js).

- 2026-12-15: Mapa, tabela "Minha dedicacao e meu nivel": colunas Edital e Disciplina no painel viram uma so (disciplina em destaque, item do edital em cinza quando difere); barras de nivel voltam a aparecer no celular (finas, acima do numero) (mapaPage.js).

- 2026-12-14: Datas importantes (Dashboard): removido o aviso laranja "mesmo dia de outra data / perto de outra data" da lista de eventos (calendarioDatas.js, components.css).

- 2026-12-14: menu mobile (ate 640px) vira gaveta lateral: itens com icone SVG, item ativo com barra a esquerda, secoes recolhiveis, usuario e Sair no rodape, fundo escurecido e trava de rolagem. Desktop inalterado (navbar.js, components.css). Sem item "Pagina Inicial" na gaveta (o titulo da barra leva ao Dashboard).

- 2026-12-12: Mapas de Boa Viagem e Contagem padronizados pelo modelo do Maranhao (pos por item, cards nivel/horas/banca/prova/faltam); 82 vinculos de cadernos em itens de Contagem (migration 20261212140000).

## [Não lançado]

### Mapa ao vivo, vínculo de disciplinas e carga de editais (10/12/2026)

- Nova tela **Mapa** (`/mapa`, `mapaPage.js`) com a mesma estrutura e visual dos Mapas em HTML. Parte curada (textos, edital verticalizado, TEC, pendências) em `exam_map_config` (JSON por concurso, gerado por `Concursos/2027/_mapa_gerador/exportar_config_mapa.py`); parte viva (nível no painel, horas, questões da banca única, dias até a prova) vem do banco. Seletor de concurso dentro do Mapa; concursos já realizados não aparecem. Banca única e multibanca nunca se somam.
- Menu: "Revisar" saiu (rota `/revisar` e "Revisar agora" do Dashboard continuam), "Erros" saiu de Registros, sub-aba "Conteúdo" do Edital oculta. Rotas e dados intactos.
- Dashboard: layout dos cartões mantido como antes; cartões de Situação dos cadernos retirados. O seletor global de concurso foi testado e removido a pedido.
- Ajustes do mesmo dia: cartões do Dashboard em 3 colunas centralizadas; Nova Sessão só lista concursos ativos e futuros; banca atribuída a 12 sessões (simulados, provas e cadernos de erros) a partir do concurso; Maranhão sem Edificações (Anexo V não lista); 142 vínculos tópico x caderno em Boa Viagem (migrations `...174000`, `...175000`, `...176000`). Depois: 105 vínculos tópico x caderno no Maranhão (`...177000`); Comparativo por Banca inclui multibanca (`...178000`); Edital só lista concursos ativos e futuros; data de Boa Viagem corrigida para 17/01/2027.
- Migrations: `20261210170000_carga_edital_boa_viagem_maranhao.sql` (117 tópicos), `20261210171000_exam_topics_grupo_tec.sql`, `20261210172000_vinculo_disciplinas_e_inativa_curitiba.sql` (pesos: específicas = alto, gerais = baixo; Curitiba, Contagem e SP Águas inativos) e `20261210173000_exam_map_config.sql`.

### Dashboard — revisão de métricas (10/12/2026)
- Limites Wilson: consolidado 80 -> 70 e atenção 60 -> 55 (migration 20261210150000). Com 80 de piso, exigia ~83% de acerto bruto; nenhuma disciplina podia ser consolidada. Resultado: 3 consolidadas, 11 em atenção, 2 críticas. Calibragem sobre a distribuição do usuário, não meta de aprovação.
- "Disciplinas em estudo" passa a mostrar as disciplinas com sessão na janela de 28 dias ("7 de 16").
- Seção Estabilidade removida: oscilação de sessões de 12-20 questões com assuntos misturados não distingue ruído de consistência.
- Tendência por Disciplina: colunas Anterior e depois Recente; piso de 50 questões na janela anterior (abaixo disso: "base insuficiente").
- "Cadernos que mais mudaram" e "Retenção por Caderno" removidos (blocos de 5 a 20 questões, regressão à média); entra "Revisar agora" (Fila de Revisão, cadernos com 20+ questões).
- Capacidade (aba do Edital): `wilsonAlvo` deixa de ser 80 fixo e passa a ler o parâmetro `wilson_thresholds.consolidado` (70), o mesmo padrão da classificação.

### Fase 0 — Preparação
- Repositório criado com estrutura de pastas (database, frontend, tests, scripts, changelog).
- Projeto Supabase provisionado (região us-east-2, PostgreSQL 17).
- Convenções de branch e commit adotadas: `main` (estável), `develop` (integração), `feature/*`, `fix/*`, `docs/*`.

### Fase 1 — Banco e Segurança
- Schema criado: 12 tabelas (profiles, exam_boards, disciplines, exams, exam_disciplines, question_sets, questions, study_sessions, session_results, question_attempts, user_parameters, risk_rules) + 7 enums.
- Separação Catálogo (user_id nullable) vs. Pessoal (user_id obrigatório) aplicada via RLS em duas famílias de política.
- Superusuário: `profiles.is_admin`, protegido contra auto-promoção via trigger `protect_is_admin`.
- Trigger de auto-criação de `profiles` no cadastro (`handle_new_user`).
- RLS habilitado e políticas aplicadas nas 12 tabelas.
- Security Advisor: 2 achados corrigidos (função com search_path mutável; funções de trigger expostas como RPC); restam 2 aceitos (função interna do Supabase fora de escopo; `is_admin()` executável por `authenticated`, intencional — necessário para as políticas de catálogo).
- Performance Advisor: corrigido índice ausente (`questions.user_id`) e recriadas todas as políticas RLS com `(select auth.uid())` / `(select public.is_admin())` para evitar reavaliação por linha.
- Teste de isolamento com 2 usuários reais (@gmail.com e @hotmail.com): confirmado — cada conta só vê o próprio perfil; usuário comum bloqueado ao tentar criar registro global de catálogo (erro 42501 esperado); admin consegue criar registro global; usuário comum consegue criar registro pessoal. Nenhum dado de teste ficou no banco (transações revertidas).

### Fase 2 — Autenticação
- Frontend inicial: index.html, app.js, router.js (hash-based), auth.js (proteção de rota + checagem de is_admin), state.js.
- supabaseClient.js + authService.js (login, cadastro, logout, recuperação de senha).
- Tela de Login/Cadastro/Recuperação (loginPage.js) e placeholder de Dashboard (dashboardPage.js) para validar o fluxo ponta a ponta.
- 2 contas de teste criadas via Supabase Auth; trigger `handle_new_user` confirmado criando `profiles` automaticamente para ambas.
- fulanodetal@gmail.com promovida a `is_admin = true` (superusuário do catálogo).

### Fase 3 — Cadastros base
- Catálogo inicial aplicado (`database/seeds/0001_catalogo_inicial.sql`): 10 bancas, 12 disciplinas, 5 concursos (só nome do órgão — banca/ano/cargo a completar depois).
- Situação, Peso, Risco e Confiança da planilha V1 não foram migrados — eram legenda de valores possíveis, não dado por disciplina; Situação vive no Caderno (ainda não criado) e Peso vive em exam_disciplines (edital × disciplina), a preencher quando houver vínculo real.
- Tela de consulta do Catálogo (catalogPage.js) + navbar compartilhada entre telas autenticadas.

### Fase 4 — Registro de Estudos (em andamento)
- Decisão de 01/07/2026: registro agregado por caderno (não questão por questão). session_results só é criado para study_type com resultado mensurável (questao/simulado/discursiva); question_attempts fica sem uso por ora, sem quebrar o schema.
- studyService.js (createStudySession, hasMeasurableResult) e catalogService.createQuestionSet (caderno criado sob demanda: global se admin, pessoal se usuário comum).
- Tela "Nova Sessão" (studyFormPage.js) com campos condicionais por tipo de estudo, Erros calculado automaticamente (Questões − Acertos), e correção de fuso horário no campo Data (meio-dia local evita virar o dia anterior em UTC).
- Ajuste: `study_sessions.board_id` adicionado (migration 0021) — Banca selecionável na sessão independente de Concurso, para treinar no estilo de uma banca sem mirar edital específico.
- Ajuste: `study_sessions.status` adicionado (migration 0022) — faltava coluna para exclusão lógica (Doc. 16 exige "nunca apagar, só arquivar"; RN-009).
- router.js passou a suportar querystring simples (`#/sessoes/nova?id=...`), necessário para reaproveitar o formulário em modo edição.
- studyService.js expandido: listSessions (filtro por disciplina/status), getSessionById, updateStudySession (ajusta session_results conforme o tipo muda), setSessionStatus (arquivar/reativar).
- Tela "Sessões" (sessionsPage.js): lista com filtro por disciplina e status (ativas/arquivadas/todas), editar (reabre o formulário preenchido) e arquivar/reativar — sem exclusão física em nenhum momento.
- Decisão confirmada em 01/07/2026: status de `study_sessions` (ativo/inativo) é independente do status de `question_sets` (o caderno). Arquivar uma sessão não altera o caderno — status do caderno é decisão própria, feita na tela de Catálogo (ação ainda não construída).
- Decisão confirmada em 01/07/2026, vale para a Fase 5: toda view/função de métrica filtra `study_sessions.status = 'ativo'` — sessão arquivada nunca entra em Diagnóstico, Eficiência, Estabilidade ou qualquer outra métrica.

### Fase 5 — Camada Analítica (concluída)
- `get_user_param(user_id, key, default)`: parametrização centralizada (NEG-005) sem pré-popular `user_parameters` — cai no default embutido no código se o usuário não tiver sobrescrito nada.
- `wilson_lower_bound(correct, total)`: limite inferior de Wilson, z≈1,2816 fixo (80% de confiança bilateral, NEG-002). Validado com casos conhecidos (N=30/90% bruto → 80,78%, cruzando o corte 80% como o Doc. Único previa).
- `v_diagnostico_caderno` / `v_diagnostico_disciplina`: Wilson por caderno e soma bruta por disciplina, classificação preliminar/crítico/atenção/consolidado. Validado com dado real e isolamento RLS (0 linhas para o outro usuário).
- `v_janela_tendencia`: últimas 100/300 questões por disciplina, acumulando sessões inteiras (aproximação — Fase 4 é registro agregado, sem corte exato por questão).
- `media_movel_semanal(discipline_id)`: média móvel de 7 dias corridos do % de acerto diário, pulando dias sem estudo (não conta como 0%).
- `v_retencao_caderno` **(PROXY, decisão de 01/07/2026)**: a Retenção original do catálogo (3.2) exige `question_attempts` por questão individual — tabela com 0 linhas, não usada desde a Fase 4 (registro agregado). Reconstruir isso é inviável. Em vez de descartar a métrica, foi modelado um proxy real no nível do caderno: acerto médio por faixa de dias desde o último toque (qualquer tipo de estudo) naquele mesmo caderno. Documentado explicitamente como proxy, não como a métrica original.
- `eficiencia_caderno(dias)`: Eficiência Estrita (acertos/hora mensurável), Eficiência Global (acertos/hora total, inclui revisão/flashcard/leitura/videoaula) e Produtividade (questões/hora), por caderno. **[PENDENTE]** o limiar do que conta como "baixa" Eficiência Global (para o alerta condicionado a Situação Consolidando/Dominado) não está definido no catálogo original — não foi inventado um número; fica para a Fase 6 quando o dashboard precisar de fato exibir o alerta.
- `v_estabilidade_caderno`: desvio padrão / coeficiente de variação do % de acerto entre sessões, com gate de amostra (N≥30 sessões, parametrizável).
- `v_alerta_sessao`: última sessão mensurável de cada caderno vs. média das sessões anteriores (exclui a própria última sessão do cálculo da média).
- `v_calibracao_confianca`: confiança autodeclarada (sessão mais recente do caderno) vs. classificação Wilson real — regra literal do catálogo (excesso = "alta" + "crítico"/"atenção").
- `v_prioridade`: Peso (por edital) ao lado do Diagnóstico Wilson da disciplina (NEG-007). **[PENDENTE]** o catálogo não define uma fórmula única de combinação peso×Wilson em score de ranking — a view expõe os dois valores lado a lado, sem inventar essa fórmula.
- Tela **Peso** (`/pesos`, `weightService.js`) — antecipada da Fase 7 por decisão do usuário: sem peso real, a métrica Prioridade ficaria sem dado até a Fase 7 ter uma tela completa de parâmetros. Define `weight`/meta de acerto/questões esperadas por disciplina × concurso (`exam_disciplines`).
- Hardening: todas as views com `security_invoker = true`; todas as funções `SECURITY INVOKER` (nenhuma `SECURITY DEFINER` nova); `EXECUTE`/`SELECT` revogados de `anon`/`public`, concedidos só a `authenticated`. Validado com Security e Performance Advisors (nenhum achado novo) e com isolamento RLS real nas 10 views/funções novas (0 linhas para o segundo usuário de teste em todas elas).
- Migrations 0023 a 0030 (0027 é correção de ordenação da 0026, não uma métrica nova).
- Decisão de 01/07/2026: `weight_level` passa de 3 níveis (baixo/medio/alto) para binário (baixo/alto) — peso só serve para priorização (nunca pontuação, NEG-001), e 3 níveis tendiam a virar "todo mundo marca médio" (viés de tendência central). Migration 0031 recria o enum (0 linhas afetadas, tabela ainda vazia).
- `v_prioridade` recriada (migration 0032) com `peso_numerico_pct`: quando `expected_questions` está preenchido (edital publica distribuição real de questões por disciplina), esse número tem precedência sobre o rótulo alto/baixo — participação real calculada sobre o total de questões conhecidas do concurso. Sem `expected_questions`, o rótulo categórico continua sendo o sinal disponível.
- Atalho de Peso na Nova Sessão (`studyFormPage.js` + `weightService.getWeight`): ao escolher Concurso + Disciplina, se aquele par ainda não tem peso salvo, aparece um bloco inline para definir peso (e opcionalmente questões esperadas) sem sair da tela — resolve o risco de a Prioridade ficar muda por esquecimento, sem duplicar o campo em cada sessão registrada.
- Testado pelo usuário em 01/07/2026: tela de Peso (só Baixo/Alto) e atalho inline na Nova Sessão — "testado, deu certo".

### Fase 6 — Dashboard (concluída)
- `v_diagnostico_geral` (migration 0033): Wilson agregado de todas as disciplinas do usuário (soma bruta, mesmo princípio da 3.3) — alimenta o KPI de topo. Validado com dado real (235 questões, 166 acertos → Wilson 66,7%, "atenção") e isolamento RLS.
- `dashboardService.js`: getKpis (horas totais, sessões ativas, disciplinas em estudo, Diagnóstico geral), getRankingRisco (junta `v_diagnostico_disciplina` com `v_prioridade`, ordena por severidade — crítico > atenção > preliminar > consolidado — e Wilson crescente), getMediaMovelSemanal (RPC de `media_movel_semanal`), pickProximaAcao (seleção em JS: prioriza disciplinas com peso "alto", sem nenhuma cai para a pior classificação geral — não é uma fórmula estatística nova, só ordena o que o banco já calculou, TEC-006).
- Dashboard reconstruído (`dashboardPage.js`): KPIs, caixa de Próxima Ação, Ranking de Risco (tabela com badges de classificação e peso), gráfico de linha (Chart.js, via CDN — TEC-003) da Média Móvel Semanal (% do dia vs. média de 7 dias).
- Advisors rodados de novo após a nova view: nenhum achado novo.
- Testado pelo usuário em 01/07/2026: "deu certo" (após ajuste de sincronização do Dropbox — arquivo local demorou a atualizar, não era bug de código).

### Fase 7 — Histórico e Parâmetros (concluída)
- `v_evolucao_mensal`, `v_comparativo_banca`, `v_comparativo_concurso` (migration 0034): evolução por disciplina agregada por mês (médio/longo prazo, complementa a média móvel semanal da Fase 5); Wilson e volume por Banca e por Concurso (só sessões com `board_id`/`exam_id` informado). Validado com dado real (15 sessões com banca, 11 com concurso) e isolamento RLS.
- `historyService.js` + tela **Histórico** (`/historico`): seletor de disciplina com gráficos de Evolução Mensal (barra) e Média Móvel Semanal (linha, filtrada por disciplina via RPC); comparativos por Banca e Concurso em tabela.
- `parameterService.js` + tela **Parâmetros** (`/parametros`): formulário para sobrescrever os limiares Wilson (Consolidado/Atenção), N mínimos (Diagnóstico/Estabilidade), Janela de Tendência (curta/longa) e faixas de Retenção — grava em `user_parameters`, lido por `get_user_param()` (Fase 5) automaticamente em todas as views. Validado: override de `wilson_thresholds` para {85,65} refletido corretamente por `get_user_param()`.
- Matriz de Risco pessoal (Situação × Peso → ação recomendada) exposta na mesma tela — texto de `recommended_action` é escrito pelo próprio usuário, não inventado (pendência da Fase 5 resolvida por design, não por preenchimento automático).
- **Bug encontrado e corrigido antes de ir para produção**: `upsertRiskRule` usava `.upsert()`/`ON CONFLICT (user_id,learning_level,weight)`, mas o índice de unicidade de `risk_rules` para linhas pessoais é PARCIAL (`where user_id is not null`, migration 0012, necessário para coexistir com o índice global `where user_id is null`). Postgres rejeita `ON CONFLICT` sem o predicado parcial (erro 42P10) — o PostgREST/Supabase não expõe forma de incluir esse predicado no upsert. Corrigido com select-then-insert/update manual no `parameterService.js`, sem alterar o schema (o desenho de dois índices parciais continua correto). Validado com SQL simulando os dois caminhos (insert quando não existe, update quando existe).
- Advisors rodados de novo: nenhum achado novo.

### Fase 8 — Testes e Homologação (concluída)
Critérios de aceite verificados com SQL real (transações revertidas, nenhum dado de teste ficou no banco):
- **Integridade (RN-001/CA-008)**: `correct_total > questions_total` rejeitado (`session_results_correct_le_total_ck`); `questions_total ≠ correct_total + wrong_total` rejeitado (`session_results_totals_ck`); `duration_minutes` negativo rejeitado (`study_sessions_duration_minutes_check`). Confirmado que a integridade é garantida no banco, não só no frontend (TEC-006).
- **RLS — catálogo (admin vs. não-admin)**: não-admin bloqueado ao tentar inserir disciplina global (`user_id null` → erro 42501); admin consegue inserir normalmente. Ainda funcionando após todas as mudanças de schema das Fases 4–7 (board_id, status, weight_level binário, novas views).
- **RLS — isolamento pessoal (regressão completa)**: as 5 tabelas pessoais (study_sessions, session_results, question_attempts, exam_disciplines, user_parameters) + as 14 views/funções analíticas das Fases 5–7 testadas de uma vez com o segundo usuário de teste — 0 linhas visíveis em todas. Usuário principal confirmado enxergando os próprios dados normalmente nas mesmas consultas.
- **Parametrização (CA-007)**: override de `wilson_thresholds` gravado via tela Parâmetros confirmado refletido em `get_user_param()` (85/65 em vez do default 80/60).
- Security e Performance Advisors: mesmos 4 achados de sempre, nenhum novo (2 fora do escopo do schema do projeto — função interna do Supabase; 1 aceito de propósito — `is_admin()` executável por `authenticated`; 1 configuração de Auth — leaked password protection desabilitada, ajustável no painel do Supabase se o usuário quiser).
- Baseline (contado direto no banco via pg_tables/pg_views/pg_proc, não estimado): 35 migrations aplicadas (0000–0034), 12 tabelas (Fase 1), 12 views e 11 funções (mistura de analíticas das Fases 5–7 e auxiliares/triggers das Fases 1–2), 9 telas construídas (Login, Dashboard, Nova Sessão, Sessões, Catálogo, Peso, Histórico, Parâmetros — Perfil ainda não construída), Fases 0–8 concluídas e validadas com dado real.

### Fase 9 — Deploy (concluída do lado da implementação — checklist abaixo precisa de ação manual do usuário)
- `.github/workflows/deploy-pages.yml`: publica `frontend/` no GitHub Pages via Actions (`upload-pages-artifact` + `deploy-pages`) a cada push em `main` que toque a pasta `frontend/` — não precisa reestruturar o repositório (GitHub Pages "clássico" só serve `/` ou `/docs`, a versão via Actions aceita subpasta).
- Confirmado antes de habilitar: `config.js` só tem a chave `anon`/publishable (nunca `service_role`) — segura para expor publicamente, a segurança real é RLS (validada na Fase 8). `.gitignore` não deixa `.env`/segredo nenhum vazar.
- **[AÇÃO MANUAL — pendente do usuário]** No GitHub: Settings → Pages → Source = "GitHub Actions" (precisa ser trocado manualmente uma vez; não dá para automatizar essa configuração do repositório por API neste fluxo).
- **[AÇÃO MANUAL — pendente do usuário]** No Supabase: Authentication → URL Configuration → adicionar a URL do GitHub Pages (algo como `https://gustavosiebra.github.io/painel-metricas-v2/`) em Site URL/Redirect URLs. Sem isso, o link de recuperação de senha por e-mail redireciona para `localhost`, não para o site publicado.
- **Nota sobre backup (Doc. 25) no plano gratuito**: o plano free do Supabase não inclui backup automático diário nem point-in-time recovery (isso é só em planos pagos). Na prática, a proteção real do schema é o histórico de migrations no Git (0000–0034), não o Supabase. Para os dados (não o schema), não há backup automático — se isso preocupar, dá para agendar um `pg_dump` manual periódico, mas isso não foi implementado (fora do escopo combinado até aqui).
- **Monitoramento do plano gratuito**: verificar periodicamente o uso no painel do Supabase (Project Settings → Usage) — limites relevantes para uso pessoal: tamanho do banco, egress mensal, e pausa automática do projeto por inatividade prolongada (comum em projetos free tier).
- Checklist pós-deploy sugerido (a ser executado pelo usuário depois do primeiro deploy): login funciona via HTTPS público; cadastro/recuperação de senha chegam com o link correto; todas as 9 telas carregam sem erro de console; RLS continua isolando (repetir o teste dos 2 usuários, agora pela URL pública).

### Validação em uso real (01/07/2026) — bugs encontrados e corrigidos, ajuste de UX

- **Bug encontrado (teste real de recuperação de senha)**: o e-mail de recuperação chegava, mas a tela de nova senha nunca aparecia. Causa raiz: o Supabase Auth (fluxo implícito, padrão para link de e-mail) devolve o token de recuperação como fragmento de URL (`#access_token=...&type=recovery`), e o `redirectTo` apontava para `.../index.html#/reset-password` — como o navegador só reconhece o primeiro `#` de uma URL, o token do Supabase virava parte literal do "path" do roteador hash da SPA em vez de ser lido pelo `supabase-js`. A sessão de recuperação nunca era criada, e não havia rota `/reset-password` registrada no router para dar uma resposta clara. Causa confirmada contra a documentação oficial do Supabase (roteador hash é incompatível por design com o fluxo implícito de auth).
  - **Correção**: página estática dedicada `frontend/reset-password.html` + `frontend/js/resetPasswordEntry.js`, fora do roteador da SPA — o hash da URL nessa página é só o token do Supabase, sem colisão. `authService.js` (`requestPasswordReset`) atualizado para apontar `redirectTo` para essa página em vez da rota `#/reset-password`. Sintaxe validada; teste ponta a ponta com link novo pendente de confirmação do usuário.
- **NEG-016 (decisão de 01/07/2026)**: login continua por e-mail/senha (Supabase Auth nativo) — login por username foi avaliado e descartado: exigiria uma tabela pública de lookup username→e-mail, consultável antes mesmo da autenticação (superfície nova de enumeração de usuários) e uma consulta extra em toda tentativa de login, sem ganho real para um app de uso pessoal onde o próprio usuário já sabe seu e-mail. A queixa real era sobre o que aparecia na tela após o login (e-mail cru na navbar), não sobre o mecanismo de login — resolvida à parte (ver abaixo).
- **Nome de exibição na navbar**: `profiles.display_name` já existia no schema (Fase 1) mas nunca era capturado nem exibido. Migration `display_name_signup_capture` atualiza `handle_new_user()` para gravar o `display_name` enviado no cadastro (`supabase.auth.signUp({ options: { data: { display_name } } })`). `authService.js` ganhou `getProfile()` (is_admin + display_name numa consulta só) e `updateDisplayName()`. `loginPage.js` ganhou campo "Nome" no modo Cadastro. `navbar.js` agora mostra o nome de exibição (com fallback para e-mail em contas antigas sem nome) em vez do e-mail cru, com atalho de edição inline (clique no nome → prompt → grava via `profiles_update_own`, política já existente, sem RLS nova). Perfil (`/perfil`) continua fora do escopo combinado — este é um atalho mínimo, não a tela completa do roadmap original.
- **Ordenação em Sessões**: `sessionsPage.js` ganhou cabeçalhos clicáveis (Data, Disciplina, Tipo) com indicador ▲/▼, ordenando em memória sobre o que já foi carregado (sem nova consulta ao banco por troca de coluna/direção).
- **Peso — esclarecimento sobre Questões Esperadas**: adicionado texto de ajuda na tela `/pesos` explicando que o campo tem precedência sobre o rótulo Peso (alto/baixo) no cálculo de Prioridade quando preenchido (NEG-014) — a lógica já existia desde a Fase 5, só faltava a explicação na tela.
- **NEG-017 (decisão de 01/07/2026)**: quando o edital agrupa várias disciplinas do catálogo num único número de questões (ex.: TCE-SC/FGV dá só um total combinado para "Conhecimentos Específicos", que no seu catálogo é 4 disciplinas de Engenharia Civil separadas — Edificações, Obras Hídricas, Obras Rodoviárias, PNFL), a orientação é deixar `expected_questions` em branco nessas disciplinas e usar só o Peso alto/baixo para priorizar entre elas — a fórmula (migration 0032) já exclui do denominador as disciplinas sem número preenchido, então isso já funciona sem nenhuma mudança de código. Descartada a alternativa de dividir o total igualmente entre as disciplinas (ex.: 30 ÷ 4 = 7,5 cada) — inventaria uma precisão que o edital não fornece.
- **Cadernos históricos por banca (Índice do Caderno, TEC Concursos) — versão final, 4 bancas, hierarquia completa**: usuário forneceu planilhas do TEC com o índice hierárquico completo (todos os níveis, não só nível 1) de questões de Engenharia Civil de 4 bancas — Cebraspe (3425 questões), FCC (1315), Vunesp (2503, 2 excluídas por serem "Sem Classificação" — irrelevante dado o tamanho da amostra), FGV (2027), todas filtradas desde 2018.
  - **Achado corrigido antes de importar**: o código hierárquico (`01`, `02`, `02.01`...) não é estável entre bancas — cada arquivo só lista categorias com pelo menos 1 questão daquela banca, então os números são renumerados por arquivo (ex.: "Obras Portuárias" é código 16 no Cebraspe, 15 no FCC, ausente no Vunesp). Classificação corrigida para usar o **nome do tópico** (não o código), subindo até o ancestral de nível 1 dentro do próprio arquivo e comparando esse nome contra o mapeamento de disciplina — validado nas 4 planilhas, zero erro de classificação.
  - **Deduplicação**: 659 linhas (banca × tópico) correspondem a só 181 tópicos únicos (133 aparecem nas 4 bancas) — cadernos são banca-agnósticos (ex.: um único caderno "Poços", não quatro). Migration `cadernos_civil_181_topicos_unicos` recriou os cadernos do zero (apagou os 36 antigos, versão Cebraspe-only da rodada anterior — confirmado zero sessões de estudo os referenciando antes de apagar).
  - **Tabela nova `historical_question_stats`** (catálogo, RLS igual às demais): banca × caderno × quantidade × percentual × período × fonte, populada com as 659 linhas.
  - **Bug encontrado e corrigido por conta própria antes de apresentar o resultado**: a primeira versão da view somava a quantidade de TODOS os níveis da hierarquia (nó pai + filhos), inflando o total — no índice do TEC, o número do nó pai já inclui a contagem dos filhos, então somar os dois é contar a mesma questão várias vezes. Corrigido adicionando `is_leaf` (nó-folha, sem subitem) em `historical_question_stats`, recalculado a partir da estrutura original de cada planilha; a view agora soma só os nós-folha. Validado: soma por banca bate exatamente com o total de cada arquivo (Cebraspe 3425, FCC 1315, Vunesp 2501, FGV 2027 — conferido, não estimado).
  - View `v_peso_historico_civil` (security_invoker) resultante — % por disciplina dentro de cada banca, ex. FGV (banca do TCE-SC): Edificações 46,03%, PNFL 20,82%, Obras Rodoviárias 16,82%, Obras Hídricas 16,33%. Continua só como referência — não entra automaticamente em `v_prioridade` (NEG-007).
  - Recomendação dada ao usuário: repetir esse levantamento por banca específica de cada edital-alvo em vez de banca genérica, já que histórico de banca diferente dilui o sinal (já seguida — FGV é a banca real do TCE-SC).

---

## Fase 10 — Uso real, correções e novas ferramentas (03/07 a 28/07/2026)

> Seção reconstruída em 28/07/2026 a partir do histórico do Git (62 commits, `b4d329a`..`b5e4af2`). O changelog tinha parado em 02/07 — a partir daqui volta a ser atualizado junto das mudanças relevantes.
>
> **Convenção de commit adotada a partir de 19/07/2026** (`c9d34db` em diante): `tipo(escopo): assunto` no título (tipos: `feat`, `fix`, `style`, `revert`) e corpo explicando a **causa raiz e a decisão**, não só o que mudou. Commits anteriores a essa data seguem estilos mistos (`Fase 6-D: ...`, `Corrige ...`) e não foram reescritos — reescrever histórico já publicado exigiria `push --force`, risco alto para ganho estético baixo.

### Dashboard — construção e amadurecimento (03/07 a 08/07)
- Contadores de cadernos por Situação (Diagnóstico Wilson) e Produtividade/Eficiência (`ee4d838`, `0c245c3`).
- **Eficiência Global removida** (`91a8ddc`): misturava acerto com horas não mensuráveis (leitura, videoaula), viciando o número. Eficiência Estrita mantida.
- Fase 6-C a 6-F (`1469d1d`, `db45f86`, `4e67485`, `ef30e7b`): tendência semanal legível (blocos semanais em vez de ~400 pontos diários), janela de tendência exposta, acertos vs. erros por semana, horas por disciplina, curva de retenção, reorganização do dashboard por impacto de decisão e "Próxima Ação" em linguagem simples.
- Chart.js vendorizado localmente (`d3b7230`) — CDN bloqueado no ambiente do usuário.
- Retenção por Intervalo ocultada (07/07): a consulta tinha dado real (~12.700 questões), mas o % ficava quase idêntico em todas as faixas (55–61%), sem curva perceptível — nada a comunicar com o dataset atual. Código mantido, sem chamada.
- Piso de N (50 questões) na Tendência Semanal (`ab493af`) — semana com poucas questões não exibe %, para não distorcer o gráfico.
- Gráfico Horas por Tipo de Estudo (`dffaa29`).

### Catálogo e cadastro sob demanda (05/07 a 06/07)
- Cadastro sob demanda de Concurso/Banca/Disciplina direto em Nova Sessão (`53dc49b`), com validação de nome duplicado (`7f47efe`) — endurecida para ignorar acento, não só maiúscula/minúscula (`7e4b09e`), depois de achar "ALECE"/"Alece" duplicado 5× no banco.
- **Decisão de segurança revertida** (`43e40d5`): antes, item cadastrado por admin virava global e vazava para todo usuário novo. Agora **todos**, inclusive admin, criam item pessoal.
- Catálogo recriado para todo usuário com editar/apagar local; Dicionário Admin removido (`f089520`); Peso virou sub-aba do Catálogo e Configurações virou ícone na navbar (`d74bafd`).
- Cadernos só renderizam sob filtro (`58d7af3`) — a lista passa de 1.000 linhas.

### Correções de fluxo em Nova Sessão (11/07 a 15/07)
- Tipo de estudo reordenado antes de Disciplina e alfabetizado (`aa832d0`); passou a exigir seleção consciente em vez de cair num default acidental (`f44b657`).
- **Bug de submit silencioso** (`da39a22`): o campo Caderno ficava `required` e escondido (`display:none`) quando "Nenhuma disciplina específica" era escolhida — o navegador bloqueava o envio sem mostrar aviso nenhum; clicar em Salvar simplesmente não fazia nada.
- Flashcard dispensa disciplina obrigatória (`6bf5ce0`) — o usuário estuda pelo baralho raiz do Anki, intercalando disciplinas.
- Confiança autodeclarada: "Não informar" desabilitada quando o campo é obrigatório (`94047f4`).

### Metas de Estudo e Planejamento (15/07 a 16/07)
- Widget Metas de Estudo Semanal no Dashboard + nova aba Planejamento (concursos com datas, contador e valor de inscrição) (`850f306`).
- Indicador visual ao bater a meta (`ab5b54e`); toggle Horas/Questões restaurado com os dois gráficos sempre desenhados, para a Exportar Imagem revelar ambos via `onclone` (`88a4a48`, `e33bde7`).

### Mobile e identidade visual (16/07)
- Menu hamburguer abaixo de 640px (`f1e15de`), depois convertido em dropdown flutuante (`b8c3321`) — o menu inline empurrava a barra de usuário para dentro de si.
- Favicon, apple-touch-icon, ícones PWA e OG image de compartilhamento (`910836c`, `6ab2166`).
- **Causa raiz do "preciso arrastar a tela"** (`3dba83e`, `710b4a5`, `6ab2166`): item de flex sem `min-width:0` não encolhe além do maior conteúdo não-quebrável, então uma tabela larga em qualquer lugar esticava a página inteira; e o router não resetava o scroll ao navegar, levando o deslocamento de uma tela para a seguinte. KPI grid voltou a 2 colunas com `minmax(0,1fr)` em vez de teto fixo de 200px.

### Correções de data e semana (19/07)
- Fuso horário nas datas semanais corrigido e âncora unificada entre gráficos (`dfdeb6c`).
- **Semana civil passa a começar na segunda-feira** (`c9d34db`) em todos os blocos semanais (Metas, Tendência, Horas Semanais).
- Contador de Situação passa a contar só cadernos ativos (`a687286`) — evitava link para uma Prioridade vazia.

### Deploy e cache (19/07)
- **Cache-busting automático** (`8298d06`): site estático sem bundler mantinha JS/CSS em cache mesmo após deploy novo (a correção da semana civil não aparecia no celular). `scripts/inject-cache-version.mjs` roda no workflow e acrescenta `?v=<sha>` a toda tag e todo import local — só na cópia publicada, nunca no repositório. **Localhost não tem cache-busting**: em desenvolvimento, use recarregamento forçado ou "Disable cache" no DevTools.

### Gráficos no mobile (19/07)
- **Gráfico encolhia ao girar a tela e não voltava** (`99957f4`): o `<canvas>` não tinha container com altura própria, então cada resize recalculava o tamanho a partir de um pai que já havia encolhido no resize anterior — um laço que só diminuía. Wrapper `.chart-wrap` com altura fixa + `maintainAspectRatio:false` nos 7 gráficos.

### Login (25/07)
- Botão de mostrar/ocultar senha com ícone de olho (`2e15347`).

### Integridade de dados do catálogo (26/07)
- **Causa raiz de cadernos "invisíveis"** (`503b675`, `93247d3`): o PostgREST corta toda consulta em 1.000 linhas por padrão. Com 1.133 cadernos, tudo depois da posição 1.000 na ordem alfabética nunca chegava ao navegador — não aparecia no seletor, nem na busca, **e a checagem de nome duplicado não enxergava**, o que permitiu criar 3 cópias de "Vedações Constitucionais" sem aviso. `listQuestionSets` e `listSessions` passaram a paginar via `.range()`.
- Busca do Catálogo passou a ignorar acento (`aa1d3d9`) — digitar "vedacoes" não encontrava "Vedações".
- Cadernos arquivados saem do seletor e da checagem de duplicata (`b4d6d3d`).
- **Trava de unicidade no banco** (migração `unique_catalog_names`, mensagem amigável em `d782905`): índices únicos com `lower()` + `unaccent()` por dono em `question_sets` (por disciplina), `disciplines`, `exam_boards` e `exams`. A validação no cliente era furável por corrida entre abas e lista desatualizada; a garantia agora é atômica no Postgres.

### Registro de Erros T1–T7 (27/07)
- Nova tela **Erros** (`cf01b04`) implementando fechamento de erro por causa raiz: cada erro (ou chute/acerto inseguro) vira um registro com disciplina, caderno, banca, subtema, tipo T1–T7, causa, regra correta, gatilho e anotação.
- Ciclo de vida aberto → encerrado (encerrar exige ter acertado questão **nova** do mesmo ponto sabendo explicar a regra).
- Indicadores: erros em aberto, registrados/encerrados na semana, distribuição por tipo (30 dias), **reincidência por subtema** (o indicador-mestre) e vida média do erro encerrado.
- **Decisão de escopo**: anotação é texto simples + links, não editor rico — resumo elaborado pertence à teoria/Anki; o registro precisa ser seco para sobreviver como hábito. Não é repetição espaçada: memorização continua no Anki.
- Tabela `error_records` com RLS por usuário; serviço paginado desde o nascimento.

### Simulados e Provas (27/07 a 28/07)
- Nova tela **Simulados** (`a72eb05`) com **modelos de prova reutilizáveis**: todo edital de objetiva se reduz a "lista de blocos (questões, peso, mínimo)" — validado contra TCE-SC/FGV, padrão TJ (Gerais ×1 / Específicos ×3), Campina Grande (peso por disciplina) e Cebraspe (correção líquida).
- Registro de tentativa com **origem simulado × prova oficial** (treino vs. realidade), gerando automaticamente a sessão de estudo vinculada — sem digitação dupla.
- Métricas: nota ponderada, **pontos recuperáveis ponderados** (onde cada acerto adicional compra mais pontos da prova), habilitação simulada e evolução por modelo (provas oficiais destacadas na série).
- **v2** (`28be8f8`): blocos passam a ser (Módulo pré-cadastrado + Disciplina do catálogo, com cadastro sob demanda); habilitação virou **construtor de critérios acumuláveis** (escopo total/módulo/cada bloco × unidade questões/%/pontos), após pesquisa mostrar que edital real é multi-critério (TCE-SP: 12 questões nas Gerais **e** 36 nas Específicas). Nota de corte separada, por ser classificatória e emergente.
- Duração oficial da prova no modelo + **métrica de ritmo** (`aa8a66d`): min/questão usados vs. orçamento da prova.
- Edição completa do modelo no próprio formulário (`779a195`), substituindo prompts encadeados. Blocos com resultado registrado não podem ser removidos — o delete cascatearia nas tentativas antigas.
- "Simulado" desabilitado em Nova Sessão (`59b8330`) para não duplicar registro.

### Padronização visual (28/07)
- **Auditoria de larguras** (`f78393a`, `b5e4af2`): havia 7 larguras diferentes de card de formulário (420 a 820px) em 8 páginas e 6 larguras diferentes nos campos de filtro (160 a 240px). Substituídas por `.card--form` (largura única) e `.filters-row` (grade com colunas iguais, auto-fit); linhas de bloco/critério/tentativa em Simulados passaram a `.form-grid-row` com trilhas fixas.

### Dívidas conhecidas em aberto
- `CHANGELOG.md` ficou 25 dias sem atualização (03/07 a 28/07) — reconstruído aqui a partir do Git.
- 60 dos 80 commits (todos anteriores a 19/07) têm só título, sem corpo explicativo, e 52 não seguem `tipo(escopo):`. Não serão reescritos.
- `weightPage.js` e `adminDictionaryPage.js` permanecem no repositório sem uso (rotas removidas), sem risco.
- Correção do campo de data no iOS (`-webkit-appearance:none`) segue **sem validação em dispositivo real**.

- Comparativo por Banca: sessões com várias bancas somam na linha "Multibanca" existente (sem linha nova). Edital: select mostra só nome do concurso.

### Calendário de datas e menu enxuto (10/12/2026)
- Dashboard: KPIs reduzidos a 4 (Desempenho geral, Questões resolvidas, Horas estudadas, Acertos por hora) em 2x2, ao lado do calendário "Datas importantes" (pontos por evento, dias com 2+ eventos destacados, aviso "perto de outra data" a até 3 dias, "+ Minha data", marcar como feito).
- Nova tabela `exam_events` (migration 20261210180000): Maranhão (25 eventos, Anexo VII do edital FCC) e Boa Viagem (homologação, convocação, prova 17/01/2027).
- Menu: Nova Sessão, Mapa, Histórico, Registros (Sessões, Simulados) e Configuração (Planejamento, Catálogo, Edital, Parâmetros); ⚙ solto removido.
- TCE 2026: cadernos de erros passam a multibanca. Maranhão sem Edificações nas horas fora do edital (pendente de código).
- Cronograma de Boa Viagem substituído pelo retificado (Aditivo 01: inscrição até 17/12, boleto até 18/12, prova 17/01/2027, gabaritos, títulos, resultado) e Curitiba carregado do Anexo III do Edital Normativo 5/2026 (migration 20261210181000). Calendário lista só os eventos do mês exibido; KPIs coloridos; Configurações agrupadas em blocos.
- Mapa do Maranhão: horas de Edificações ignoradas na seção 6 (config horas.ignorar; migration 20261210182000).
- Dashboard: topo com altura fixa (KPIs alinhados e calendário do mesmo tamanho); lista rola; eventos passados saem da lista.
- Dashboard mobile: KPIs 2x2 acima e calendário abaixo em coluna única.
- Calendário: eventos feitos (taxados) saem da lista; ficam só como ponto cinza no dia.
- KPIs do Dashboard com estrutura idêntica (título, número, linha de apoio) para alinhar em qualquer tela.
- Cache: o deploy já injeta ?v=<sha>; ?v= manual revertido.
- docs/regras-de-trabalho.md: regra do ?v= (cache no celular), commit e cuidados com o banco.
- Mapa no celular: sem rolagem lateral (tabelas à largura da tela, barras ocultas, cards em 2 colunas).
- Mapa: botão Exportar HTML (arquivo único, CSS embutido, vetorial).
- Exportar HTML padronizado: Dashboard (substitui Exportar Imagem) e Mapa usam utils/exportarHtml.js (CSS embutido, gráficos como imagem, sem scripts).
- Exportar HTML: gráfico de Questões (escondido no toggle) agora sai desenhado; botão do Mapa na mesma linha do seletor, seletor estilizado.
- Exportar HTML: para a animação dos gráficos antes de capturar (barras do gráfico de Questões saíam vazias).
- Histórico: removido o bloco Transferência entre Concursos (view e serviço mantidos).
- Histórico: tabelas de comparativo com colunas de largura fixa (alinhadas entre si).
- Histórico: coluna Bruto nos comparativos e legenda do Wilson (limite inferior 90%).
- docs/regras-de-trabalho.md: formato do comando de commit (barras normais).
- 2026-12-11: TEC FCC 2020-2026 (6.021 q) aplicado ao Maranhao: exam_topics.tec_count e Mapa (migration 20261211190000).
- 2026-12-11: Maranhao: LGPD/governo digital e IA viram topicos proprios (posicoes 52 e 53; Geo/Hist MA passa a 54-59); itens Etica e Legislacao profissional entram em 'fora do edital' (migration 20261211200000).
- 2026-12-12: Mapa: card 'Pontos cegos' trocado por 'Horas de estudo' (live=horas em mapaPage.js; migration 20261212090000).
- 2026-12-12: Mapa: nivel por item do edital (coluna 'a registrar' passa a mostrar acertos/questoes dos cadernos vinculados em exam_topic_question_sets); itens ganham 'pos' (migration 20261212100000); concursoService.getMapaConcurso devolve porTopico.
- 2026-12-12: MA: 11 cadernos estudados vinculados a itens do edital (migration 20261212110000).
- 2026-12-12: Mapa MA: pendencias atualizadas (migration 20261212120000).
- 2026-12-12: Contagem/MG (IBGP) reativado: status ativo, 44 topicos do edital 516, 3 eventos e Mapa (migration 20261212130000); mapaPage aceita 'mult' por linha na tabela de prioridade.

- 2026-12-18: Calendario Datas importantes: ao clicar num dia, a lista passa a mostrar todos os eventos daquele dia, inclusive os feitos (ponto cinza) e os ja passados (antes a lista os escondia e dizia "Nenhuma data neste dia"). Boa Viagem: metadados do exame e config do Mapa atualizados com o Aditivo 01 (migration exam_map_config_boa_viagem_aditivos).

- 2026-12-18: Nova disciplina "Auditoria Interna" com 34 cadernos (um por assunto folha da arvore TEC "Auditoria Privada", filtro FCC; 838 questoes nas folhas) - migration disciplina_auditoria_interna. Ainda sem vinculo com topicos do edital (exam_topics).
- 2026-12-18: Auditoria Interna vinculada ao Maranhao SEAD/STC 2027 (exam_disciplines, peso alto) e 24 dos 34 cadernos ligados a 1 topico de Auditoria cada (migration vincula_auditoria_interna_maranhao); 10 cadernos sem item do edital ficam sem vinculo.
- 2026-12-19: Registrado treino de discursiva PERT-CPM (VUNESP 2025, MPE-SP): sessao com nota estimada 6,2 (score_is_estimate), observacao do que errou e como melhorar e 4 registros no Caderno de erros (T1, T2, T4, T6); duracao nao informada (gravada 0). Migration discursiva_pert_cpm_vunesp_mpesp.
- 2026-12-19: Registrado treino de discursiva NBASP 100 / tipos de auditoria (Sensei S01, TCE/Alfa): sessao de 69 min, nota estimada 6,5 (score_is_estimate), observacao com acertos, erros, como melhorar e padrao recorrente nas 2 discursivas, 5 registros no Caderno de erros (T2 x3, T4, T6) e notas por quesito em metadata. Migration discursiva_nbasp100_tipos_auditoria.
- 2026-12-19: Duracao da discursiva PERT-CPM atualizada de 0 para 20 min (informada pelo usuario). Migration file discursiva_pert_cpm_duracao.
- 2026-12-20: Incluídos no painel os cadernos de Informática FCC do Maranhão (4 PDFs do TEC, 676 questões): 13 cadernos na disciplina Informática (12 por assunto + 1 de triagem sem vínculo), 12 ligados a um tópico de Informática do Maranhão cada, e 1 tópico novo (Hardware, armazenamento e equipamentos de rede, posição 54). Migration cadernos_informatica_fcc_maranhao.

- 2026-12-25: Mapa Maranhao: 11 cadernos ja estudados vinculados a itens do edital (migration ma_vinculos_cadernos_extra). Cadernos de outros concursos e sem item adequado nao foram vinculados.

- 2026-12-25: Maranhao itens 1-9 (auditoria): tec_count recalculado com o caderno TEC de 923 questoes (so edital e norma vigente, 2020-2026; migration ma_tec_count_auditoria_base_923).

- 2026-12-25: Mapa Maranhao (exam_map_config): itens de auditoria pela base TEC de 923 q (309 q 2020-2026, NBC TA/TI dentro do edital); den 280 -> 485; prioridade e caixa "Fora do edital" ajustadas (migration ma_mapa_config_auditoria_base_923).

- 2026-12-25: Maranhao, Lingua Portuguesa: criados 7 itens do edital que faltavam (ortografia e acentuacao, morfossintaxe, formacao de palavras, sinonimia e antonimia, pronomes, flexao nominal, contexto historico e intertextualidade) e ligados 52 cadernos do catalogo; itens 60-66 no Mapa (migration ma_portugues_itens_edital_faltantes).

- 2026-12-25: Maranhao, Portugues: incidencia TEC (2020-2026) preenchida nos itens novos 60-65 (migration ma_portugues_itens_novos_incidencia_tec).
- 2026-12-25: Maranhao: revisao edital x painel (itens 67-72 novos, Hardware 54->73, renomeacoes, 3 vinculos) - migration 20261225170000.
- 2026-12-25: Maranhao: incidencia TEC dos itens 70 e 72 (3 cada); 67/68/69/71 sem dado - migration 20261225180000.
- 2026-12-26: Maranhao: incidencia de Geografia e Historia do Maranhao (237 q, todas as bancas; FCC 32) nos itens 54-59 - migration 20261226100000.
- 2026-12-26: Maranhao: disciplinas Geografia/Historia do Maranhao, 6 cadernos vinculados aos itens 54-59 e nivel no Mapa - migration 20261226110000.
