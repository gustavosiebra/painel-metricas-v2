-- 0143 - PROVA OBJETIVA OFICIAL - Prefeitura de Curitiba (Edital 5/2026-PMC, FAFIPA), Eng. Civil, 06/12/2026
--
-- AUTORIZADO pelo usuario em 07/12/2026: "vamos analisar e coloque no painel e confronte com os dados".
-- FONTES:
--   Gabarito PRELIMINAR: print da Area do Candidato (FAFIPA) em FAFIPA/prova Prefeitura de Curitiba.pdf (21 pag.),
--     leitura das 40 caixas verdes "GABARITO PRELIMINAR". Q12 e Q40 ficam entre paginas (caixa cortada): lidas por
--     inspecao visual (Q12 = A, Q40 = D). O PDF perdeu trechos nas quebras de pagina (enunciados/alternativas
--     parciais em Q8, Q9, Q12, Q24 e Q39): usar o caderno original da Area do Candidato para recurso.
--   Respostas do usuario: foto do papel com as respostas anotadas pelo usuario (rotacionada, borrada).
--     LEITURA NAO CONFIRMADA pelo usuario: Q6-Q9, Q12-Q16, Q20-Q22, Q24, Q33, Q38-Q39 aparecem como erros.
-- RESULTADO (se a leitura e o gabarito preliminar estiverem corretos): 24/40 = 48,00 de 80 (2 pts por questao)
--   LP 5/5 | INF 1/5 | CE 18/30. Nota minima de aprovacao (edital 11.25) = 48: margem ZERO.
--   Duracao 180 min (3 h, informado pelo usuario) de 240 permitidos. Hora da sessao (09:00) arbitraria.
-- ERROS (marcada -> gabarito preliminar): 06 D>E, 07 C>A, 08 A>B, 09 D>A, 12 D>A, 13 E>A, 14 B>A, 15 A>C,
--   16 B>C, 20 C>B, 21 D>B, 22 E>B, 24 E>A, 33 B>A, 38 D>A, 39 E>D
-- Unidades (2.x) classificadas por mim lendo cada enunciado; fronteiras: Q18 (Decreto 383) em 2.1 como na 0141;
--   Q21 (CTB) em 2.5; Q23 (inspecao de pontes) em 2.9; Q26 (inspecao predial) em 2.10; Q28 (reuso de aguas) em 2.6.
do $$
declare
  v_user  uuid := 'b0d56062-0a37-48de-ae34-5aa79be0aa2a';
  v_exam  uuid := '8dfb6aba-99fa-4513-8e23-1fb3d60fe68d';
  v_board uuid := '7f5d84db-b2c4-4548-be17-372fea7cb07a';  -- FAFIPA
  v_tpl   uuid := '59e345e4-02cd-4edb-8987-a566eb20d3c2';  -- PMC Curitiba
  v_b_lp  uuid := '9f08a4f7-cbfe-4229-ab16-f8ee2bd6d74f';
  v_b_inf uuid := 'ae44d810-271a-4e27-858f-520cbb7cd67b';
  v_b_ce  uuid := '199a8c4c-7df7-4bfa-a77c-859f5b296b1f';
  v_ts    timestamptz := '2026-12-06 09:00:00-03';
  v_set uuid; v_sess uuid; v_att uuid; v_q uuid;
  r record; n_tot int := 0; n_ok int := 0;
