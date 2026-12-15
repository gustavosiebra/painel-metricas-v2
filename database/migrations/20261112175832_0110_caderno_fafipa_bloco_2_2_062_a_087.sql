-- Exportado em 16/12/2026 de supabase_migrations.schema_migrations (version 20261112175832, name 0110_caderno_fafipa_bloco_2_2_062_a_087).
-- O arquivo nao existia no repositorio (auditoria docs/06, D1). Conteudo identico ao aplicado no banco.

-- 0110 — Caderno FAFIPA, bloco 2.2 completo (questoes 062 a 087), 12/11/2026
--
-- AUTORIZADO pelo usuario ("coloque no painel que fiz essas questoes em 30 minutos").
--
-- As 26 questoes da secao "2.2 Materiais e Tecnicas de Construcao" do caderno,
-- resolvidas em 30 minutos. Bloco homogeneo, uma unidade so: tempo MEDIDO.
--
-- RESULTADO: 12 acertos em 21 computadas = 57,1%
--   respondidas ........ 25
--   em branco ........... 1  (081, Rio Branco do Sul; o gabarito era D)
--   sem gabarito ........ 4  (069 e 070 de Campo Largo 2020, 073 de Grandes
--                             Rios, 076 de Medianeira — provas sem definitivo)
--   no placar ........... 21
--   erros ............... 9  (062, 063, 064, 071, 072, 077, 078, 083, 087)
--
-- ============================================================
-- ISSO E UMA QUEDA, NAO UMA OSCILACAO PEQUENA
-- ============================================================
-- A unidade 2.2 vinha medindo 72,3% em 47 questoes (42 de simulado a 71% e 5
-- de caderno a 80%). Este bloco deu 57,1% em 21. A media ponderada das duas
-- medicoes cai para 67,6% em 68 questoes.
-- Com isso os erros esperados de 2.2 na prova sobem de 0,82 para 0,96, e o
-- total de CE sobe de 6,93 para cerca de 7,07 — a meta de no maximo 5 erros
-- fica mais distante, nao mais perto.
--
-- RITMO: 25 respondidas em 30 min = 1,20 min por questao. E o ritmo mais
-- RAPIDO de todos os blocos de caderno ate aqui (2.1 levou 1,55 e 1,97;
-- 2.3 levou 3,15) e veio com o PIOR percentual. Nao e prova de causalidade
-- com n=1 bloco, mas e o tipo de coincidencia que merece teste: refazer um
-- bloco de 2.2 sem pressa de tempo e comparar.
--
-- OBSERVACAO SOBRE A QUESTAO 062: na folha de respostas ha uma letra rasurada
-- antes do C. O gabarito e A. Se a letra apagada era A, foi troca de resposta
-- certa por errada — vale conferir com ele, porque troca de marcacao e um
-- padrao de erro diferente de desconhecimento.
--
-- CONTEXTO QUE JA EXISTIA: o historico dele nos cadernos do TEC em 2.2 e de
-- 68,5% em 268 questoes. Os 57,1% de hoje ficam ABAIXO ate do historico, que
-- ja era o numero mais pessimista disponivel.

do $$
declare
  v_user uuid := 'b0d56062-0a37-48de-ae34-5aa79be0aa2a';
  v_exam uuid; v_board uuid; v_qs uuid; v_disc uuid; v_sess uuid; v_qid uuid;
  v_tot int; v_ac int; v_err int; rq record; n int := 0;
