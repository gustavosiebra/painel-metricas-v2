-- Exportado em 16/12/2026 de supabase_migrations.schema_migrations (version 20261111202219, name 0106_caderno_fafipa_bloco_2_3_com_rateio_de_tempo).
-- O arquivo nao existia no repositorio (auditoria docs/06, D1). Conteudo identico ao aplicado no banco.

-- 0106 — Bloco "2.3 Estruturas" do Caderno FAFIPA, 11/11/2026
--
-- AUTORIZADO pelo usuario: "aplica o rateio".
--
-- Ele resolveu as 13 questoes da secao 2.3 do caderno em 41 minutos e
-- reportou os erros: 93-B, 94-E, 99-A (a 99 ele corrigiu depois; tinha
-- escrito 99-B, que era o proprio gabarito). Confirmou ter acertado as
-- questoes 96 e 97.
--
-- ============================================================
-- 1. RECLASSIFICACAO: so 7 das 13 sao mesmo Estruturas
-- ============================================================
-- A secao "2.3 — Estruturas" do caderno tem 13 questoes, mas a leitura dos
-- enunciados mostra que 6 nao sao de Estruturas:
--   2.3  089 madeira, 091 projeto estrutural, 094 estribos de torcao,
--        096 pilares de concreto simples, 097 puncao, 098 tirantes,
--        099 diametro das barras longitudinais ................... 7
--   2.2  090 lajes e conforto termico, 092 impermeabilizacao,
--        093 contrapiso com vermiculita, 095 forma tubular de papelao
--        (sistemas de formas, 2.2.4), 100 paredes sem estrutura ... 5
--   2.9  088 danos evolutivos em elementos estruturais (patologia) . 1
-- Mesma natureza de erro ja corrigida na migration 0104 para as questoes
-- 152 e 156. O PDF do caderno NAO foi alterado, pela mesma instrucao que o
-- usuario deu antes: a divergencia entre o PDF e o painel e deliberada.
--
-- ============================================================
-- 2. O RATEIO DO TEMPO, e por que ele nao estraga nada
-- ============================================================
-- Ele cronometrou 41 min para o bloco inteiro, nao por tema. Como
-- study_sessions.duration_minutes e por sessao e cada sessao tem um unico
-- question_set, dividir em tres temas obriga a repartir o tempo.
--
-- Antes de ratear, verifiquei onde duration_minutes e consumido:
--   NENHUMA view SQL usa duration_minutes (zero ocorrencias).
--   No front-end sao 45 referencias, e os usos analiticos sao SOMATORIOS:
--     dashboardService ... horas totais = soma(duration)/60
--     capacidadeService .. questoes/hora = soma(questoes)/soma(horas)
--     capacidadeService .. horas por semana = soma por semana
--   Como o rateio preserva a soma (22,08 + 15,77 + 3,15 = 41,00), essas tres
--   metricas ficam EXATAS. O unico uso por linha e a exibicao "X min" na
--   lista de sessoes, e o calculo automatico de min/questao so existe para
--   simulados (simuladosPage), nao para caderno.
--   Em contrapartida, 13 views agrupam por question_set_id: se eu deixasse
--   sessao unica no caderno de 2.3, essas 13 registrariam 13 questoes de
--   Estruturas, o que e falso.
--
-- RATEIO POR CONTAGEM DE QUESTOES:
--   2.3  7 questoes  41 x 7/13 = 22,08 min
--   2.2  5 questoes  41 x 5/13 = 15,77 min
--   2.9  1 questao   41 x 1/13 =  3,15 min
--                                 ---------
--                                  41,00 min
--
-- VIES DECLARADO: o rateio por contagem SUBESTIMA o tempo de Estruturas.
-- O bloco inteiro saiu a 3,15 min/questao contra 1,50 a 1,55 nos blocos de
-- 2.1, 2.5 e 2.7 do mesmo caderno; e plausivel que Estruturas tenha
-- consumido bem mais que 22 dos 41 minutos. Por isso cada sessao recebe
-- metadata.duracao_e_estimativa = true: o tempo por sessao NAO e medido e
-- nao deve ser usado para calcular ritmo por tema.
--
-- ============================================================
-- 3. AS QUESTOES 96 E 97 NAO TEM GABARITO DA BANCA
-- ============================================================
-- Sao de Medianeira, prova sem gabarito definitivo publicado (o caderno as
-- marca com "?"). Foram resolvidas contra a ABNT NBR 6118:2026, exemplar do
-- proprio usuario em Concursos/SENSEI DA APROVACAO/NBRs:
--   096 -> D (1/10 de sua altura). Item 24.6.3, texto literal: "A menor
--          dimensao de pilares deve ser 20 cm ou 1/10 de sua altura."
--   097 -> D (MSd1). Lista de simbolos e item 19.5.2.3: "MSd1 - momento de
--          calculo transmitido pela laje ao pilar de borda, no plano
--          perpendicular a borda livre."
-- A analise foi proposta pelo usuario e conferida por mim na norma. Como a
-- origem e diferente das demais, fica marcada em tags.gabarito_fonte e as
-- duas CONTAM no placar, ao contrario das questoes sem gabarito das
-- migrations 0102/0104, que ficaram fora do denominador.
--
-- RESULTADO: 10 acertos em 13 = 76,9%
--   2.3  5/7 = 71,4%   erros 094 e 099
--   2.2  4/5 = 80,0%   erro 093
--   2.9  1/1 = 100%
--
-- Os tres erros sao recall. Dois deles (094 e 099) sao valores de
-- detalhamento da NBR 6118 — ancoragem de estribo e diametro minimo de
-- barra — o mesmo padrao dos 114 erros de simulado.

