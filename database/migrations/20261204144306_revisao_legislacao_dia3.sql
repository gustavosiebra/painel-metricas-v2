-- Exportado em 16/12/2026 de supabase_migrations.schema_migrations (version 20261204144306, name revisao_legislacao_dia3).
-- O arquivo nao existia no repositorio (auditoria docs/06, D1). Conteudo identico ao aplicado no banco.

-- Revisao legislacao Curitiba dia 3 (02/12/2026): 15/20 em 18 min. AUTORIZADO pelo usuario ("sim, registre no painel").
-- Fonte: resultado colado pelo usuario. Hora 20:00 arbitraria. Unidade 2.1 (2.11 para Decreto 1.206) inferida pela norma.
do $$
declare
  v_user uuid := 'b0d56062-0a37-48de-ae34-5aa79be0aa2a';
  v_exam uuid := '8dfb6aba-99fa-4513-8e23-1fb3d60fe68d';
  v_board uuid := '7f5d84db-b2c4-4548-be17-372fea7cb07a';
  v_ts timestamptz := '2026-12-02 20:00:00-03';
  v_set uuid; v_sess uuid; v_q uuid; r record; n_tot int := 0; n_ok int := 0;
begin
  if exists (select 1 from public.question_sets where user_id=v_user and name='Revisão de legislação Curitiba — dia 3 (autoral)') then
    raise notice 'dia3 ja existe'; return;
  end if;
  insert into public.question_sets(user_id, exam_id, discipline_id, name, source, status, learning_level, metadata)
  values (v_user, v_exam, '9c5b311e-c889-4442-bb0b-1a4a9689cccb', 'Revisão de legislação Curitiba — dia 3 (autoral)',
          'Questoes autorais (Claude) - HTML Revisao_Legislacao_Curitiba', 'ativo', 'novo',
          jsonb_build_object('banca','AUTORAL','observacao','Questoes autorais para testar os conhecimentos de legislacao de Curitiba; nao sao da banca FAFIPA.',
            'arquivo','FAFIPA/02_simulados/Revisao_Legislacao_Curitiba_dias_1-5.html'))
  returning id into v_set;

  insert into public.study_sessions(user_id, occurred_at, exam_id, board_id, discipline_id, question_set_id,
                                    study_type, duration_minutes, notes, status, metadata)
  values (v_user, v_ts, v_exam, v_board, null, v_set, 'questao', 18,
          'Revisao de legislacao de Curitiba, dia 3: 15/20 em 18 min (sem pausas). QUESTOES AUTORAIS para testar os conhecimentos (nao sao da banca). Erros: 04 (LOM art. 72 XI/73), 07 (Estatuto art. 13 par.1), 10 (Lei 15.511 art. 133 par.2 I), 12 (Lei 15.511 art. 36), 18 (Decreto 1.206 art. 106). Erros com certeza: 04, 10, 12. Chutes: 03, 09.',
          'ativo',
          jsonb_build_object('autoral',true,'hora_estimada',true,'dia_revisao',3))
  returning id into v_sess;
  insert into public.study_session_boards(user_id, session_id, board_id) values (v_user, v_sess, v_board);

  for r in select * from (values
    (1,'2.1','A','A','certeza'),(2,'2.1','A','A','certeza'),(3,'2.1','B','B','chute'),(4,'2.1','C','A','certeza'),
    (5,'2.1','E','E','certeza'),(6,'2.1','E','E','certeza'),(7,'2.1','B','A','duvida'),(8,'2.1','C','C','certeza'),
    (9,'2.1','A','A','chute'),(10,'2.1','E','C','certeza'),(11,'2.1','C','C','duvida'),(12,'2.1','E','A','certeza'),
    (13,'2.1','B','B','certeza'),(14,'2.1','C','C','duvida'),(15,'2.1','D','D','duvida'),(16,'2.1','C','C','duvida'),
    (17,'2.11','A','A','duvida'),(18,'2.11','A','B','duvida'),(19,'2.1','D','D','certeza'),(20,'2.1','D','D','certeza')
  ) as t(q,unidade,resp,gab,certeza) order by 1
  loop
    insert into public.questions(user_id, question_set_id, external_id, year, tags)
    values (v_user, v_set, 'REVLEG03-' || lpad(r.q::text,2,'0'), 2026,
            jsonb_strip_nulls(jsonb_build_object('banca','AUTORAL','autoral',true,'unidade',r.unidade,
              'prova_origem','Revisao legislacao Curitiba dia 3',
              'marcada', case when r.resp<>r.gab then r.resp end,
              'gabarito_determinado', r.gab,'certeza',r.certeza)))
    returning id into v_q;
    insert into public.question_attempts(user_id, question_id, session_id, attempted_at, is_correct, contact_type)
    values (v_user, v_q, v_sess, v_ts, (r.resp=r.gab), 'primeira_tentativa');
    n_tot := n_tot + 1; if r.resp=r.gab then n_ok := n_ok + 1; end if;
  end loop;
  if n_tot <> 20 or n_ok <> 15 then raise exception 'dia3: contagem %/%', n_ok, n_tot; end if;

  insert into public.session_results(user_id, session_id, questions_total, correct_total, wrong_total,
                                     new_questions, review_questions, score, score_is_estimate, metadata)
  values (v_user, v_sess, 20, 15, 5, 20, 0, null, false,
          jsonb_build_object('observacao','questoes autorais para testar conhecimentos; nao sao da banca'));
end $$;