begin
  select id into v_exam from public.exams
   where user_id=v_user and name='Prefeitura de Curitiba 2026';
  select id into v_board from public.exam_boards where name ilike '%fafipa%' limit 1;
  select qs.id, qs.discipline_id into v_qs, v_disc from public.question_sets qs
   where qs.user_id=v_user and qs.metadata->>'tipo'='mesclado_por_unidade'
     and qs.metadata->>'unidade_edital'='2.2';
  if v_qs is null then raise exception 'caderno da unidade 2.2 nao encontrado'; end if;

  if exists (select 1 from public.questions where user_id=v_user and tags ? 'caderno'
              and (tags->>'questao_caderno')::int between 62 and 87) then
    raise notice '0110 ja aplicada; nada a fazer'; return;
  end if;

  create temp table _c(qn int, prova text, gab text, marc text, ok boolean, situacao text) on commit drop;
  insert into _c values
   (62,'ARAPONGAS','A','C',false,null),
   (63,'ARAPONGAS','B','A',false,null),
   (64,'CAMPO LARGO','C','A',false,null),
   (65,'CAMPO LARGO','D','D',true ,null),
   (66,'CAMPO LARGO','A','A',true ,null),
   (67,'CAMPO LARGO','C','C',true ,null),
   (68,'CAMPO LARGO','D','D',true ,null),
   (69,'CAMPO LARGO 2020',null,'E',null,'sem_gabarito_publicado'),
   (70,'CAMPO LARGO 2020',null,'D',null,'sem_gabarito_publicado'),
   (71,'CAMPO MOURAO','C','D',false,null),
   (72,'IVAIPORA','D','B',false,null),
   (73,'GRANDES RIOS',null,'B',null,'sem_gabarito_publicado'),
   (74,'JABOTI','C','C',true ,null),
   (75,'MANOEL RIBAS','D','D',true ,null),
   (76,'MEDIANEIRA',null,'A',null,'sem_gabarito_publicado'),
   (77,'MERCEDES','C','D',false,null),
   (78,'MIGUELOPOLIS','E','A',false,null),
   (79,'NOVA AURORA','D','D',true ,null),
   (80,'NOVA AURORA','D','D',true ,null),
   (81,'RIO BRANCO DO SUL','D',null,null,'nao_respondida'),
   (82,'SANTA ISABEL DO IVAI','A','A',true ,null),
   (83,'TIBAGI','A','C',false,null),
   (84,'TIBAGI','C','C',true ,null),
   (85,'TIBAGI','A','A',true ,null),
   (86,'TIBAGI','B','B',true ,null),
   (87,'TIBAGI','C','B',false,null);

  select count(*) filter (where ok is not null), count(*) filter (where ok),
         count(*) filter (where ok is false)
    into v_tot, v_ac, v_err from _c;
  if v_tot <> 21 or v_ac <> 12 or v_err <> 9 then
    raise exception 'placar inesperado: % computadas, % acertos, % erros', v_tot, v_ac, v_err;
  end if;

  insert into public.study_sessions(user_id, occurred_at, exam_id, discipline_id,
                                    question_set_id, study_type, duration_minutes,
                                    board_id, status, notes, metadata)
  values (v_user, '2026-11-12 19:00:00-03', v_exam, v_disc, v_qs, 'questao', 30,
          v_board, 'ativo',
'Caderno FAFIPA, unidade 2.2 — questoes 062 a 087 (secao inteira), 12/11/2026. 30 min MEDIDOS.
26 questoes: 25 respondidas, 1 em branco (081), 4 sem gabarito publicado (069, 070, 073, 076).
Placar: 12/21 = 57,1%. Erros: 062, 063, 064, 071, 072, 077, 078, 083, 087.
QUEDA: 2.2 vinha em 72,3% (47 questoes). Com este bloco cai para 67,6% em 68.
RITMO: 1,20 min por questao, o mais rapido de todos os blocos de caderno, e o pior percentual.
Na questao 062 ha letra rasurada antes do C; o gabarito e A. Conferir se houve troca de resposta.',
          jsonb_build_object('origem','migration 0110','caderno','FAFIPA',
            'bloco_do_caderno','2.2 Materiais e Tecnicas (questoes 062 a 087, secao completa)',
            'duracao_e_estimativa', false,
            'min_por_questao', 1.20,
            'respondidas',25,
            'nao_respondidas', jsonb_build_array(81),
            'sem_gabarito', jsonb_build_array(69,70,73,76),
            'erros', jsonb_build_array(62,63,64,71,72,77,78,83,87),
            'alerta_ritmo','1,20 min/questao foi o ritmo mais rapido entre os blocos de caderno (2.1 em 1,55 e 1,97; 2.3 em 3,15) e veio com o pior percentual. Hipotese a testar, nao conclusao.'))
  returning id into v_sess;

  insert into public.session_results(user_id, session_id, questions_total, correct_total,
                                     wrong_total, new_questions, review_questions,
                                     score, score_is_estimate, metadata)
  values (v_user, v_sess, v_tot, v_ac, v_err, 26, 0,
          round(100.0*v_ac/v_tot, 2), false,
          jsonb_build_object('resolvidas',25,'em_branco',1,'sem_gabarito',4,
            'observacao','denominador 21: saem as 4 sem gabarito publicado e a deixada em branco'));

  for rq in select * from _c order by qn loop
    insert into public.questions(user_id, question_set_id, external_id, board_id, year, tags, metadata)
    values (v_user, v_qs, 'CAD ' || lpad(rq.qn::text,3,'0'), v_board, 2026,
            jsonb_strip_nulls(jsonb_build_object(
              'unidade','2.2', 'caderno','FAFIPA', 'questao_caderno', rq.qn,
              'prova_origem', rq.prova, 'gabarito', rq.gab, 'marcada', rq.marc,
              'sem_gabarito_publicado', case when rq.situacao='sem_gabarito_publicado' then true else null end,
              'nao_respondida', case when rq.situacao='nao_respondida' then true else null end)),
            jsonb_build_object('carregado_por','migration 0110','em','2026-11-12'))
    returning id into v_qid;

    if rq.ok is not null then
      insert into public.question_attempts(user_id, question_id, session_id, attempted_at,
                                           contact_type, is_correct, metadata)
      values (v_user, v_qid, v_sess, '2026-11-12 19:00:00-03', 'primeira_tentativa', rq.ok,
              jsonb_build_object('carregado_por','migration 0110'));
      n := n + 1;
    end if;
  end loop;

  if n <> 21 then raise exception 'esperava 21 tentativas, foram %', n; end if;
  raise notice '0110: 26 questoes, % tentativas, 12/21 = 57,1%%', n;
end $$;
