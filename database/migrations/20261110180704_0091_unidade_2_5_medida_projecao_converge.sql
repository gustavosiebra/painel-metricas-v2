-- Exportado em 16/12/2026 de supabase_migrations.schema_migrations (version 20261110180704, name 0091_unidade_2_5_medida_projecao_converge).
-- O arquivo nao existia no repositorio (auditoria docs/06, D1). Conteudo identico ao aplicado no banco.

-- 0091 — A unidade 2.5 saiu do escuro em 10/11. A projecao converge.
--
-- Segundo dia do compromisso (0085, criterio v2 na 0089). Ele atacou 2.5 com
-- 96 minutos e 58 questoes ineditas.
--
--   Hidrologia aplicada .... 14/28 = 50,0%   <- primeira medicao da vida
--   Drenagem urbana ........ 23/30 = 76,7%
--   Somadas hoje ........... 37/58 = 63,8%
--
-- CONSOLIDADO DA UNIDADE 2.5 (todas as fontes do painel, 163 questoes):
--   Hidrologia aplicada ............ 14/28 = 50,0%
--   Drenagem urbana ................ 28/40 = 70,0%
--   Drenagem (obras rodoviarias) ... 11/20 = 55,0%
--   Estradas/vias - pavimentacao ... 16/30 = 53,3%
--   Estradas/vias - terraplenagem .. 21/29 = 72,4%
--   Estradas/vias - sinalizacao .....  6/16 = 37,5%
--   TOTAL .......................... 96/163 = 58,9%  IC95 [51,2 ; 66,2]
--   NUCLEO HIDROLOGICO (2.5.1 a 2.5.10, sem estradas): 53/88 = 60,2%
--
-- ============================================================
-- A INCERTEZA QUE DOMINAVA A PROJECAO ACABOU
-- ============================================================
-- Ate ontem havia duas medidas incompativeis para 2.5: os simulados diziam
-- 83,3% (n=6, inutil) e o painel dizia 53,3% (n=60, so pavimentacao e
-- drenagem rodoviaria). A diferenca movia quase 4 pontos da objetiva.
-- Com 163 questoes a resposta e ~59% a 60%, mais perto do painel que dos
-- simulados. O simulado estava otimista por amostra minuscula, como eu ja
-- havia suspeitado na 0079 e confirmado agora com dado proprio.
--
--   projecao com 2.5 = 53,3% (painel antigo) ..... 59,96 de 80
--   projecao com 2.5 = 83,3% (simulados) ......... 62,85 de 80
--   PROJECAO COM 2.5 MEDIDA (58,9%) .............. 60,50 de 80  (70,50 de 100)
--   usando so o nucleo hidrologico (60,2%) ....... 60,63 de 80  (70,63 de 100)
--
-- O intervalo de 59,96 a 62,85 colapsou para ~60,5. As duas maiores unidades
-- do edital — 2.1 (16,0%) e 2.5 (16,0%), juntas 32% — agora estao MEDIDAS:
--   2.1 = 90,9% com 88 questoes (migration 0089)
--   2.5 = 58,9% com 163 questoes (esta migration)
-- Elas se anulam: 2.1 puxa para cima o que 2.5 puxa para baixo.
--
-- ============================================================
-- O BURACO DENTRO DE 2.5 TEM NOME: HIDROLOGIA APLICADA
-- ============================================================
-- Drenagem urbana esta em 70,0% com 40 questoes — aceitavel.
-- Hidrologia aplicada esta em 50,0% com 28 questoes — e o subtema que
-- corresponde aos subitens 2.5.1 a 2.5.3 do edital: ciclo hidrologico, bacias,
-- precipitacao, chuvas de projeto, escoamento superficial, tempo de
-- recorrencia, tempo de concentracao, curvas IDF, metodo racional, hidrograma
-- unitario. E o nucleo conceitual da unidade, nao a periferia.
-- Sinalizacao (37,5%) e pavimentacao (53,3%) sao piores em numero, mas
-- pertencem ao subitem 2.5.11 (estradas e vias), UM de treze — peso muito menor.
--
-- ============================================================
-- CUMPRIMENTO DO COMPROMISSO EM 10/11
-- ============================================================
--   (a) >= 45 min em 2.5 ....................... 96 min  CUMPRIDO
--   (b) >= 30 questoes nas duas unidades ....... 58      CUMPRIDO
--   (c) >= 1 caderno de lei de Curitiba nova ... ZERO    NAO CUMPRIDO
--   (d) zero em pavimentacao/sinalizacao ....... ok      CUMPRIDO
-- A Lei Organica, que ficou em 66,7% ontem e era a dose menor combinada, nao
-- foi feita. Fica para 11/11.
--
-- OBSERVACAO DE ALOCACAO, sem cobranca: a maior sessao do dia foi Condutos
-- Forcados (104 min, 22/34 = 64,7%), que pertence a 2.6 Saneamento e nao a 2.5
-- — bombas e perdas de carga sao conduto forcado; a 2.5.6 trata de conduto
-- livre pela formula de Manning. Foram 47% do tempo do dia numa unidade que
-- vale 7,4% do edital e ja estava em 72,3%. O conteudo e util e tem
-- transferencia para hidraulica de drenagem, mas nao era a prioridade.
--
-- TOTAL DO DIA: 219 min (104 + 46 + 50 de questoes, 19 de flashcard),
-- 92 questoes, 59 acertos = 64,1%.

