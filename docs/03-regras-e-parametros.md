# Regras de negócio, métricas e parâmetros

Tudo aqui foi conferido contra o código ou o banco em 16/12/2026. Itens que são interpretação minha estão marcados "inferência".

## 1. Unidade básica

Uma **sessão de estudo** (`study_sessions`) tem tipo, duração, disciplina, caderno, concurso e banca. Quando é de questões, tem um **resultado agregado** (`session_results`: total e acertos). O painel trabalha com **totais por sessão**, não com cada questão (a tabela `question_attempts` existe, mas o uso principal é agregado).

Entra no cálculo de acerto apenas sessão com `status = 'ativo'` e tipo **mensurável** (`questao, simulado, prova_oficial, discursiva`). Horas contam para todos os tipos. `caderno_erros` (revisão de questões já erradas) conta no **volume** de questões e na cobertura do Mapa, mas **não** no % de acerto (decisão de 16/12/2026, D3).

## 2. Intervalo de Wilson (confiabilidade do acerto)

O % bruto engana com poucas questões (3 de 3 = 100%). O painel usa o **limite inferior do intervalo de Wilson**:

```
p = acertos / total
wilson = ( p + z²/(2n) − z·√( (p(1−p) + z²/(4n)) / n ) ) / ( 1 + z²/n ) × 100
z = 1,2816   (confiança unilateral ≈ 90%; é "a pior hipótese razoável")
```

Implementações: SQL `wilson_lower_bound()` (fonte de verdade) e cópia em `mapaPage.js` (ainda calculada, mas sem exibição desde que a coluna "Dominado" saiu). Exemplo verificado no banco: 242 acertos em 378 questões (64,0% bruto) → Wilson 60,8%.

## 3. Classificação do diagnóstico

`classify_diagnostico(wilson, n, min_n, limiar_consolidado, limiar_atencao)`:

| Condição | Classe |
|---|---|
| n < `diagnostico_min_n` | `preliminar` (amostra pequena) |
| Wilson ≥ consolidado | `consolidado` |
| Wilson ≥ atenção | `atencao` |
| senão | `critico` |

Limiares vigentes do seu usuário: **consolidado 70, atenção 55, n mínimo 20** (ajustados em 10/12/2026: os de 80/60 eram inalcançáveis, ver migration `ajusta_limites_wilson`). Quem não tem linha própria usa os padrões da função SQL `param_default()` (consolidado 70, atenção 55, n mínimo 30, janela 100/300), consultada por `get_user_param()` antes do default passado pelo chamador; manter igual a `PARAM_DEFAULTS` em `parameterService.js` (migration `params_padrao_unico_e_fuso`, 16/12/2026).

## 4. Cores nas barras do Mapa

Barras de **acerto**: verde ≥ 75%, amarela ≥ 60%, vermelha < 60% (`cor()` em `mapaPage.js`). Barras de **cobertura**: azuis. Cinza = sem dado. Esses cortes são do Mapa e **diferem** dos limiares de Wilson da seção 3 (propósito diferente: leitura rápida de % bruto).

## 5. Parâmetros (`user_parameters`)

Chaves lidas por código ou por funções:

| Chave | Valor (seu usuário) | Quem lê | Significado |
|---|---|---|---|
| `wilson_thresholds` | `{atencao: 55, consolidado: 70}` | views `v_diagnostico_*` | Cortes da classificação |
| `diagnostico_min_n` | 20 | views `v_diagnostico_*` | Questões mínimas para sair de `preliminar` |
| `estabilidade_min_n` | 30 | views `v_estabilidade_*` | Mínimo para avaliar estabilidade entre sessões |
| `janela_tendencia` | `{curta: 100, longa: 300}` | `v_janela_tendencia*` | Tendência: últimas 100 questões × 101–300 anteriores |
| `retencao_buckets` | faixas 0–3, 4–7, 8–14, 15–30 dias, +30 | `classify_gap_bucket`, `v_retencao_caderno` | Intervalos entre sessões do mesmo caderno |
| `produtividade_janela_dias` | 28 | cliente → `eficiencia_caderno(p_dias)` | Janela do "recente" em acertos/hora e questões/hora |
| `tendencia_semanal_min_questoes` | 50 | cliente | Semana com menos questões fica em branco no gráfico semanal |
| `meta_semanal_horas` / `meta_semanal_questoes` | 20 / 300 | `dashboardPage.js` (tela Configurações edita) | Metas semanais |

