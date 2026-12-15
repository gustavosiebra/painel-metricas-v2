# Modelo de dados

Fonte: catálogo do banco consultado em 15/12/2026 (24 tabelas, 32 views, 13 funções, 7 tipos enumerados). Definição exata de cada objeto: consulte o banco ou a migration indicada; este documento descreve **finalidade e relações**. Onde a descrição da finalidade vem do nome do objeto e não da leitura da definição, está marcado "(pelo nome)".

## Duas naturezas de tabela

- **Catálogo** — `exam_boards`, `exams`, `disciplines`, `question_sets`, `questions`, `risk_rules`, `historical_question_stats`. Coluna `user_id` **nula** = registro global (legível por todos os logados; só admin cria); `user_id` preenchido = registro pessoal. Políticas: SELECT = globais + próprios; INSERT = próprio, ou global se `is_admin()`; UPDATE/DELETE = próprios (em `questions`, `risk_rules` e `historical_question_stats` o admin também altera globais).
- **Pessoal** — todo o resto. `user_id` obrigatório; política única "só a própria linha" (`user_id = auth.uid()`).

Hoje: globais = 11 bancas e 15 disciplinas; nenhum concurso nem questão global.

## Diagrama (relações principais)

```
profiles(id=auth.users.id) ─ is_admin, display_name, timezone, preferences
exam_boards ──< exams ──< exam_disciplines >── disciplines
     │            │ \                              │
     │            │  └──< exam_topics (edital) ────┘   (exam_topics.parent_id = árvore)
     │            │          │
     │            │          └──< exam_topic_question_sets >── question_sets (cadernos)
     │            ├──< exam_events (cronograma)             │
     │            └──< exam_map_config (JSON do Mapa)       ├──< questions ──< question_attempts
     │                                                      │
study_sessions ── exam_id, discipline_id, question_set_id, board_id
     │  ├──< session_results (1:1, totais de questões)
     │  ├──< study_session_boards (bancas extras: multibanca)
     │  ├──< question_attempts
     │  └──< error_records
exam_templates ──< exam_template_blocks, exam_template_rules, exam_attempts ──< exam_attempt_blocks
user_parameters (chave/valor por usuário)   risk_rules (Situação × Peso → ação)
historical_question_stats (incidência histórica por banca × caderno)
```

## Tabelas

### Identidade
**`profiles`** — `id` (= `auth.users.id`), `display_name`, `timezone`, `preferences jsonb`, `is_admin`, `updated_at`. Criada por trigger `on_auth_user_created → handle_new_user()` no cadastro. `is_admin` só muda se quem altera já for admin (trigger `protect_is_admin`).

### Catálogo
**`exam_boards`** (bancas: FAFIPA, FCC, CETREDE, IBGP, IBAM, "Multibanca"…) · **`exams`** (concurso: `board_id`, `year`, `role`, `area`, `exam_date`, `registration_date`, `fee_amount`, `status`) · **`disciplines`** (`name`, `category`, `status`) · **`question_sets`** (**caderno**: conjunto de questões de uma disciplina/concurso; `learning_level`, `source`) · **`questions`** (questões individuais; `statement_hash`, `external_id`) · **`risk_rules`** (`learning_level` × `weight` → `risk` + `recommended_action`) · **`historical_question_stats`** (`board_id`, `question_set_id`, `quantidade`, `percentual`, `periodo`, `fonte`, `is_leaf`: quantas questões da banca caíram em cada assunto/caderno).

### Preparação por concurso
**`exam_disciplines`** — disciplina dentro de um concurso: `weight` (`baixo|alto`), `target_accuracy`, `expected_questions` (nº de questões esperado). **`exam_topics`** — edital (conteúdo programático): `position` (ordem estável dentro do concurso), `name`, `parent_id`, `discipline_id`, `expected_questions`, `tec_count` (quantas questões da banca no TEC, usado como peso), `grupo`, `notes`. **`exam_topic_question_sets`** — vínculo tópico ↔ cadernos (um caderno pode servir a vários tópicos; 79 casos hoje). **`exam_events`** — cronograma (`event_date`, `event_date_end`, `tipo`, `title`, `status`, `source`). **`exam_map_config`** — um JSON por concurso (`config jsonb`) que descreve o Mapa; formato em `03-regras-e-parametros.md`.

