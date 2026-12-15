-- Exportado em 16/12/2026 de supabase_migrations.schema_migrations (version 20261109011328, name 0084_retrata_regra_de_dose_e_espacamento).
-- O arquivo nao existia no repositorio (auditoria docs/06, D1). Conteudo identico ao aplicado no banco.

-- 0084 — Retrata a regra de dose (40 min) e a regra de espacamento (8+ dias)
--
-- CONTEXTO: o usuario informou em 09/11 que a dose curta de ~10 questoes por
-- tema nao e escolha dele — e o planejamento do cursinho. Antes de sugerir que
-- ele rompesse com um plano profissional, fui testar a minha propria regra
-- contra a base inteira de sessoes (CSV de 09/11/2026, 474 sessoes).
--
-- TESTE: pares "1a sessao de um caderno -> 2a sessao do mesmo caderno",
-- n = 49 pares com pelo menos 5 questoes em cada ponta.
--
--   POR DOSE DA 1a SESSAO
--     < 20 min .... n=10 ... ganho medio +11,1 pp
--     20-39 min ... n=10 ... ganho medio  +4,1 pp
--     40+ min ..... n=29 ... ganho medio  +8,3 pp
--
--   POR ESPACAMENTO ATE A 2a SESSAO
--     0-7 dias .... n=26 ... ganho medio  +8,8 pp
--     8-14 dias ... n= 3 ... ganho medio  +2,9 pp
--     15+ dias .... n=20 ... ganho medio  +7,7 pp
--
--   CORRELACOES COM O GANHO
--     dose em minutos ..... -0,106   (nada)
--     espacamento em dias . -0,083   (nada)
--     ACERTO INICIAL ...... -0,510   (forte)
--
-- CONCLUSAO: nem dose nem espacamento predizem ganho nesta base. O unico
-- preditor e o acerto inicial, com sinal negativo — ou seja, REGRESSAO A MEDIA:
-- melhora mais quem comecou pior. Isso e um artefato estatistico, nao um efeito
-- de metodo.
--
-- O QUE FICA RETRATADO:
--   "dose >= 40 min por tema" (0070, repetida em 0072, 0075, 0080)
--   "espacamento 0-7 dias ~ sem ganho; 8+ dias = +11 a +16 pp" (0070)
--   O "contraexemplo da dose" da 0072 e o "rebaixamento" da 0075 perdem objeto:
--   nao havia regra para contrariar.
--   A tensao registrada na 0080 ("a regra de espacamento esta sob tensao")
--   estava certa na direcao e timida demais na conclusao.
--
-- O QUE NAO E RETRATADO — a correcao ativa segue valendo:
--   erro de 39,1% para 14,0%, z = -2,25, p = 0,024. Esse teste compara
--   desempenho em questoes NOVAS depois da correcao, nao a repeticao do mesmo
--   caderno, entao nao sofre do mesmo vies.
--
-- LIMITACAO DO PROPRIO TESTE, declarada: ele mede ganho entre a 1a e a 2a
-- passada NO MESMO CADERNO. Esta contaminado por memoria das questoes
-- especificas e nao e um teste limpo de aprendizado. Mas e o melhor que os
-- dados permitem, e ele NAO APOIA a regra. Na duvida entre manter uma regra
-- sem suporte e remove-la, removo.
--
-- CONSEQUENCIA PRATICA: o planejamento do cursinho (dose curta, muitos temas,
-- interleaving) NAO e refutado pelos dados dele. Eu havia sugerido rompe-lo
-- apoiado numa regra que nao existe. Sugestao retirada.
-- O que permanece valido como critica e ALOCACAO, nao metodo: as unidades 2.1
-- e 2.5 somam 32% do edital de Curitiba e receberam 9,2% do tempo em 28 dias.
-- Isso e aritmetica contra o edital, nao inferencia estatistica.
--
-- PADRAO DE ERRO MEU, QUE REGISTRO: esta e a TERCEIRA generalizacao de amostra
-- pequena desfeita no mesmo dia (taxa de recurso de 6,7% -> 2,6%; "queda de CE"
-- p=0,062 -> 0,152; agora a regra de dose). A licao operacional: nao transformar
-- observacao em regra antes de n suficiente, e marcar explicitamente o n toda
-- vez que uma regra for citada.

insert into public.user_parameters (user_id, key, value, scope)
select 'b0d56062-0a37-48de-ae34-5aa79be0aa2a','retratacao_regras_dose_espacamento',
jsonb_build_object(
  'data','2026-11-09',
  'motivo','teste com 49 pares 1a->2a sessao do mesmo caderno nao encontrou relacao entre dose ou espacamento e ganho',
  'correlacoes', jsonb_build_object('dose_min',-0.106,'espacamento_dias',-0.083,'acerto_inicial',-0.510),
  'por_dose', jsonb_build_object('menos_20min','n=10, +11,1 pp','20_a_39min','n=10, +4,1 pp','40min_ou_mais','n=29, +8,3 pp'),
  'por_espacamento', jsonb_build_object('0_7_dias','n=26, +8,8 pp','8_14_dias','n=3, +2,9 pp','15_ou_mais','n=20, +7,7 pp'),
  'regras_retratadas', jsonb_build_array(
    'dose minima de 40 min por tema (0070, citada em 0072, 0075, 0080)',
    'espacamento de 8+ dias gera +11 a +16 pp (0070)'),
  'unico_preditor','acerto inicial, r = -0,510 — regressao a media, nao efeito de metodo',
  'nao_retratado','correcao ativa: erro de 39,1% para 14,0%, z = -2,25, p = 0,024 — mede questoes novas apos a correcao, sem o vies de repetir o mesmo caderno',
  'limitacao_do_teste','mede ganho entre 1a e 2a passada no mesmo caderno; contaminado por memoria das questoes especificas; nao e teste limpo de aprendizado',
  'consequencia','o planejamento do cursinho (dose curta, interleaving) NAO e refutado pelos dados; a critica que permanece e de ALOCACAO: unidades 2.1 e 2.5 somam 32% do edital e receberam 9,2% do tempo em 28 dias',
  'padrao_de_erro_do_assistente','terceira generalizacao de amostra pequena desfeita em 08-09/11, junto com a taxa de recurso (6,7% -> 2,6%) e a queda de CE (p 0,062 -> 0,152). Citar o n sempre que uma regra for invocada.'
),'metodo'
where not exists (select 1 from public.user_parameters
  where user_id='b0d56062-0a37-48de-ae34-5aa79be0aa2a' and key='retratacao_regras_dose_espacamento');
