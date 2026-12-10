-- 0142 - Revisao de legislacao de Curitiba, dia 1 (30/11/2026): 17/20
--
-- AUTORIZADO pelo usuario em 30/11/2026: "coloque no painel ... 16 minutos ... na observacao
-- que sao questoes autorais pra testar os conhecimentos".
-- FONTE: resumo copiado do HTML Revisao_Legislacao_Curitiba (02_simulados), 20 questoes autorais
--   (Claude), com artigo e comentario. NAO sao da banca; servem para testar conhecimento.
-- RESSALVAS: duracao 16 min informada pelo usuario ("acho que foi isso"), nao medida (o HTML nao
--   guardava o tempo no resumo). Hora da sessao (20:00) arbitraria. Letra marcada nos 3 erros
--   nao informada. Certeza: R01-05 errada com certeza; nenhuma chute/nao lembrava.
-- ERROS: R01-05 Lei 15.511 art. 133 (SEVB: 80 m ou metade da quadra, o que for atingido primeiro)
--        R01-06 Lei 15.511 art. 34 (zonas: ZC, ZR, ZUM, ZDE; "ZEE" nao existe)
--        R01-19 Lei 6.766 art. 3o p.unico III (declividade >= 30%; texto da pasta e OCR)
do $$
declare
  v_user uuid := 'b0d56062-0a37-48de-ae34-5aa79be0aa2a';
  v_exam uuid := '8dfb6aba-99fa-4513-8e23-1fb3d60fe68d';
  v_board uuid := '7f5d84db-b2c4-4548-be17-372fea7cb07a';
  v_ts timestamptz := '2026-11-30 20:00:00-03';
  v_set uuid; v_sess uuid; v_q uuid; r record; n_tot int := 0; n_ok int := 0;
begin
  if exists (select 1 from public.question_sets where user_id=v_user and name='Revisão de legislação Curitiba — dia 1 (autoral)') then
    raise notice '0142: ja existe'; return;
  end if;
  insert into public.question_sets(user_id, exam_id, discipline_id, name, source, status, learning_level, metadata)
  values (v_user, v_exam, '9c5b311e-c889-4442-bb0b-1a4a9689cccb', 'Revisão de legislação Curitiba — dia 1 (autoral)',
          'Questoes autorais (Claude) - HTML Revisao_Legislacao_Curitiba', 'ativo', 'novo',
          jsonb_build_object('banca','AUTORAL','observacao','Questoes autorais para testar os conhecimentos de legislacao de Curitiba; nao sao da banca FAFIPA.',
            'arquivo','FAFIPA/02_simulados/Revisao_Legislacao_Curitiba_dias_1-5.html'))
  returning id into v_set;

  insert into public.study_sessions(user_id, occurred_at, exam_id, board_id, discipline_id, question_set_id,
                                    study_type, duration_minutes, notes, status, metadata)
  values (v_user, v_ts, v_exam, v_board, null, v_set, 'questao', 16,
          'Revisao de legislacao de Curitiba, dia 1: 17/20. QUESTOES AUTORAIS para testar os conhecimentos (nao sao da banca). Erros: SEVB (Lei 15.511 art. 133, errada com certeza), zonas (art. 34) e declividade (Lei 6.766). Duracao de 16 min informada pelo usuario, nao medida.',
          'ativo',
          jsonb_build_object('autoral',true,'hora_estimada',true,'duracao_estimada',true,'dia_revisao',1))
  returning id into v_sess;
  insert into public.study_session_boards(user_id, session_id, board_id) values (v_user, v_sess, v_board);

  for r in select * from (values
    (1,'2.1',null,null),(2,'2.1',null,null),(3,'2.1',null,null),(4,'2.1',null,null),
    (5,'2.1','desconhecida','certeza'),(6,'2.1','desconhecida',null),(7,'2.1',null,null),(8,'2.1',null,null),
    (9,'2.1',null,null),(10,'2.1',null,null),(11,'2.11',null,null),(12,'2.11',null,null),(13,'2.1',null,null),
    (14,'2.1',null,null),(15,'2.1',null,null),(16,'2.1',null,null),(17,'2.1',null,null),(18,'2.1',null,null),
    (19,'2.1','desconhecida',null),(20,'2.11',null,null)) as t(q,unidade,marcada,certeza) order by 1
  loop
    insert into public.questions(user_id, question_set_id, external_id, year, tags)
    values (v_user, v_set, 'REVLEG01-' || lpad(r.q::text,2,'0'), 2026,
            jsonb_strip_nulls(jsonb_build_object('banca','AUTORAL','autoral',true,'unidade',r.unidade,
              'prova_origem','Revisao legislacao Curitiba dia 1','marcada',r.marcada,'certeza',r.certeza)))
    returning id into v_q;
    insert into public.question_attempts(user_id, question_id, session_id, attempted_at, is_correct, contact_type)
    values (v_user, v_q, v_sess, v_ts, (r.marcada is null), 'primeira_tentativa');
    n_tot := n_tot + 1; if r.marcada is null then n_ok := n_ok + 1; end if;
  end loop;
  if n_tot <> 20 or n_ok <> 17 then raise exception '0142: contagem %/%', n_ok, n_tot; end if;

  insert into public.session_results(user_id, session_id, questions_total, correct_total, wrong_total,
                                     new_questions, review_questions, score, score_is_estimate, metadata)
  values (v_user, v_sess, 20, 17, 3, 20, 0, null, false,
          jsonb_build_object('observacao','questoes autorais para testar conhecimentos; nao sao da banca'));
  raise notice '0142: gravado 17/20';
end $$;

-- ATUALIZACAO 30/11/2026 (dados, nao DDL): o usuario colou o resumo do HTML novo com as letras marcadas.
-- Erros: R01-05 marcou C (certa D, certeza); R01-06 marcou C (certa D, duvida); R01-19 marcou E (certa B, duvida).
-- Duvida em 9 questoes: 04, 06, 10, 11, 12, 15, 18, 19, 20. Aplicado em questions.tags
-- (marcada, gabarito_determinado, certeza) via update. Tempo "0 min" do resumo ignorado (pagina reaberta); mantidos 16 min estimados.

-- DIA 2 (01/12/2026): 12/20 em 17 min, aplicado via migration "revisao_legislacao_dia2" (dados no mesmo padrao do dia 1;
-- question_set 'Revisão de legislação Curitiba — dia 2 (autoral)', externos REVLEG02-01..20). Erros: 01, 08, 09, 11, 13, 15, 18, 19.
-- Certeza: errados com certeza 01, 13, 15; chutes 18 e 19. Marcadas e gabaritos gravados em questions.tags.

-- DEDUP DIA 2 (01/12/2026): o usuario ja tinha registrado o dia 2 (sessao 15b46e85, 10 min, 12/20, conjunto
-- "Topicos Mesclados 2.1"). Removi minha sessao duplicada (a92588c1, 17 min) e movi as 20 tentativas por questao
-- para a sessao do usuario. Duracao mantida em 10 min (valor do usuario); o timer do HTML marcou 17 min.
-- Dia 1 (22aaaeee) nao tinha duplicata.