begin
  if exists (select 1 from public.question_sets where user_id=v_user and name='Prova objetiva oficial — Prefeitura de Curitiba 06/12/2026 (FAFIPA)') then
    raise notice '0143: ja existe'; return;
  end if;

  insert into public.question_sets(user_id, exam_id, discipline_id, name, source, status, learning_level, metadata)
  values (v_user, v_exam, '9c5b311e-c889-4442-bb0b-1a4a9689cccb', 'Prova objetiva oficial — Prefeitura de Curitiba 06/12/2026 (FAFIPA)',
          'FAFIPA - Concurso Publico do Municipio de Curitiba-PR (Superior), Edital 5/2026-PMC, Engenheiro Civil', 'ativo', 'novo',
          jsonb_build_object('banca','FAFIPA','prova','oficial','gabarito','preliminar',
            'formato','40 questoes: LP 01-05, INF 06-10, CE 11-40','arquivo','FAFIPA/prova Prefeitura de Curitiba.pdf'))
  returning id into v_set;

  insert into public.study_sessions(user_id, occurred_at, exam_id, board_id, discipline_id, question_set_id,
                                    study_type, duration_minutes, notes, status, metadata)
  values (v_user, v_ts, v_exam, v_board, null, v_set, 'prova_oficial', 180,
          'PROVA OFICIAL Curitiba (FAFIPA), 06/12/2026. 24/40 = 48 de 80 pelo gabarito PRELIMINAR (nota minima 48). LP 5/5, INF 1/5, CE 18/30. Respostas lidas de foto, nao confirmadas. Duracao 3 h informada pelo usuario.',
          'ativo',
          jsonb_build_object('banca','FAFIPA','prova_oficial',true,'gabarito_preliminar',true,'hora_estimada',true,
            'tempo_permitido_min',240,'pontos_escala_curitiba',48.00,'nota_minima_edital',48,
            'marcadas_lidas_de_foto',true))
  returning id into v_sess;
  insert into public.study_session_boards(user_id, session_id, board_id) values (v_user, v_sess, v_board);

  -- (n, bloco, unidade, marcada, gabarito preliminar)
  for r in select * from (values
    ( 1,'LP','1.1.1','C','C'),( 2,'LP','1.1.4','B','B'),( 3,'LP','1.1.8','C','C'),( 4,'LP','1.1.7','D','D'),( 5,'LP','1.1.3','D','D'),
    ( 6,'INF','1.2.14','D','E'),( 7,'INF','1.2.7','C','A'),( 8,'INF','1.2.6','A','B'),( 9,'INF','1.2.8','D','A'),(10,'INF','1.2.14','C','C'),
    (11,'CE','2.1','B','B'),(12,'CE','2.3','D','A'),(13,'CE','2.3','E','A'),(14,'CE','2.10','B','A'),(15,'CE','2.4','A','C'),
    (16,'CE','2.5','B','C'),(17,'CE','2.9','C','C'),(18,'CE','2.1','E','E'),(19,'CE','2.6','C','C'),(20,'CE','2.10','C','B'),
    (21,'CE','2.5','D','B'),(22,'CE','2.11','E','B'),(23,'CE','2.9','C','C'),(24,'CE','2.2','E','A'),(25,'CE','2.5','C','C'),
    (26,'CE','2.10','B','B'),(27,'CE','2.7','B','B'),(28,'CE','2.6','A','A'),(29,'CE','2.1','D','D'),(30,'CE','2.8','B','B'),
    (31,'CE','2.8','D','D'),(32,'CE','2.11','D','D'),(33,'CE','2.4','B','A'),(34,'CE','2.3','A','A'),(35,'CE','2.3','E','E'),
    (36,'CE','2.5','D','D'),(37,'CE','2.5','E','E'),(38,'CE','2.1','D','A'),(39,'CE','2.7','E','D'),(40,'CE','2.1','D','D')
  ) as t(q,bloco,unidade,marc,gab) order by 1
  loop
    insert into public.questions(user_id, question_set_id, external_id, year, tags)
    values (v_user, v_set, 'PMC2026-' || lpad(r.q::text,2,'0'), 2026,
            jsonb_strip_nulls(jsonb_build_object('banca','FAFIPA','bloco',r.bloco,'unidade',r.unidade,
              'prova_origem','PMC CURITIBA 2026 (06/12)','questao_origem',r.q,
              'marcada', case when r.marc<>r.gab then r.marc end,
              'marcada_lida_de_foto', true,
              'gabarito', r.gab, 'gabarito_preliminar', true)))
    returning id into v_q;
    insert into public.question_attempts(user_id, question_id, session_id, attempted_at, is_correct, contact_type)
    values (v_user, v_q, v_sess, v_ts, (r.marc=r.gab), 'primeira_tentativa');
    n_tot := n_tot + 1; if r.marc=r.gab then n_ok := n_ok + 1; end if;
  end loop;
  if n_tot <> 40 or n_ok <> 24 then raise exception '0143: contagem %/%', n_ok, n_tot; end if;

  insert into public.session_results(user_id, session_id, questions_total, correct_total, wrong_total,
                                     new_questions, review_questions, score, score_is_estimate, metadata)
  values (v_user, v_sess, 40, 24, 16, 40, 0, 48.00, true,
          jsonb_build_object('escala','2,00 pontos por questao (80 na objetiva); minimo 48 (edital 11.25)',
            'por_bloco', jsonb_build_object(
              'LP',  jsonb_build_object('n',5,'acertos',5,'pct',100.0),
              'INF', jsonb_build_object('n',5,'acertos',1,'pct',20.0),
              'CE',  jsonb_build_object('n',30,'acertos',18,'pct',60.0)),
            'score_is_estimate_porque','gabarito preliminar (pode mudar por recurso) e respostas lidas de foto'));

  insert into public.exam_attempts(user_id, template_id, occurred_at, origem, duration_minutes, session_id, notes)
  values (v_user, v_tpl, v_ts, 'prova_oficial', 180,
          v_sess,
          'Prova objetiva OFICIAL Curitiba 06/12/2026 (FAFIPA). 24/40 = 48 de 80 pelo gabarito preliminar. LP 5/5, INF 1/5, CE 18/30. Respostas lidas de foto, nao confirmadas.')
  returning id into v_att;

  insert into public.exam_attempt_blocks(user_id, attempt_id, block_id, correct, wrong)
  values (v_user, v_att, v_b_lp, 5, 0), (v_user, v_att, v_b_inf, 1, 4), (v_user, v_att, v_b_ce, 18, 12);

  raise notice '0143: prova oficial gravada - 24/40';
end $$;
