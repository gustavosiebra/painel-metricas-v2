-- COPIA DE REFERENCIA do que esta registrado em supabase_migrations.schema_migrations (version 20261113160515, name sensei_01_vinculo_concurso_banca_e_data).
-- NAO aplicar: o arquivo do repositorio e 0116_sensei_01_vinculo_concurso_banca_e_data.sql. Ver database/migrations/DIVERGENCIAS.md.

do $$
declare
  v_user  uuid := 'b0d56062-0a37-48de-ae34-5aa79be0aa2a';
  v_exam  uuid := '8dfb6aba-99fa-4513-8e23-1fb3d60fe68d';
  v_board uuid := '7f5d84db-b2c4-4548-be17-372fea7cb07a';
  v_set   uuid;
  v_sess  uuid;
  n int;
begin
  select id into v_set from public.question_sets
   where user_id = v_user and name = 'Simulado Sensei 01 — Prefeitura de Curitiba';
  if v_set is null then raise exception '0116: question_set do Sensei 01 nao encontrado'; end if;

  select id into v_sess from public.study_sessions
   where user_id = v_user and question_set_id = v_set and study_type = 'simulado';
  if v_sess is null then raise exception '0116: sessao do Sensei 01 nao encontrada'; end if;

  update public.study_sessions
     set exam_id       = v_exam,
         board_id      = v_board,
         discipline_id = null,
         occurred_at   = '2026-11-13 11:30:00-03',
         metadata      = metadata || jsonb_build_object(
           'hora_estimada', true,
           'hora_estimada_nota','so o dia e a duracao de 89 min sao informados pelo usuario; a hora e arbitraria',
           'corrigido_em','2026-11-13',
           'corrigido_por','migration 0116: a sessao estava sem exam_id e sem board_id e por isso nao aparecia no painel; a data estava em 12/11 por presuncao minha')
   where id = v_sess;

  update public.question_sets set exam_id = v_exam where id = v_set and exam_id is null;

  insert into public.study_session_boards(user_id, session_id, board_id)
  select v_user, v_sess, v_board
   where not exists (select 1 from public.study_session_boards
                      where session_id = v_sess and board_id = v_board);

  update public.question_attempts qa
     set attempted_at = '2026-11-13 11:30:00-03'
    from public.questions q
   where q.id = qa.question_id and q.user_id = v_user and q.tags->>'banca' = 'SENSEI';
  get diagnostics n = row_count;
  if n <> 40 then raise exception '0116: esperava 40 tentativas, reposicionei %', n; end if;

  raise notice '0116 ok';
end $$;
