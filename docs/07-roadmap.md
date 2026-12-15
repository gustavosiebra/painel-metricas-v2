# Melhorias previstas e possíveis

Origem de cada item: **A** = auditoria de 16/12/2026 (ver `06-…`), **U** = pedido ou ideia do usuário registrada em conversa, **S** = sugestão minha (inferência, ainda não validada com você). Esforço: P (horas), M (1–2 dias), G (vários dias). Datas de prova: Contagem 24/01/2027, Boa Viagem 17/01/2027, Maranhão 04/04/2027; priorizar o que não atrapalha a preparação.

## Agora (antes das provas; risco ou incidente real)

| # | Item | Origem | Esforço | Por quê |
|---|---|---|---|---|
| 1 | ~~Aplicar `security_invoker` nas 10 views e revogar `anon`~~ **feito em 16/12/2026** | A (S1, S2) | P | — |
| 2 | Migrations: 37 exportadas em 16/12/2026; falta decidir sobre 17 arquivos divergentes e adotar "arquivo primeiro" | A (D1) | M | Sem isso não há recriação confiável |
| 3 | ~~supabase-js local em `frontend/vendor/`~~ **feito em 16/12/2026** (aguarda push e teste) | A (S4) | P | — |
| 4 | ~~Paginar leituras de sessões (Mapa, Dashboard)~~ **feito em 16/12/2026** no código (`utils/fetchAll.js`); aguarda push e teste | A (D2) | M | — |
| 5 | Teste anônimo automatizado no CI | A (S1) | P | Impede a reincidência |

## Próximo (qualidade e confiança nos números)

| # | Item | Origem | Esforço |
|---|---|---|---|
| 6 | ~~Uma só definição de tipos mensuráveis e de fuso; checar Mapa x Diagnóstico~~ **feito em 16/12/2026** | A (D3) | M |
| 7 | (parcial: falta teste dourado do Mapa) Testes de unidade: Wilson, cobertura do Mapa, formatadores; SQL de regressão com casos conhecidos | A (C1) | M |
| 8 | Mover laudos de `user_parameters` para tabela/arquivos próprios | A (D4) | M |
| 9 | Desligar cadastro público ou restringir; ligar senha vazada | A (S3, S6) | P |
| 10 | (feito, validar no site) CSP via `<meta>` após item 3 | A (S7) | P |
| 11 | Investigar as 37 sessões mensuráveis sem resultado | A (integridade) | P |
| 12 | Encerrar concursos passados (status) e remover o filtro por data do cliente | A | P |
| 13 | Centralizar `escapeHtml` em `utils/html.js`; remover `weightPage`/`adminDictionaryPage` se não usados | A (C2) | P |
| 14 | Backup periódico de dados fora do Supabase | S | P |
| 15 | Projeto Supabase separado para dados de teste (ou apagar os 2.400 sintéticos) | A (D5) | P |

## Produto (valor para o estudo)

| # | Item | Origem | Esforço | Observação |
|---|---|---|---|---|
| 16 | Gráfico "Horas por semana" no Histórico | U/S | M | O Histórico hoje mostra % de acerto mensal e média móvel por disciplina; não mostra horas por semana nem cobertura ao longo do tempo (verificado em 15/12/2026) |
| 17 | Curva de cobertura do edital ao longo do tempo (reconstruída pelas datas das sessões) | S | M | Responde "estou avançando no edital?" |
| 18 | Rotina semanal de conferência do edital (tarefa agendada) | U | P | Você precisa criá-la em "Scheduled"; não é automática |
| 19 | Cadernos que faltam no TEC para os itens sem vínculo (Maranhão 14 de 59; Boa Viagem 11 de 59; Contagem 19 de 44) | U | G | Itens sem caderno contam como não praticados |
| 20 | Gerador de `exam_map_config` a partir do edital (hoje o JSON é montado à mão por concurso) | S | G | Reduz erro de `pos` e tempo de criação |
| 21 | Regra de rampa de estudo até a prova (20–24 h/semana, redução antes de 17/01) como metas por período | S | M | Hoje há uma meta fixa semanal (20 h, 300 questões) |

## Plataforma e engenharia

| # | Item | Origem | Esforço |
|---|---|---|---|
| 22 | Supabase CLI com `migration list`/`db push` e verificação de "drift" no CI | S | M |
| 23 | Dividir páginas de 1.000+ linhas: regra em `services/`, HTML em funções pequenas | A (C3) | G |
| 24 | Ambiente de homologação (projeto Supabase de teste + branch) | S | G |
| 25 | Lint (ESLint) e verificação de formato no CI | S | P |
| 26 | Observabilidade mínima: capturar erros de JS (por exemplo `window.onerror` → tabela de logs) | S | M |
| 27 | Cobertura offline/PWA além do manifest (service worker) | S | G |

## Decisões que precisam de você

1. O painel continuará de uso **só seu** ou terá outros usuários? Define S3 (cadastro) e a prioridade de multiusuário nas views.
2. Aceita **projeto de teste separado** para dados sintéticos (D5)?
3. O número de **horas por semana** e a **curva de cobertura** (itens 16–17) valem a pena antes das provas? (Pergunta já feita e ainda sem resposta.)

## Fora do escopo atual (registrado para não esquecer)

- Reescrever em framework (React etc.): não há problema que justifique; custo alto.
- App nativo: o PWA atende.
- Banco local/offline: o dado principal é o registro de sessões, e a internet é requisito hoje.
