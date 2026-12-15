-- Exportado em 16/12/2026 de supabase_migrations.schema_migrations (version 20261109233108, name 0089_unidade_2_1_medida_e_reprojecao).
-- O arquivo nao existia no repositorio (auditoria docs/06, D1). Conteudo identico ao aplicado no banco.

-- 0089 — A unidade 2.1 saiu do escuro: 88 questoes medidas em 09/11
--
-- Primeiro dia do compromisso firmado na 0085. Ele atacou 2.1 com 131 minutos
-- e 88 questoes, todas ineditas, dos cadernos do Sensei da Aprovacao.
--
--   Lei 15.511 (zoneamento) ........ 39/40 = 97,5%   <- nunca testada antes
--   Lei 6.766 (parcelamento) ....... 20/20 = 100%    <- nunca testada antes
--   Decreto 383 (ETP) ..............  8/10 = 80,0%
--   Lei 11.095 (licenciamento) .....  7/9  = 77,8%
--   Lei Organica de Curitiba .......  6/9  = 66,7%   <- nunca testada antes
--   TOTAL .......................... 80/88 = 90,9%
--
-- ISSO RESOLVE UM DOS DOIS GRANDES RISCOS DA PREPARACAO, E RESOLVE PARA O LADO
-- BOM. A unidade 2.1 vale 16,0% do edital (13 de 81 subitens, ~4,8 das 30
-- questoes de CE). Ate hoje a unica medicao eram 22 questoes de simulado, que
-- por construcao NAO podiam cobrar lei municipal de Curitiba, e eu vinha
-- tratando o 86,4% delas como numero sem lastro. O numero com lastro e 90,9%,
-- ainda melhor. A hipotese de risco nao se confirmou.
--
-- O SUBITEM FRACO DENTRO DE 2.1: Lei Organica, 6/9 = 66,7%, a unica abaixo de
-- 77%. E tambem a de leitura mais recente (9 min no mesmo dia). Merece dose
-- propria, nao esta resolvida.
--
-- REPROJECAO DA OBJETIVA (LP 81,8% + INF 87,3% + CE por unidade, peso do edital):
--   antes de hoje, com 2.1 = 86,4% ...... 59,50 a 62,42 de 80
--   depois de hoje, com 2.1 = 90,9% ..... 59,93 a 62,85 de 80
-- O intervalo subiu ~0,43 ponto e, mais importante, DEIXOU DE DEPENDER de 2.1.
--
-- TODO O RISCO RESTANTE ESTA EM 2.5 (Hidrologia, Drenagem e Infraestrutura),
-- que vale os mesmos 16,0% do edital e continua com duas medidas incompativeis:
--   simulados .... 5/6   = 83,3%  (amostra inutil)
--   painel ....... 32/60 = 53,3%  (drenagem urbana, pavimentacao, drenagem rodoviaria)
-- Sensibilidade da objetiva so a 2.5, com todo o resto fixo:
--   2.5 = 50% -> 59,64 | 60% -> 60,61 | 70% -> 61,57 | 80% -> 62,53 | 90% -> 63,50
-- Ou seja: 2.5 sozinha move quase 4 pontos da objetiva. E a ultima incognita
-- grande da preparacao.
--
-- ============================================================
-- DEFEITO NO CRITERIO QUE EU MESMO ESCREVI
-- ============================================================
-- O criterio (a) da 0085 dizia "ao menos 60 min somados em 2.1 + 2.5". Ele
-- cumpriu com 131 min, mas TODOS em 2.1 e ZERO em 2.5. O criterio permite isso
-- e nao deveria: as duas unidades tem o mesmo peso e estados de medicao
-- opostos. Erro de formulacao meu, nao de execucao dele.
-- CRITERIO CORRIGIDO a partir de 10/11: minimos SEPARADOS por unidade, e
-- enquanto 2.5 nao tiver pelo menos 60 questoes medidas, ela tem prioridade.
--
-- BALANCO DO DIA 09/11: 248 min de estudo (131 em 2.1, 20 de flashcard,
-- 97 de simulado). Criterios (a), (b), (c) e (d) cumpridos na letra.

do $$
declare v_user uuid := 'b0d56062-0a37-48de-ae34-5aa79be0aa2a';
begin
  update public.user_parameters
     set value = value || jsonb_build_object(
       'dia_2026_11_09', jsonb_build_object(
         'cumpriu_criterios','a, b, c e d cumpridos na letra',
         'minutos_2_1',131,'questoes_2_1',88,'acertos_2_1',80,'pct_2_1',90.9,
         'minutos_2_5',0,'questoes_2_5',0,
         'ressalva','o criterio (a) somava 2.1 e 2.5; ele preencheu tudo com 2.1 e nada com 2.5. Defeito de formulacao minha.',
         'total_min_dia',248),
       'criterio_diario_v2', jsonb_build_array(
         'minimos SEPARADOS: ao menos 45 min em 2.5 E ao menos 30 min em 2.1',
         'enquanto 2.5 nao tiver 60 questoes medidas, ela tem prioridade sobre 2.1',
         'ao menos 30 questoes somadas nas duas',
         'zero tempo em pavimentacao, sinalizacao ou terraplenagem fora do recorte de vias urbanas'),
       'status_2_1','RESOLVIDO em 09/11: 88 questoes, 90,9%. Subitem fraco: Lei Organica, 6/9 = 66,7%.',
       'status_2_5','EM ABERTO: simulados dizem 83,3% (n=6), painel diz 53,3% (n=60). Move quase 4 pontos da objetiva.')
   where user_id=v_user and key='compromisso_realocacao_fila';

  insert into public.user_parameters (user_id, key, value, scope)
  select v_user,'medicao_unidade_2_1',
  jsonb_build_object(
    'medido_em','2026-11-09','fonte','cadernos ineditos do Sensei da Aprovacao, lancados no painel',
    'total', jsonb_build_object('questoes',88,'acertos',80,'pct',90.9),
    'por_subitem', jsonb_build_object(
      'Lei 15.511 - zoneamento','39/40 = 97,5%',
      'Lei 6.766 - parcelamento do solo','20/20 = 100%',
      'Decreto 383 - ETP','8/10 = 80,0%',
      'Lei 11.095 - licenciamento de obras','7/9 = 77,8%',
      'Lei Organica de Curitiba','6/9 = 66,7%'),
    'peso_no_edital','16,0% (13 de 81 subitens), cerca de 4,8 das 30 questoes de CE',
    'leitura','o risco de 2.1 nao se confirmou; a unidade e um ponto forte. O unico subitem fraco e a Lei Organica.',
    'ainda_sem_medicao', jsonb_build_array('Lei 1.656 - Estatuto dos Funcionarios','Decreto 2.397 - Edificacoes','Decreto 700','Decreto 1.206','Lei 7.671 tem 20 questoes antigas a 70%'),
    'efeito_na_projecao','objetiva passa de 59,50-62,42 para 59,93-62,85 de 80; o intervalo deixa de depender de 2.1 e passa a depender so de 2.5'
  ),'medicao'
  where not exists (select 1 from public.user_parameters where user_id=v_user and key='medicao_unidade_2_1');
end $$;
