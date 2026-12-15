-- Exportado em 16/12/2026 de supabase_migrations.schema_migrations (version 20261109012046, name 0085_compromisso_realocacao_fila_28_dias).
-- O arquivo nao existia no repositorio (auditoria docs/06, D1). Conteudo identico ao aplicado no banco.

-- 0085 — Compromisso de realocacao da fila de estudo, firmado em 08/11/2026
--
-- O usuario informou que consegue realocar a fila do cursinho e pediu
-- explicitamente: "caso amanha no final eu nao esteja atacando esses pontos
-- me cobre e coloque nos trilhos".
--
-- LINHA DE BASE MEDIDA (28 dias ate 08/11, CSV de 09/11):
--   85,1 h de estudo | 27 de 28 dias | 1.708 questoes | 71,8% bruto
--   Acerto em questoes INEDITAS: 68,8% (o 71,8% esta inflado por 46% de
--   questoes em cadernos repetidos, que rendem 74,5%)
--   2.1 Legislacao Municipal ... 5,0 h | 40 questoes | 67,5% | 17 sessoes
--   2.5 Hidrologia e Drenagem .. 2,8 h | 29 questoes | 62,1% |  4 sessoes
--   SOMA 2.1 + 2.5 ............. 7,8 h = 9,2% do tempo, para 32% do edital
--   Obras Rodoviarias fora do edital ... 3,9 h | 56,2%
--
-- META DOS 28 DIAS (09/11 a 06/12):
--   Manter o metodo do cursinho (blocos curtos, interleaving). So muda a FILA.
--   Levar 2.1 + 2.5 de 9,2% para ~30% do tempo = 25,5 h no periodo = 0,9 h/dia.
--   Zerar tempo em Obras Rodoviarias fora de estradas e vias urbanas (2.5.11).
--
-- CRITERIO DIARIO, objetivo e auditavel no painel:
--   a) >= 60 min somados em 2.1 + 2.5
--   b) >= 30 questoes nessas duas unidades
--   c) pelo menos um caderno de lei municipal de Curitiba ainda NAO testada:
--      Lei 15.511 (zoneamento), Decreto 2.397 (edificacoes),
--      Lei 1.656 (estatuto), Lei Organica, Decreto 700, Decreto 1.206
--   d) zero tempo em pavimentacao, sinalizacao, terraplenagem
--
-- POR QUE ESSAS LEIS: o painel registra LEITURA delas e ZERO questao resolvida.
-- Os unicos subitens de 2.1 com medicao sao Lei 7.671 (20 q, 70,0%),
-- Lei 11.095 (10 q, 60,0%) e Decreto 383 (10 q, 70,0%). Tres de treze.
--
-- O QUE ESTA EM JOGO (benchmark da 0083, 174 candidatos a Eng. Civil Curitiba):
--   objetiva estimada 61,02/80 -> 23o de 174; com titulos, 18o.
--   Top 24 da ampla concorrencia exige CE de 72,8%. Ele esta em 73,7%.
--   Margem de 0,9 pp = 0,27 questao. A incerteza vem justamente de 2.1 e 2.5,
--   que valem 32% do edital e tem medicao quase nula.
--
-- RESSALVA DE METODO: esta prescricao e de ALOCACAO, baseada em aritmetica
-- contra o peso do edital. NAO se apoia na regra de dose nem na de
-- espacamento, ambas retratadas na migration 0084 por falta de suporte (n=49).

insert into public.user_parameters (user_id, key, value, scope)
select 'b0d56062-0a37-48de-ae34-5aa79be0aa2a','compromisso_realocacao_fila',
jsonb_build_object(
  'firmado_em','2026-11-08','vigencia','2026-11-09 a 2026-12-06','dias',28,
  'pedido_do_usuario','caso amanha no final eu nao esteja atacando esses pontos me cobre e coloque nos trilhos',
  'linha_de_base_28d', jsonb_build_object(
    'horas',85.1,'dias_estudados','27/28','questoes',1708,
    'acerto_bruto',71.8,'acerto_ineditas',68.8,'pct_questoes_repetidas',46,
    'u21_horas',5.0,'u21_questoes',40,'u21_acerto',67.5,
    'u25_horas',2.8,'u25_questoes',29,'u25_acerto',62.1,
    'soma_pct_tempo',9.2,'peso_no_edital',32.0,
    'obras_rodoviarias_fora_edital_horas',3.9),
  'meta_periodo', jsonb_build_object(
    'u21_mais_u25_horas',25.5,'pct_do_tempo',30,'por_dia',0.9,
    'metodo','manter blocos curtos e interleaving do cursinho; mudar apenas a fila de temas'),
  'criterio_diario', jsonb_build_array(
    'ao menos 60 min somados em 2.1 + 2.5',
    'ao menos 30 questoes nessas duas unidades',
    'ao menos um caderno de lei municipal de Curitiba ainda nao testada (15.511, 2.397, 1.656, Lei Organica, Decreto 700, Decreto 1.206)',
    'zero tempo em pavimentacao, sinalizacao ou terraplenagem'),
  'leis_sem_nenhuma_questao_resolvida', jsonb_build_array(
    'Lei Organica do Municipio de Curitiba','Lei 1.656/1958 - Estatuto dos Funcionarios',
    'Lei 15.511/2019 - Zoneamento','Decreto 2.397/2023 - Edificacoes',
    'Decreto 700/2023','Decreto 1.206/2023','Lei 6.766 - Parcelamento do Solo'),
  'leis_com_medicao', jsonb_build_object('Lei 7.671','20 q, 70,0%','Lei 11.095','10 q, 60,0%','Decreto 383','10 q, 70,0%'),
  'em_jogo','benchmark 0083: 23o de 174 na objetiva, 18o com titulos; top 24 da ampla exige CE 72,8% contra os 73,7% dele — margem de 0,27 questao',
  'ressalva','prescricao de ALOCACAO, por aritmetica contra o peso do edital; nao se apoia nas regras de dose e espacamento, retratadas na 0084'
),'plano'
where not exists (select 1 from public.user_parameters
  where user_id='b0d56062-0a37-48de-ae34-5aa79be0aa2a' and key='compromisso_realocacao_fila');
