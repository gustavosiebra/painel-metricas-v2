-- Exportado em 16/12/2026 de supabase_migrations.schema_migrations (version 20261201154651, name revisao_legislacao_dia2).
-- O arquivo nao existia no repositorio (auditoria docs/06, D1). Conteudo identico ao aplicado no banco.

do $$
declare
  v_user uuid := 'b0d56062-0a37-48de-ae34-5aa79be0aa2a';
  v_exam uuid := '8dfb6aba-99fa-4513-8e23-1fb3d60fe68d';
  v_board uuid := '7f5d84db-b2c4-4548-be17-372fea7cb07a';
  v_ts timestamptz := '2026-12-01 12:00:00-03';
  v_set uuid; v_sess uuid; v_q uuid; r record; n_tot int := 0; n_ok int := 0;
begin
  if exists (select 1 from public.question_sets where user_id=v_user and name='Revisão de legislação Curitiba — dia 2 (autoral)') then
    raise notice 'dia 2 ja existe'; return;
  end if;
  insert into public.question_sets(user_id, exam_id, discipline_id, name, source, status, learning_level, metadata)
  values (v_user, v_exam, '9c5b311e-c889-4442-bb0b-1a4a9689cccb', 'Revisão de legislação Curitiba — dia 2 (autoral)',
          'Questoes autorais (Claude) - HTML Revisao_Legislacao_Curitiba', 'ativo', 'novo',
          jsonb_build_object('banca','AUTORAL','observacao','Questoes autorais para testar os conhecimentos de legislacao de Curitiba; nao sao da banca FAFIPA.',
            'arquivo','FAFIPA/02_simulados/Revisao_Legislacao_Curitiba_dias_1-5.html'))
  returning id into v_set;

  insert into public.study_sessions(user_id, occurred_at, exam_id, board_id, discipline_id, question_set_id,
                                    study_type, duration_minutes, notes, status, metadata)
  values (v_user, v_ts, v_exam, v_board, null, v_set, 'questao', 17,
          'Revisao de legislacao de Curitiba, dia 2: 12/20 em 17 min (timer do HTML, sem pausas). QUESTOES AUTORAIS para testar os conhecimentos (nao sao da banca). Erros: R02-01 mensagem e plano de metas (LOM art. 72 X), R02-08 via local (Lei 15.511 art. 13/16), R02-09 ZROC-1/ZROI (art. 48/51), R02-11 conjuntos (art. 169), R02-13 areas nao computaveis e R02-15 muros (Decreto 2.397), R02-18 prazos do parcelamento (Decreto 255), R02-19 PNCP (Decreto 700). Errados com certeza: 01, 13, 15. Chutes: 18, 19.',
          'ativo',
          jsonb_build_object('autoral',true,'hora_estimada',true,'dia_revisao',2))
  returning id into v_sess;
  insert into public.study_session_boards(user_id, session_id, board_id) values (v_user, v_sess, v_board);

  for r in select * from (values
    (1,'2.1','D','A','certo'),(2,'2.1','C','C','certo'),(3,'2.1','A','A','certo'),(4,'2.1','A','A','certo'),
    (5,'2.1','A','A','certo'),(6,'2.1','D','D','certo'),(7,'2.1','E','E','duvida'),(8,'2.1','A','E','duvida'),
    (9,'2.1','D','B','duvida'),(10,'2.1','C','C','certo'),(11,'2.1','E','B','duvida'),(12,'2.1','A','A','certo'),
    (13,'2.1','A','E','certo'),(14,'2.1','C','C','certo'),(15,'2.1','C','E','certo'),(16,'2.1','C','C','certo'),
    (17,'2.1','E','E','certo'),(18,'2.1','B','D','chute'),(19,'2.11','A','E','chute'),(20,'2.1','B','B','duvida')
  ) as t(q,unidade,marc,gab,cert) order by 1
  loop
    insert into public.questions(user_id, question_set_id, external_id, year, tags)
    values (v_user, v_set, 'REVLEG02-' || lpad(r.q::text,2,'0'), 2026,
            jsonb_build_object('banca','AUTORAL','autoral',true,'unidade',r.unidade,
              'prova_origem','Revisao legislacao Curitiba dia 2','marcada',r.marc,'gabarito_determinado',r.gab,'certeza',r.cert))
    returning id into v_q;
    insert into public.question_attempts(user_id, question_id, session_id, attempted_at, is_correct, contact_type)
    values (v_user, v_q, v_sess, v_ts, (r.marc = r.gab), 'primeira_tentativa');
    n_tot := n_tot + 1; if r.marc = r.gab then n_ok := n_ok + 1; end if;
  end loop;
  if n_tot <> 20 or n_ok <> 12 then raise exception 'dia2: contagem %/%', n_ok, n_tot; end if;

  insert into public.session_results(user_id, session_id, questions_total, correct_total, wrong_total,
                                     new_questions, review_questions, score, score_is_estimate, metadata)
  values (v_user, v_sess, 20, 12, 8, 20, 0, null, false,
          jsonb_build_object('observacao','questoes autorais para testar conhecimentos; nao sao da banca'));
end $$;
