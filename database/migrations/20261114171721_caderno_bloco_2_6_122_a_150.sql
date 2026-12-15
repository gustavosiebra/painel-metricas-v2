-- Exportado em 16/12/2026 de supabase_migrations.schema_migrations (version 20261114171721, name caderno_bloco_2_6_122_a_150).
-- O arquivo nao existia no repositorio (auditoria docs/06, D1). Conteudo identico ao aplicado no banco.

-- 0118 — Bloco 2.6 do caderno FAFIPA (122-150), 50 min, 14/11/2026
-- AUTORIZADO pelo usuario. Folha de respostas manuscrita, lida por imagem.
-- 29 questoes = a unidade 2.6 Saneamento e Meio Ambiente inteira do caderno.
-- 21 acertos / 8 erros = 72,4%.
-- 142, 143 e 144 nao tem gabarito oficial da banca; as letras que ele marcou
-- (D, C, A) BATEM com as que eu havia determinado pela NBR 9649 na 0111
-- (gabaritos_determinados.json). Entram como acerto com gabarito determinado.
-- O mesmo vale para 127, 135, 136, 137 e 138: a folha dele confirma as 8
-- determinacoes, nenhuma divergencia.
-- RESSALVA: 128, 129, 131, 132 e 150 sao leis municipais de Campo Mourao e
-- Matinhos (planos municipais de saneamento e residuos), parte do vazamento
-- mapeado na 0113. O usuario mandou deixar a classificacao como esta; marco so
-- com tags.lei_municipal_alheia para poder descontar na leitura.
do $$
declare
  v_user uuid := 'b0d56062-0a37-48de-ae34-5aa79be0aa2a';
  v_exam uuid := '8dfb6aba-99fa-4513-8e23-1fb3d60fe68d';
  v_board uuid := 'e7e5c690-d2a7-4335-b55c-2bdfff4563db';
  v_disc uuid := '910b8aaf-105a-4a84-9835-59c27ff21c6b';
  v_set  uuid := '48c93813-9322-4138-89fe-13fc383479d2';
  v_sess uuid; v_q uuid; r record; n_ok int := 0; n_tot int := 0;
begin
  insert into public.study_sessions(user_id, occurred_at, exam_id, board_id, discipline_id,
         question_set_id, study_type, duration_minutes, notes, status, metadata)
  values (v_user, '2026-11-14 10:00:00-03', v_exam, v_board, v_disc, v_set, 'questao', 50,
          'Caderno FAFIPA, bloco 122-150 (unidade 2.6 Saneamento e Meio Ambiente inteira), 29 questoes em 50 min. 21 acertos, 8 erros.',
          'ativo', jsonb_build_object('bloco','122-150','unidade','2.6','hora_estimada',true))
  returning id into v_sess;

  insert into public.study_session_boards(user_id, session_id, board_id)
  values (v_user, v_sess, v_board);

  for r in select * from (values
      (122,'D','D'),(123,'E','E'),(124,'B','B'),(125,'E','E'),(126,'B','B'),
      (127,'D','D'),(128,'C','C'),(129,'A','A'),(130,'C','C'),
      (131,'A','D'),(132,'D','D'),(133,'A','E'),(134,'D','D'),(135,'A','A'),
      (136,'C','B'),(137,'B','D'),(138,'C','C'),(139,'B','B'),(140,'A','A'),
      (141,'B','C'),(142,'D','D'),(143,'C','C'),(144,'A','A'),(145,'E','E'),
      (146,'D','A'),(147,'C','B'),(148,'A','B'),(149,'B','B'),(150,'B','B')
    ) as t(q, gab, marc)
  loop
    select id into v_q from public.questions
     where user_id=v_user and tags ? 'questao_caderno' and (tags->>'questao_caderno')::int=r.q;
    if v_q is null then
      insert into public.questions(user_id, question_set_id, external_id, year, tags)
      values (v_user, v_set, 'FAFIPA-CAD-'||lpad(r.q::text,3,'0'), 2026,
        jsonb_build_object('caderno','FAFIPA','questao_caderno',r.q,'unidade','2.6',
          'prova_origem','CADERNO FAFIPA','gabarito',r.gab,'marcada',r.marc)
        || case when r.q in (127,135,136,137,138,142,143,144)
             then jsonb_build_object('gabarito_determinado',r.gab,'gabarito_confianca','alta',
                  'gabarito_fonte','sem gabarito oficial da banca; determinado na migration 0111 e CONFIRMADO pela folha de respostas do usuario em 14/11/2026')
             else '{}'::jsonb end
        || case when r.q in (128,129,131,132,150)
             then jsonb_build_object('lei_municipal_alheia',true,
                  'nota','lei municipal de Campo Mourao / Matinhos (plano de saneamento ou de residuos); nao vale para Curitiba. Ver migration 0113')
             else '{}'::jsonb end)
      returning id into v_q;
    end if;

    insert into public.question_attempts(user_id, question_id, session_id, attempted_at,
                                         is_correct, contact_type)
    values (v_user, v_q, v_sess, '2026-11-14 10:00:00-03', r.gab = r.marc, 'primeira_tentativa');
    n_tot := n_tot + 1;
    if r.gab = r.marc then n_ok := n_ok + 1; end if;
  end loop;

  if n_tot <> 29 then raise exception '0118: esperava 29 questoes, inseri %', n_tot; end if;
  if n_ok  <> 21 then raise exception '0118: esperava 21 acertos, contei %', n_ok; end if;

  insert into public.session_results(user_id, session_id, questions_total, correct_total,
         wrong_total, new_questions, review_questions, score, score_is_estimate, metadata)
  values (v_user, v_sess, 29, 21, 8, 29, 0, round(100.0*21/29,1), false,
    jsonb_build_object('unidade','2.6','bloco','122-150','min_por_questao',round(50.0/29,2),
      'descontando_lei_municipal_alheia', jsonb_build_object('n',24,'acertos',17,'pct',70.8)));

  raise notice '0118 ok';
end $$;