Defaults de cliente: `parameterService.PARAM_DEFAULTS`. As demais 14 chaves (`benchmark_*`, `classificacao_real_*`, `projecao_*`, `medicao_*`, `retratacao_*`, `varredura_*`, `tjce_*`, `compromisso_*`, `sensei_01_turma`, `concorrencia_*`, `vazamento_*`) são **laudos e fontes**, não parâmetros: ver D4.

## 6. Indicadores principais

| Indicador | Definição | Onde |
|---|---|---|
| % de acerto e Wilson por disciplina | soma de acertos ÷ soma de questões (sessões mensuráveis ativas) | `v_diagnostico_disciplina` |
| Tendência | % nas últimas `curta` questões × % nas `longa − curta` anteriores, por disciplina; pela ordem cronológica das sessões | `v_janela_tendencia` |
| Estabilidade | desvio-padrão do % entre sessões, descontado o desvio esperado só pelo acaso (`√(10000·p·(1−p)·Σ(1/nᵢ)/k)`) | `v_estabilidade_disciplina` |
| Eficiência | acertos ÷ horas de sessões mensuráveis (estrita) e ÷ todas as horas (global); questões/hora | `eficiencia_caderno()` |
| Média móvel | média do % diário nos últimos 7 dias, por disciplina | `media_movel_semanal()` |
| Dias sem estudar | hoje − data da última sessão mensurável do caderno (fuso Fortaleza) | `v_fila_revisao_caderno` |
| Comparativo por banca | acerto e Wilson agrupados por banca; sessão com mais de uma banca (`study_session_boards`) vai para a linha "Multibanca" | `v_comparativo_banca` |
| Peso numérico | `expected_questions` da disciplina ÷ soma no concurso, em % | `v_prioridade` |

Matriz de risco: `risk_rules` mapeia (nível de aprendizado × peso da disciplina) → risco e ação recomendada; o Dashboard monta o "Ranking de Risco" e a "Próxima Ação" a partir dela e do diagnóstico.

## 7. Mapa de Estudo

O Mapa (`#/mapa`) é gerado ao vivo por `mapaPage.js` a partir de:

1. dados do banco por concurso (`concursoService.getMapaConcurso`): edital (`exam_topics`), sessões, vínculos caderno ↔ tópico, diagnóstico;
2. um JSON de descrição em `exam_map_config.config` (um por concurso).

### 7.1 Cobertura do edital (por itens)

Cada **item do edital** é uma linha de `secoes[].grupos[].itens[]` com `pos` (= `exam_topics.position`). Para cada item soma-se questões e acertos de todos os cadernos vinculados a ele (`exam_topic_question_sets`), de qualquer banca:

- **Já pratiquei**: ≥ 1 questão no item.
- **Prática boa**: ≥ 30 questões no item (só volume, não mede acerto).
- Item sem caderno vinculado conta como não praticado (aparece na frase "X de N itens sem caderno vinculado").
- Itens sem `pos` e sem `lvl` (linhas que não são do edital, como "Sem classificação") não entram.
- `lvl` (nível fixo manual) substitui a medição quando o item não tem caderno.

Todas as linhas (Específicas, Gerais, Total) usam a **mesma base: itens**. Uma frase abaixo mostra a cobertura **ponderada** pela incidência na banca (`n` = nº de questões da banca no TEC): "Do que mais cai na banca, já pratiquei: específicas X% · gerais Y%". Valores conferidos no Maranhão (SQL, 15/12/2026): específicas 13 de 20 itens praticados (70% do peso); gerais 17 de 39 (65%).

Até 16/12/2026 existia uma coluna "Dominado" (≥ 30 questões e Wilson ≥ 70%); foi removida por confundir a leitura.

### 7.2 Prioridade por ganho em pontos

Para cada linha de `prio.rows`:

```
acerto  u = acertos ÷ questões das disciplinas de `discs`  (ou `pct` fixo)
erros previstos = q × (1 − u)            q = questões esperadas na prova
ganho = erros previstos × mult            mult = peso por questão (linha ou prio.mult)
```

Ordena do maior ganho para o menor. Sem dado de acerto, mostra "sem dado (até X pt em jogo)" = `q × mult`. A unidade do ganho vem de `prio.unit` ("nota 0 a 10" no Maranhão, "de 100" em Boa Viagem e Contagem). São valores **estimados**.

### 7.3 Horas e acertos

