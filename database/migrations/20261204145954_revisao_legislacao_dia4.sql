-- Exportado em 16/12/2026 de supabase_migrations.schema_migrations (version 20261204145954, name revisao_legislacao_dia4).
-- O arquivo nao existia no repositorio (auditoria docs/06, D1). Conteudo identico ao aplicado no banco.

-- Revisao legislacao Curitiba dia 4 (04/12/2026): 10/20 em 14 min. AUTORIZADO pelo usuario ("confira antes e registre depois").
-- Gabaritos R04-01,03,05,09,10,11,17,18,19,20 conferidos no texto das leis em 04/12. Hora 20:00 arbitraria.
-- Unidade inferida pela norma: 2.11 para Decretos 700 e 1.206; 2.1 para as demais.
do $$
declare
  v_user uuid := 'b0d56062-0a37-48de-ae34-5aa79be0aa2a';
  v_exam uuid := '8dfb6aba-99fa-4513-8e23-1fb3d60fe68d';
  v_board uuid := '7f5d84db-b2c4-4548-be17-372fea7cb07a';
  v_ts timestamptz := '2026-12-04 20:00:00-03';
  v_set uuid; v_sess uuid; v_q uuid; r record; n_tot int := 0; n_ok int := 0;
begin
  if exists (select 1 from public.question_sets where user_id=v_user and name='Revisão de legislação Curitiba — dia 4 (autoral)') then
    raise notice 'dia4 ja existe'; return;
  end if;
  insert into public.question_sets(user_id, exam_id, discipline_id, name, source, status, learning_level, metadata)
  values (v_user, v_exam, '9c5b311e-c889-4442-bb0b-1a4a9689cccb', 'Revisão de legislação Curitiba — dia 4 (autoral)',
          'Questoes autorais (Claude) - HTML Revisao_Legislacao_Curitiba', 'ativo', 'novo',
          jsonb_build_object('banca','AUTORAL','observacao','Questoes autorais para testar os conhecimentos de legislacao de Curitiba; nao sao da banca FAFIPA.',
            'arquivo','FAFIPA/02_simulados/Revisao_Legislacao_Curitiba_dias_1-5.html'))
  returning id into v_set;

  insert into public.study_sessions(user_id, occurred_at, exam_id, board_id, discipline_id, question_set_id,
                                    study_type, duration_minutes, notes, status, metadata)
  values (v_user, v_ts, v_exam, v_board, null, v_set, 'questao', 14,
          'Revisao de legislacao de Curitiba, dia 4: 10/20 em 14 min (sem pausas). QUESTOES AUTORAIS para testar os conhecimentos (nao sao da banca). Erros com certeza: 01 (LOM art. 72 X/XI) e 11 (Decreto 2.397 art. 28). Chutes: 09 e 19. Demais erros: 03, 05, 10, 17, 18, 20. Gabaritos dos erros conferidos no texto das normas.',
          'ativo',
          jsonb_build_object('autoral',true,'hora_estimada',true,'dia_revisao',4))
  returning id into v_sess;
  insert into public.study_session_boards(user_id, session_id, board_id) values (v_user, v_sess, v_board);

  for r in select * from (values
    (1,'2.1','B','C','certeza'),(2,'2.1','B','B','certeza'),(3,'2.1','A','B','duvida'),(4,'2.1','A','A','certeza'),
    (5,'2.1','C','D','duvida'),(6,'2.1','C','C','certeza'),(7,'2.1','E','E','duvida'),(8,'2.1','E','E','certeza'),
    (9,'2.1','D','E','chute'),(10,'2.1','E','A','duvida'),(11,'2.1','E','D','certeza'),(12,'2.1','E','E','duvida'),
    (13,'2.1','A','A','certeza'),(14,'2.1','D','D','duvida'),(15,'2.1','B','B','duvida'),(16,'2.1','A','A','duvida'),
    (17,'2.11','C','D','duvida'),(18,'2.11','E','C','duvida'),(19,'2.11','A','E','chute'),(20,'2.1','A','C','duvida')
  ) as t(q,unidade,resp,gab,certeza) order by 1
  loop
    insert into public.questions(user_id, question_set_id, external_id, year, tags)
    values (v_user, v_set, 'REVLEG04-' || lpad(r.q::text,2,'0'), 2026,
            jsonb_strip_nulls(jsonb_build_object('banca','AUTORAL','autoral',true,'unidade',r.unidade,
              'prova_origem','Revisao legislacao Curitiba dia 4',
              'marcada', case when r.resp<>r.gab then r.resp end,
              'gabarito_determinado', r.gab,'certeza',r.certeza)))
    returning id into v_q;
    insert into public.question_attempts(user_id, question_id, session_id, attempted_at, is_correct, contact_type)
    values (v_user, v_q, v_sess, v_ts, (r.resp=r.gab), 'primeira_tentativa');
    n_tot := n_tot + 1; if r.resp=r.gab then n_ok := n_ok + 1; end if;
  end loop;
  if n_tot <> 20 or n_ok <> 10 then raise exception 'dia4: contagem %/%', n_ok, n_tot; end if;

  insert into public.session_results(user_id, session_id, questions_total, correct_total, wrong_total,
                                     new_questions, review_questions, score, score_is_estimate, metadata)
  values (v_user, v_sess, 20, 10, 10, 20, 0, null, false,
          jsonb_build_object('observacao','questoes autorais para testar conhecimentos; nao sao da banca'));
end $$;