do $$
declare v_user uuid := 'b0d56062-0a37-48de-ae34-5aa79be0aa2a';
begin
  update public.user_parameters
     set value = value || jsonb_build_object(
       'dia_2026_11_10', jsonb_build_object(
         'criterios','a, b e d cumpridos; (c) NAO cumprido — nenhum caderno de lei de Curitiba',
         'minutos_2_5',96,'questoes_2_5',58,'acertos_2_5',37,'pct_2_5',63.8,
         'minutos_2_1',0,
         'fora_de_prioridade','Condutos Forcados 104 min (2.6 Saneamento, nao 2.5) — 47% do tempo do dia',
         'total_min_dia',219,'questoes_dia',92,'pct_dia',64.1),
       'status_2_5','MEDIDO em 10/11: 163 questoes acumuladas, 58,9%. Nucleo hidrologico 60,2% (n=88). Buraco especifico: Hidrologia aplicada 50,0% (n=28).',
       'projecao_atualizada','60,50 de 80 na objetiva, 70,50 de 100 com titulos — com 2.1 e 2.5 medidas, o intervalo anterior de 59,96 a 62,85 colapsou')
   where user_id=v_user and key='compromisso_realocacao_fila';

  insert into public.user_parameters (user_id, key, value, scope)
  select v_user,'medicao_unidade_2_5',
  jsonb_build_object(
    'medido_em','2026-11-10','fonte','cadernos do painel, 163 questoes acumuladas',
    'total', jsonb_build_object('questoes',163,'acertos',96,'pct',58.9,'ic95','[51,2 ; 66,2]'),
    'nucleo_hidrologico', jsonb_build_object('questoes',88,'acertos',53,'pct',60.2,'ic95','[49,8 ; 69,8]',
      'nota','subitens 2.5.1 a 2.5.10; exclui estradas e vias, que e um subitem de treze'),
    'por_subtema', jsonb_build_object(
      'Hidrologia aplicada','14/28 = 50,0%',
      'Drenagem urbana','28/40 = 70,0%',
      'Drenagem (obras rodoviarias)','11/20 = 55,0%',
      'Estradas e vias - pavimentacao','16/30 = 53,3%',
      'Estradas e vias - terraplenagem','21/29 = 72,4%',
      'Estradas e vias - sinalizacao','6/16 = 37,5%'),
    'peso_no_edital','16,0% (13 de 81 subitens), cerca de 4,8 das 30 questoes de CE',
    'resolucao_do_conflito','simulados diziam 83,3% com n=6 e painel antigo dizia 53,3% com n=60; com 163 questoes a resposta e ~59%, mais perto do painel. O simulado estava otimista por amostra minuscula.',
    'buraco_especifico','Hidrologia aplicada, 50,0% em 28 questoes — corresponde aos subitens 2.5.1 a 2.5.3: ciclo hidrologico, bacias, chuvas de projeto, escoamento superficial, tempo de concentracao, IDF, metodo racional, hidrograma unitario',
    'efeito_na_projecao','objetiva passa a 60,50 de 80; o intervalo que ia de 59,96 a 62,85 colapsou para um numero'
  ),'medicao'
  where not exists (select 1 from public.user_parameters where user_id=v_user and key='medicao_unidade_2_5');
end $$;
