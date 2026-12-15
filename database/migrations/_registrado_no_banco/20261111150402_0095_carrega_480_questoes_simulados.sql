-- COPIA DE REFERENCIA do que esta registrado em supabase_migrations.schema_migrations (version 20261111150402, name 0095_carrega_480_questoes_simulados).
-- NAO aplicar: o arquivo do repositorio e 0095_carrega_480_questoes_simulados.sql. Ver database/migrations/DIVERGENCIAS.md.

-- 0095 — Carrega as 480 questoes dos simulados 1 a 12 em questions/question_attempts.
-- Cabecalho completo (procedencia, auditoria, limitacoes) em
-- database/migrations/0095_carrega_480_questoes_simulados.sql
-- Resumo: as duas tabelas estavam VAZIAS e 37 topicos do edital apareciam
-- "nao_estudado" com questoes ja resolvidas. A unidade gravada e a REVISAO
-- MANUAL de 11/11/2026 — os rotulos impressos nos simulados erraram 22,6%
-- em Conhecimentos Especificos (71 corrigidas de 314 revisadas a mao).
-- CE por unidade (2.1-2.11); Portugues e Informatica por subitem, sem revisao
-- integral. Valores especiais: FORA, IND, ANULADA.
-- Os dados vieram da tabela de staging public._carga_0095, carregada no mesmo
-- dia e descartada ao final.
do $$
declare
  v_user  uuid := 'b0d56062-0a37-48de-ae34-5aa79be0aa2a';
  v_exam  uuid; v_disc uuid; v_board uuid; v_qs uuid; v_qid uuid;
  n_q int := 0; n_a int := 0; v_s int; rq record;
begin
  select id into v_exam from public.exams
   where user_id = v_user and name = 'Prefeitura de Curitiba 2026';
  if v_exam is null then raise exception 'concurso de Curitiba nao encontrado'; end if;
  select id into v_disc from public.disciplines where user_id = v_user limit 1;
  select id into v_board from public.exam_boards where name ilike '%fafipa%' limit 1;

  if exists (select 1 from public.questions where user_id = v_user and tags ? 'simulado') then
    raise notice '0095 ja aplicada; nada a fazer'; return;
  end if;
  if (select count(*) from public._carga_0095) <> 480 then
    raise exception 'staging _carga_0095 nao tem 480 linhas';
  end if;

  for v_s in select distinct s from public._carga_0095 order by 1 loop
    insert into public.question_sets(user_id, discipline_id, exam_id, name, source,
                                     status, learning_level, metadata)
    values (v_user, v_disc, v_exam,
            'Simulado FAFIPA no ' || v_s || ' (questoes)',
            'simulado proprio montado a partir de provas FAFIPA',
            'inativo', 'novo',
            jsonb_build_object('origem','migration 0095','simulado',v_s,
              'observacao','question_set tecnico, criado so para satisfazer a FK NOT NULL de questions.question_set_id; status inativo de proposito para nao entrar nas views de caderno'))
    returning id into v_qs;

    for rq in select * from public._carga_0095 where s = v_s order by q loop
      insert into public.questions(user_id, question_set_id, external_id, board_id, year, tags, metadata)
      values (v_user, v_qs,
              format('S%s Q%s', lpad(rq.s::text,2,'0'), lpad(rq.q::text,2,'0')),
              v_board, 2026,
              jsonb_strip_nulls(jsonb_build_object(
                'unidade', rq.unidade, 'simulado', rq.s, 'questao', rq.q,
                'prova_origem', rq.prova, 'questao_origem', rq.qorig,
                'gabarito', rq.gab, 'marcada', nullif(rq.marc,''))),
              jsonb_build_object('carregado_por','migration 0095','em','2026-11-11'))
      returning id into v_qid;
      n_q := n_q + 1;

      insert into public.question_attempts(user_id, question_id, session_id, attempted_at,
                                           contact_type, is_correct, metadata)
      select v_user, v_qid, ss.id, ss.occurred_at, 'primeira_tentativa', rq.ok,
             jsonb_build_object('carregado_por','migration 0095')
        from public.study_sessions ss
       where ss.user_id = v_user and ss.study_type = 'simulado'
         and ss.notes like 'Simulado FAFIPA no ' || rq.s || ' %';
      n_a := n_a + 1;
    end loop;
  end loop;

  if n_q <> 480 or n_a <> 480 then
    raise exception 'carga incompleta: % questoes, % tentativas', n_q, n_a;
  end if;
  raise notice '0095: % questoes e % tentativas carregadas', n_q, n_a;
end $$;