### Estudo
**`study_sessions`** — uma linha por sessão: `occurred_at`, `study_type`, `duration_minutes`, `exam_id`, `discipline_id`, `question_set_id`, `board_id`, `self_confidence`, `status` (`ativo|inativo`; "arquivar" = `inativo`), `metadata`. **`session_results`** — totais da sessão (`questions_total`, `correct_total`, `wrong_total`, `new_questions`, `review_questions`, `score`, `peer_correct_pct`, `difficulty_pct`); constraint implícita verificada: acertos + erros = total (0 violações). **`study_session_boards`** — bancas adicionais da sessão (sessão multibanca). **`question_attempts`** — tentativa por questão (`is_correct`, `contact_type`: `primeira_tentativa|revisao`, `time_seconds`); 1.294 linhas, uso menor que o agregado por sessão. **`error_records`** — ficha de erro por causa raiz (`subtema`, `tipo`, `causa`, `regra`, `gatilho`, `status`).

### Simulados
**`exam_templates`** (modelo de prova: `scoring_mode`, `min_total_pct`, `cutoff_score`, `duration_minutes`) → **`exam_template_blocks`** (blocos: nº de questões, peso, `min_pct`, `module`) e **`exam_template_rules`** (regras de eliminação por escopo/valor) → **`exam_attempts`** (tentativa: `origem`, `duration_minutes`, `session_id`) → **`exam_attempt_blocks`** (acertos/erros por bloco).

### Configuração
**`user_parameters`** — `key`, `value jsonb`, `scope` (hoje só `global`). Lida por `get_user_param(user_id, key, default)`. Contém também laudos (D4 da auditoria). Catálogo de chaves em `03-regras-e-parametros.md`.

**`analysis_notes`** (nova em 16/12/2026) — `key`, `scope`, `value jsonb`, `source_updated_at`; RLS por usuário. Recebeu a cópia dos 14 laudos que também seguem em `user_parameters` até haver decisão (D4).

## Tipos enumerados

| Tipo | Valores |
|---|---|
| `study_type` | questao, simulado, discursiva, revisao, flashcard, leitura, videoaula, caderno_erros, correcao_ativa, prova_oficial |
| `learning_level` | novo, aprendendo, consolidando, dominado, critico |
| `weight_level` | baixo, alto |
| `risk_level` | muito_baixo, baixo, medio, alto, muito_alto |
| `confidence_level` | baixa, media, alta |
| `contact_type` | primeira_tentativa, revisao |
| `record_status` | ativo, inativo |

Tipos de estudo **mensuráveis** (entram em % de acerto): `questao, simulado, prova_oficial, discursiva`, nas views SQL e no Mapa. O Mapa conta também `caderno_erros` no volume de questões (cobertura), não no acerto.

## Views (32)

Todas devem ser `security_invoker = true`. **Dez não são** (S1 da auditoria).