do $$
declare
  v_user uuid := 'b0d56062-0a37-48de-ae34-5aa79be0aa2a';
  v_exam uuid; v_board uuid;
  v_qs uuid; v_sess uuid; v_qid uuid; v_disc uuid;
  v_un text; v_min numeric; v_tot int; v_ac int; v_err int;
  rq record; n int := 0;
begin
  select id into v_exam from public.exams
   where user_id=v_user and name='Prefeitura de Curitiba 2026';
  select id into v_board from public.exam_boards where name ilike '%fafipa%' limit 1;

  if exists (select 1 from public.questions
              where user_id=v_user and tags ? 'caderno'
                and (tags->>'questao_caderno')::int between 88 and 100) then
    raise notice '0106 ja aplicada; nada a fazer'; return;
  end if;

  create temp table _c(qn int, un text, prova text, gab text, marc text,
                       ok boolean, fonte text) on commit drop;
  insert into _c values
   ( 88,'2.9','ARAPONGAS','A','A',true ,null),
   ( 89,'2.3','CAMPO LARGO','D','D',true ,null),
   ( 90,'2.2','CAMPO LARGO','A','A',true ,null),
   ( 91,'2.3','IVAIPORA','C','C',true ,null),
   ( 92,'2.2','IVAIPORA','D','D',true ,null),
   ( 93,'2.2','IVAIPORA','E','B',false,null),
   ( 94,'2.3','IVAIPORA','C','E',false,null),
   ( 95,'2.2','IVAIPORA','C','C',true ,null),
   ( 96,'2.3','MEDIANEIRA','D','D',true ,'ABNT NBR 6118:2026, item 24.6.3 — a banca de Medianeira nao publicou gabarito definitivo'),
   ( 97,'2.3','MEDIANEIRA','D','D',true ,'ABNT NBR 6118:2026, item 19.5.2.3 e lista de simbolos — a banca de Medianeira nao publicou gabarito definitivo'),
   ( 98,'2.3','MIGUELOPOLIS','E','E',true ,null),
   ( 99,'2.3','UNIFLOR','B','A',false,null),
   (100,'2.2','MATINHOS','C','C',true ,null);

  for v_un, v_min in select * from (values ('2.3',22.08),('2.2',15.77),('2.9',3.15)) t(u,m) loop
    select qs.id, qs.discipline_id into v_qs, v_disc
      from public.question_sets qs
     where qs.user_id=v_user and qs.metadata->>'tipo'='mesclado_por_unidade'
       and qs.metadata->>'unidade_edital'=v_un;
    if v_qs is null then raise exception 'caderno da unidade % nao encontrado', v_un; end if;

    select count(*), count(*) filter (where ok), count(*) filter (where not ok)
      into v_tot, v_ac, v_err from _c where un=v_un;

    insert into public.study_sessions(user_id, occurred_at, exam_id, discipline_id,
                                      question_set_id, study_type, duration_minutes,
                                      board_id, status, notes, metadata)
    values (v_user, '2026-11-11 20:00:00-03', v_exam, v_disc, v_qs, 'questao', v_min,
            v_board, 'ativo',
            'Caderno FAFIPA, unidade ' || v_un || ' — 11/11/2026 (bloco "2.3 Estruturas" do caderno). '
            || v_tot || ' questoes, ' || v_ac || ' acertos (' || round(100.0*v_ac/v_tot,1) || '%). '
            || 'TEMPO RATEADO: ' || v_min || ' min de um bloco de 41 min cronometrado para as 13 questoes juntas. '
            || 'O rateio e por contagem de questoes e SUBESTIMA Estruturas, que foi o tema mais lento. '
            || 'Nao usar este tempo para calcular ritmo por tema. Ver cabecalho da migration 0106.',
            jsonb_build_object('origem','migration 0106','caderno','FAFIPA',
              'bloco_do_caderno','2.3 Estruturas (questoes 088 a 100)',
              'duracao_e_estimativa', true,
              'duracao_medida_do_bloco_inteiro', 41,
              'criterio_do_rateio','proporcional ao numero de questoes',
              'questoes', (select jsonb_agg(qn order by qn) from _c where un=v_un),
              'erros', (select coalesce(jsonb_agg(qn order by qn),'[]'::jsonb) from _c where un=v_un and not ok)))
    returning id into v_sess;

    insert into public.session_results(user_id, session_id, questions_total, correct_total,
                                       wrong_total, new_questions, review_questions,
                                       score, score_is_estimate, metadata)
    values (v_user, v_sess, v_tot, v_ac, v_err, v_tot, 0,
            round(100.0*v_ac/v_tot, 2), false,
            jsonb_build_object('observacao','todas as 13 questoes contam; as 096 e 097 nao tinham gabarito da banca e foram resolvidas contra a ABNT NBR 6118:2026'));

    for rq in select * from _c where un=v_un order by qn loop
      insert into public.questions(user_id, question_set_id, external_id, board_id, year, tags, metadata)
      values (v_user, v_qs, 'CAD ' || lpad(rq.qn::text,3,'0'), v_board, 2026,
              jsonb_strip_nulls(jsonb_build_object(
                'unidade', rq.un, 'caderno','FAFIPA', 'questao_caderno', rq.qn,
                'prova_origem', rq.prova, 'gabarito', rq.gab, 'marcada', rq.marc,
                'gabarito_fonte', rq.fonte,
                'secao_do_caderno', case when rq.un <> '2.3' then '2.3 (reclassificada pela 0106)' else null end)),
              jsonb_build_object('carregado_por','migration 0106','em','2026-11-11'))
      returning id into v_qid;

      insert into public.question_attempts(user_id, question_id, session_id, attempted_at,
                                           contact_type, is_correct, metadata)
      values (v_user, v_qid, v_sess, '2026-11-11 20:00:00-03', 'primeira_tentativa', rq.ok,
              jsonb_build_object('carregado_por','migration 0106'));
      n := n + 1;
    end loop;
  end loop;

  if n <> 13 then raise exception 'esperava 13 tentativas, foram %', n; end if;

  select sum(duration_minutes) into v_min from public.study_sessions
   where metadata->>'origem'='migration 0106';
  if v_min <> 41.00 then raise exception 'o rateio tinha que somar 41,00 min; somou %', v_min; end if;

  raise notice '0106: 3 sessoes, 13 questoes, rateio somando % min', v_min;
end $$;