- Horas "neste concurso": sessões com `exam_id` do concurso. "Nas matérias do edital": todas as sessões das disciplinas presentes no edital, de qualquer concurso.
- "Só [banca]": sessões em que a banca do concurso é a única; sessões multibanca ficam fora.
- "Acertos só neste concurso": sessões marcadas com o `exam_id` do concurso (qualquer banca).

### 7.3 Formato de `exam_map_config.config`

```jsonc
{
  "title": "...", "sub": "fontes/avisos (vai para 'Fontes e observações')",
  "cards": [ { "k": "Questões da FCC", "d": "...", "cls": "a", "live": "banca" },   // live: banca | horas | dias | nivel (nivel e horas removidos dos 3 concursos em 15/12)
             { "k": "Prova", "v": "04/04/2027", "d": "..." }, { "k": "Faltam", "live": "dias" } ],
  "ded":  { "nota": "...", "bancaCol": "Só FCC",                                    // Acertos por disciplina
            "rows": [ { "tag": "e|g", "disc": "nome no painel", "bloco": "...", "edital": "texto do edital" } ] },
  "prio": { "dec": 2, "col1": "Bloco", "mult": 2, "unit": "Ganho (nota 0 a 10)", "nota": "...",
            "rows": [ { "nome": "...", "q": 12, "discs": ["..."], "pct": null, "mult": 3, "fonte": "..." } ] },
  "secoes": [ { "title": "Edital — específicas (50 q, peso 2)", "den": 280, "col3": "Cai na FCC (de 280 q)",
                "tipo": "e|g", "nota": "...",
                "grupos": [ { "nome": "...", "res": "...", "nivel": { "discs": ["..."], "qp": [q, pct] },
                              "itens": [ { "a": "assunto", "n": 5, "it": "item do edital", "lvl": null, "pos": 14 } ] } ] } ],
  "top":  { "esq": [...], "dir": [...], "nota": "..." },                           // O que a banca mais cobra
  "fora": { "box": "...", "single": [...] , "cols": [...] },                        // Cai na banca, fora do edital
  "horas":{ "box": "...", "ignorar": ["disciplina a ignorar nas horas"] },
  "pend": [ "pendências em texto" ]
}
```

Os nomes de chave acima foram extraídos do código de `mapaPage.js` e das migrations `20261210173000_exam_map_config`, `20261212140000_mapas_padrao_maranhao`, `20261216100000_mapas_nomes_curtos`; campos opcionais podem faltar. Para criar o Mapa de um concurso novo: carregar o edital em `exam_topics`, vincular cadernos em `exam_topic_question_sets`, inserir uma linha em `exam_map_config` copiando a de um concurso parecido e ajustar `pos` de cada item.

### 7.4 Concursos ativos (dezembro/2026)

| Concurso | Banca | Prova | Estrutura |
|---|---|---|---|
| Maranhão SEAD/STC 2027 (foco principal) | FCC | 04/04/2027 | 30 gerais (peso 1) + 50 específicas (peso 2); discursiva só corrigida para os 24 melhores da ampla + 5 negros; inscrições 14/12/2026–29/01/2027 |
| Boa Viagem/CE 2027 | CETREDE | 17/01/2027 | P1 40 gerais (0,625 pt) + P2 20 específicas (3,75 pts); elimina P1 < 20 acertos ou P2 < 10 |
| Contagem/MG 2027 (cargo 516) | IBGP | 24/01/2027 | 20 específicas × 3 pts + LP, RLM e Município; discursiva 30; títulos até 6,5 |

IDs: Maranhão `5cec16fa-6125-488b-83ad-3d4fda27366f`, Boa Viagem `59ddf38d-0ccb-4bd1-8ec3-42d5dfee9327`, Contagem `f0f05c48-d51d-4e05-9b64-6354d767fe7b`. Fontes dos números: editais e análises de banca na pasta `Concursos/2027` do computador (fora do repositório).

## 8. Regras de operação sobre dados

- Não gravar no banco sem pedido ou envio de resultados do usuário (`regras-de-trabalho.md`).
- Alteração de banco = arquivo de migration versionado + aplicação a partir dele (hoje violada: D1).
- Questões de legislação municipal de outro município "vazam" para as taxas de uma unidade: houve migration específica (`vazamento_de_codigo_municipal_na_unidade_2_2`) e laudo em `user_parameters`; revisar ao importar cadernos novos.
- Gabarito/norma desatualizada: houve varredura (`varredura_norma_superada`) e exclusão da questão 071 (`questao_071_sem_resposta_valida_e_norma_superada`).
