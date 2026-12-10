-- 0141 - Simulado 03 do Projeto Sensei (Prefeitura de Curitiba), 29/11/2026
--
-- AUTORIZADO pelo usuario em 29/11/2026: "vamos analisar e fazer todas as consideracoes que
-- sempre fazemos, sem esquecer de colocar no painel, mapa, etc".
--
-- PROVA: SIMULADO 3 - PROJETO SENSEI CURITIBA, 40 questoes (LP 01-05, INF 06-10, CE 11-40).
--   Arquivo FAFIPA/02_simulados/externos/Sensei_03.pdf (impresso em PDF, SEM gabarito e com a
--   folha de resposta em branco).
-- RESULTADO: 32/40 = 64,00 pontos (2 por questao) | 91 min de 240 (informado pelo usuario).
--   LP 4/5 | INF 5/5 | CE 23/30 (76,7%).
--   Ranking da turma NAO informado: nao gravado.
--
-- RESSALVA: correcao AUTODECLARADA. O usuario enviou 8 telas do Planeja (gabarito comentado,
--   filtro "so as que nao acertei") com as questoes 5, 12, 14, 25, 33, 34, 35 e 36. As 32
--   restantes entram como acerto por diferenca, sem verificacao independente.
--   score_is_estimate = true. Hora da sessao (14:00) arbitraria. Sem tempo nem confianca por questao.
--
-- ERROS (marcada -> gabarito do comentario do Planeja; % da turma que acertou, n pequeno):
--   05 C -> E  LP 1.1.2   funcoes da linguagem (Jakobson): F-V-F-F                       0%
--   12 D -> C  CE 2.1     LOM Curitiba art. 72, XI: contas ate 90 dias apos o exercicio    0%
--                         CONFERIDO na LOM consolidada 01/07/2025 (pasta 04_leis_normas)
--   14 C -> B  CE 2.1     Lei 15.511/2019 art. 133: SEVB = 80 m ou metade da quadra        0%
--                         CONFERIDO no texto da lei (pasta 04_leis_normas)
--   25 D -> C  CE 2.4     NBR 6122:2022 item 7.6.2: area comprimida >= 2/3 (caract.) ou 50% (calculo)  50%
--                         CONFERIDO na NBR da pasta
--   33 B -> C  CE 2.10    NBR 13752:2024 item 6.4.2: vistoria de analise comparativa de conformidade  50%
--                         CONFERIDO na NBR da pasta (OCR)
--   34 D -> B  CE 2.8     NBR 12721: areas comuns de divisao proporcional / nao proporcional  50%
--                         NORMA NAO esta na pasta; gabarito so do comentario do Planeja
--   35 B -> D  CE 2.2     camada separadora (impermeabilizacao multicamada)                0%
--                         definicao conferida na NBR 9575:2010 item 3.29
--   36 E -> C  CE 2.9     fissuras horizontais sob laje de cobertura: dilatacao termica    50%
--                         sem norma; comentario do Planeja
-- POR UNIDADE (CE): 2.1 2/4 | 2.11 5/5 | 2.3 3/3 | 2.4 2/3 | 2.5 4/4 | 2.6 1/1 | 2.9 3/4
--   2.10 1/2 | 2.8 1/2 | 2.2 0/1 | 2.7 1/1
-- Classificacao feita por mim lendo cada enunciado. Fronteiras: 5 (2 e nao 1.1.4); 2 crase em 1.1.8
--   (sem item proprio no edital, como na 0052); 9 em 1.2.6; 10 em 1.2.1; 13 (Decreto 383) em 2.1;
--   26 (drenagem na Lei 11.445) em 2.5; 38 (BIM) em 2.8.

do $$
declare
  v_user  uuid := 'b0d56062-0a37-48de-ae34-5aa79be0aa2a';
  v_exam  uuid := '8dfb6aba-99fa-4513-8e23-1fb3d60fe68d';
  v_board uuid := '7f5d84db-b2c4-4548-be17-372fea7cb07a';  -- Multibanca
  v_tpl   uuid := '59e345e4-02cd-4edb-8987-a566eb20d3c2';  -- PMC Curitiba
  v_b_lp  uuid := '9f08a4f7-cbfe-4229-ab16-f8ee2bd6d74f';
  v_b_inf uuid := 'ae44d810-271a-4e27-858f-520cbb7cd67b';
  v_b_ce  uuid := '199a8c4c-7df7-4bfa-a77c-859f5b296b1f';
  v_ts    timestamptz := '2026-11-29 14:00:00-03';
  v_set uuid; v_sess uuid; v_att uuid; v_q uuid;
  r record;
  n_tot int := 0; n_ok int := 0;