| Grupo | Views | Finalidade |
|---|---|---|
| Diagnóstico | `v_diagnostico_disciplina`, `v_diagnostico_caderno`, `v_diagnostico_geral` | Questões, acertos, **Wilson** e classificação por disciplina/caderno/geral |
| Tendência e estabilidade | `v_janela_tendencia`, `v_janela_tendencia_caderno`, `v_estabilidade_disciplina`, `v_estabilidade_caderno`, `v_evolucao_mensal`, `v_alerta_sessao` | Janelas de questões recentes × anteriores; desvio entre sessões descontado o acaso; evolução mensal |
| Prioridade e revisão | `v_prioridade`, `v_prioridade_caderno`, `v_fila_revisao_caderno`, `v_retencao_caderno`, `v_recorrencia_caderno`, `v_transferencia_caderno`, `v_calibracao_confianca` | Peso numérico por concurso; fila de revisão (`dias_sem_estudar`, reencontro); retenção por faixa de intervalo; recorrência na banca; calibração de confiança (pelo nome) |
| Comparativos | `v_comparativo_banca`, `v_comparativo_concurso`, `v_desempenho_relativo` (+`_disciplina`, `_semana`), `v_peso_historico` | Acerto por banca (com tratamento de multibanca) e por concurso; desempenho em relação a pares; peso histórico por assunto |
| Edital | `v_edital_cobertura` | Por tópico: questões, acertos, Wilson, última data, `situacao`, rateio entre tópicos que compartilham caderno |
| Erros e simulados | `v_caderno_de_erros`, `v_erros_sem_ficha`, `v_erros_simulados`, `v_reteste_questoes`, `v_reteste_resumo`, `v_simulados_por_unidade`, `v_questoes_por_unidade`, `v_tec_questoes`, `v_tec_resumo` | Cadernos de erros e reteste; questões do TEC feitas; simulados por unidade do edital (estas 9 e `v_edital_cobertura` são as 10 **sem** `security_invoker`) |

Definições lidas para esta documentação: `v_diagnostico_disciplina`, `v_estabilidade_disciplina`, `v_janela_tendencia`, `v_fila_revisao_caderno`, `v_comparativo_banca`, `v_prioridade`. As demais estão descritas pelo nome e pelo arquivo de migration onde nasceram (`grep -l "create.*view.*v_nome" database/migrations`).

## Funções

| Função | Tipo | Finalidade |
|---|---|---|
| `wilson_lower_bound(acertos, total, z=1.2816)` | imutável | Limite inferior do intervalo de Wilson (confiança unilateral de ~90%), em % com 3 casas; nulo se total = 0 |
| `classify_diagnostico(wilson, n, min_n, limiar_consolidado, limiar_atencao)` | imutável | `preliminar` (n < min_n), `consolidado`, `atencao`, `critico` |
| `classify_gap_bucket(dias, buckets)` | imutável | Faixa de intervalo entre sessões (usa `retencao_buckets`) |
| `get_user_param(user, chave, default)` | estável | Lê `user_parameters` (escopo `global`); sem linha, usa `param_default(chave)` e só então o default do chamador |
| `param_default(chave)` | imutável | Padrões de `wilson_thresholds` (70/55), `diagnostico_min_n` e `estabilidade_min_n` (30), `janela_tendencia` (100/300); nulo para as demais |
| `media_movel_semanal(discipline_id?)` | estável | % de acerto por dia (fuso America/Fortaleza) e média móvel de 7 dias |
| `eficiencia_caderno(dias?)` | estável | Acertos/hora e questões/hora por caderno (estrita: só tipos mensuráveis; global: todas as horas) |
| `immutable_unaccent(text)` | imutável | `unaccent` utilizável em índices |
| `is_admin()` | `SECURITY DEFINER` | `profiles.is_admin` do usuário atual; usada nas políticas |
| `admin_list_users()` | `SECURITY DEFINER` | Lista usuários (só admin) |
| `handle_new_user()`, `protect_is_admin()`, `set_updated_at()` | gatilho | Criação de perfil; proteção de `is_admin`; carimbo `updated_at` |
| `rls_auto_enable()` | gatilho de evento | Liga RLS em tabelas novas em `public` |

## Convenções de dados

- Datas/horas: `timestamptz` em `occurred_at`; o banco roda em UTC e as agregações por dia usam `America/Fortaleza`.
- "Arquivar" nunca apaga: `status = 'inativo'`. Consultas devem filtrar `status = 'ativo'` e `user_id`.
- Dados sintéticos: `metadata.synthetic_test_data = true` (2.400 sessões do usuário `ab9deffc…`).
- `exam_topics.position` é a chave estável que liga o edital ao JSON do Mapa (`pos`); não renumerar.