begin
  if exists (select 1 from public.question_sets
              where user_id=v_user and name='Simulado Sensei 03 — Prefeitura de Curitiba') then
    raise notice '0141: Sensei 03 ja existe; nada a fazer'; return;
  end if;

  insert into public.question_sets(user_id, exam_id, discipline_id, name, source, status, learning_level, metadata)
  values (v_user, v_exam, '9c5b311e-c889-4442-bb0b-1a4a9689cccb', 'Simulado Sensei 03 — Prefeitura de Curitiba',
          'Projeto Sensei da Aprovacao — planeja.senseiconcursos.com.br', 'ativo', 'novo',
          jsonb_build_object('banca','SENSEI',
            'formato','40 questoes: LP 01-05, INF 06-10, CE 11-40 (igual ao edital 5/2026-PMC)',
            'tempo_oficial_min',240,'arquivo','FAFIPA/02_simulados/externos/Sensei_03.pdf',
            'observacao','banca Sensei; NAO e FAFIPA'))
  returning id into v_set;

  insert into public.study_sessions(user_id, occurred_at, exam_id, board_id, discipline_id, question_set_id,
                                    study_type, duration_minutes, notes, status, metadata)
  values (v_user, v_ts, v_exam, v_board, null, v_set, 'simulado', 91,
          'Simulado 03 do Projeto Sensei (Curitiba). 40 questoes em 91 min de 240. 32 acertos = 64/80. LP 4/5, INF 5/5, CE 23/30. Correcao autodeclarada: 8 erros informados; gabarito oficial nao fornecido na prova. Ranking da turma nao informado. Hora arbitraria.',
          'ativo',
          jsonb_build_object('banca','SENSEI','sensei',3,'tempo_permitido_min',240,'tempo_usado_pct',37.9,
            'min_por_questao',2.3,'pontos_escala_curitiba',64.00,'hora_estimada',true,
            'correcao','autodeclarada: usuario enviou as 8 questoes erradas (Planeja, gabarito comentado)'))
  returning id into v_sess;

  insert into public.study_session_boards(user_id, session_id, board_id) values (v_user, v_sess, v_board);

  -- (numero, bloco, unidade, marcada se errou, gabarito, confianca, fonte)
  for r in
    select * from (values
      ( 1,'LP','1.1.1',null,null,null,null),
      ( 2,'LP','1.1.8',null,null,null,null),
      ( 3,'LP','1.1.9',null,null,null,null),
      ( 4,'LP','1.1.10',null,null,null,null),
      ( 5,'LP','1.1.2','C','E','alta','Planeja: F-V-F-F (Jakobson)'),
      ( 6,'INF','1.2.9',null,null,null,null),
      ( 7,'INF','1.2.4',null,null,null,null),
      ( 8,'INF','1.2.10',null,null,null,null),
      ( 9,'INF','1.2.6',null,null,null,null),
      (10,'INF','1.2.1',null,null,null,null),
      (11,'CE','2.1',null,null,null,null),
      (12,'CE','2.1','D','C','alta','LOM Curitiba art. 72 XI, conferido na lei'),
      (13,'CE','2.1',null,null,null,null),
      (14,'CE','2.1','C','B','alta','Lei 15.511/2019 art. 133, conferido na lei'),
      (15,'CE','2.11',null,null,null,null),
      (16,'CE','2.11',null,null,null,null),
      (17,'CE','2.11',null,null,null,null),
      (18,'CE','2.11',null,null,null,null),
      (19,'CE','2.11',null,null,null,null),
      (20,'CE','2.3',null,null,null,null),
      (21,'CE','2.3',null,null,null,null),
      (22,'CE','2.3',null,null,null,null),
      (23,'CE','2.4',null,null,null,null),
      (24,'CE','2.4',null,null,null,null),
      (25,'CE','2.4','D','C','alta','NBR 6122:2022 item 7.6.2, conferido'),
      (26,'CE','2.5',null,null,null,null),
      (27,'CE','2.5',null,null,null,null),
      (28,'CE','2.6',null,null,null,null),
      (29,'CE','2.9',null,null,null,null),
      (30,'CE','2.9',null,null,null,null),
      (31,'CE','2.9',null,null,null,null),
      (32,'CE','2.10',null,null,null,null),
      (33,'CE','2.10','B','C','alta','NBR 13752:2024 item 6.4.2, conferido (OCR)'),
      (34,'CE','2.8','D','B','media','NBR 12721 nao esta na pasta; comentario do Planeja'),
      (35,'CE','2.2','B','D','alta','NBR 9575:2010 item 3.29 (camada separadora)'),
      (36,'CE','2.9','E','C','media','comentario do Planeja; sem norma'),
      (37,'CE','2.7',null,null,null,null),
      (38,'CE','2.8',null,null,null,null),
      (39,'CE','2.5',null,null,null,null),
      (40,'CE','2.5',null,null,null,null)
    ) as t(q, bloco, unidade, marcada, gab, conf, fonte)
    order by 1
  loop
    insert into public.questions(user_id, question_set_id, external_id, year, tags)
    values (v_user, v_set, 'SENSEI03-' || lpad(r.q::text,2,'0'), 2026,
            jsonb_strip_nulls(jsonb_build_object(
              'banca','SENSEI','sensei',3,'questao_sensei',r.q,'bloco',r.bloco,'unidade',r.unidade,
              'prova_origem','SENSEI 03 - Curitiba','marcada',r.marcada,
              'gabarito_oficial_indisponivel',true,
              'gabarito_determinado',r.gab,'gabarito_confianca',r.conf,'gabarito_fonte',r.fonte)))
    returning id into v_q;

    insert into public.question_attempts(user_id, question_id, session_id, attempted_at, is_correct, contact_type)
    values (v_user, v_q, v_sess, v_ts, (r.marcada is null), 'primeira_tentativa');
    n_tot := n_tot + 1;
    if r.marcada is null then n_ok := n_ok + 1; end if;
  end loop;

  if n_tot <> 40 then raise exception '0141: esperava 40 questoes, inseri %', n_tot; end if;
  if n_ok  <> 32 then raise exception '0141: esperava 32 acertos, contei %', n_ok; end if;

  insert into public.session_results(user_id, session_id, questions_total, correct_total, wrong_total,
                                     new_questions, review_questions, score, score_is_estimate, metadata)
  values (v_user, v_sess, 40, 32, 8, 40, 0, 64.00, true,
          jsonb_build_object('escala','2,00 pontos por questao (80 na objetiva)',
            'por_bloco', jsonb_build_object(
              'LP',  jsonb_build_object('n',5,'acertos',4,'pct',80.0),
              'INF', jsonb_build_object('n',5,'acertos',5,'pct',100.0),
              'CE',  jsonb_build_object('n',30,'acertos',23,'pct',76.7)),
            'score_is_estimate_porque','gabarito oficial no Planeja nao fornecido na prova; correcao autodeclarada'));

  insert into public.exam_attempts(user_id, template_id, occurred_at, origem, duration_minutes, session_id, notes)
  values (v_user, v_tpl, v_ts, 'simulado', 91, v_sess,
          'Simulado 03 do Projeto Sensei (Multibanca, NAO e FAFIPA). 32/40 = 64 de 80 em 91 min de 240. LP 4/5, INF 5/5, CE 23/30. Correcao AUTODECLARADA (erros 5, 12, 14, 25, 33, 34, 35, 36); 32 acertos por diferenca. Hora arbitraria.')
  returning id into v_att;

  insert into public.exam_attempt_blocks(user_id, attempt_id, block_id, correct, wrong)
  values (v_user, v_att, v_b_lp, 4, 1), (v_user, v_att, v_b_inf, 5, 0), (v_user, v_att, v_b_ce, 23, 7);

  raise notice '0141: Sensei 03 gravado - 40 questoes, 32 acertos, 91 min';
end $$;
