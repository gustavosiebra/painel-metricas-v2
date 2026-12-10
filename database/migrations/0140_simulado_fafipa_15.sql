-- 0140 - Simulado FAFIPA 15 (Prefeitura de Curitiba), 26/11/2026
--
-- AUTORIZADO pelo usuario em 26/11/2026 ("atualiza painel e mapa"): enviou o resumo gerado por Simulado_15.html
-- ("Simulado 15 FAFIPA - 35/40 (70/80) ...").
--
-- RESULTADO: 35/40 = 87,5% | 70 de 80 pontos | 47 min de 240. LP 3/5 | INF 5/5 | CE 27/30.
--   NOVO RECORDE da serie (maximo anterior 34, simulados 13 e 14).
--   Serie de acertos: 30,31,31,31,32,29,28,28,32,33,28,33,34,34,35 (n=15, media 31,27).
--   Serie de CE: 23,22,22,24,24,21,20,19,22,24,19,24,25,24,27.
-- CORRECAO: automatica, pelo gabarito embutido no HTML (base64, conferido contra simulado_15_conteudo.json: identico).
--   Hora da sessao (14:00) e arbitraria; duracao e tempo por questao vieram do cronometro do HTML.
-- ATENCAO: 8 questoes de legislacao de Curitiba (Q11-Q18) sao AUTORAIS (nao da banca). LP vem do texto de Martha Batalha
--   (FAFIPA 2026). Gabaritos das questoes de Eng. Civil do TEC: ver 08_tec_cadernos/Questoes_Eng_Civil_S14_S15_gabarito_a_verificar.md.
--
-- ERROS (5): marcada -> gabarito, confianca, segundos
--   Q01 B -> E  LP 1.1.8  "ao governo americano" = objeto indireto (pagar A alguem); marcou complemento nominal   CERTEZA 116 s
--   Q04 A -> B  LP 1.1.6  "em" = preposicao com valor relacional; marcou conjuncao subordinativa integrante       duvida 174 s
--   Q28 D -> A  CE 2.5    topografia, aplicacoes (I a V; 4 alternativas originais); marcou I-IV, gabarito todas     duvida 63 s (TEC Tibagi 2019)
--   Q32 A -> B  CE 2.6    reducao de peso/volume por combustao controlada = incineracao; marcou pirolise           duvida 49 s (TEC Toledo 2016)
--   Q33 A -> D  CE 2.6    CONAMA 275/2001: cor azul = papel/papelao; marcou plastico (vermelho)                   duvida 49 s (TEC Toledo 2016)
-- Confianca dos 5 erros: Q01 certeza; Q04, Q28, Q32, Q33 duvida.
--
-- POR UNIDADE (CE): 2.1 7/7 | 2.2 2/2 | 2.3 2/2 | 2.4 3/3 | 2.5 1/2 | 2.6 5/7 | 2.9 4/4 | 2.10 2/2 | 2.11 1/1.
--   LP: 1.1.6 0/1, 1.1.8 1/2, 1.1.10 1/1, 1.1.11 1/1. INF: 1.2.7, 1.2.8, 1.2.9, 1.2.10, 1.2.14 todas 1/1.
-- Fronteiras de classificacao (minhas, inferencia): Q1 e Q5 em 1.1.8 (funcoes sintaticas / periodo composto); Q3 (porques) em 1.1.11;
--   Q10 (atalho do Chrome) em 1.2.10 (poderia ser 1.2.4); Q8 (Windows 11, antivirus) em 1.2.7; Q9 (prompt) em 1.2.14;
--   2.1.x agrupada em 2.1 como nos simulados anteriores; Q17 (ETP, Decreto 383/2023) em 2.11 (contratacoes).
-- Q23: confianca nao declarada ('23-'), respondida (nao esta em branco) e correta (gabarito E).

do $$
declare
  v_user  uuid := 'b0d56062-0a37-48de-ae34-5aa79be0aa2a';
  v_exam  uuid := '8dfb6aba-99fa-4513-8e23-1fb3d60fe68d';
  v_tpl   uuid := '59e345e4-02cd-4edb-8987-a566eb20d3c2';  -- PMC Curitiba
  v_b_lp  uuid := '9f08a4f7-cbfe-4229-ab16-f8ee2bd6d74f';
  v_b_inf uuid := 'ae44d810-271a-4e27-858f-520cbb7cd67b';
  v_b_ce  uuid := '199a8c4c-7df7-4bfa-a77c-859f5b296b1f';
  v_disc  uuid := '9c5b311e-c889-4442-bb0b-1a4a9689cccb';
  v_ts    timestamptz := '2026-11-26 14:00:00-03';
  v_set uuid; v_sess uuid; v_att uuid; v_q uuid;
  r record; n_tot int := 0; n_ok int := 0;
begin
  if exists (select 1 from public.question_sets where user_id=v_user and name='Simulado FAFIPA no 15 (questoes)') then
    raise notice '0140: Simulado 15 ja existe; nada a fazer'; return;
  end if;

  insert into public.question_sets(user_id, discipline_id, exam_id, name, source, status, metadata)
  values (v_user, v_disc, v_exam, 'Simulado FAFIPA no 15 (questoes)',
          'simulado proprio montado a partir de provas FAFIPA', 'inativo',
          jsonb_build_object('origem','migration 0140','simulado',15,
            'observacao','question_set tecnico, criado so para satisfazer a FK NOT NULL de questions.question_set_id; status inativo de proposito'))
  returning id into v_set;

  insert into public.study_sessions(user_id, occurred_at, exam_id, board_id, discipline_id, question_set_id,
                                    study_type, duration_minutes, notes, status, metadata)
  values (v_user, v_ts, v_exam, null, null, null, 'simulado', 47,
$n$Simulado FAFIPA no 15 — formato do Edital 5/2026-PMC.
RESULTADO: 35/40 = 87,5%. Pontuacao ponderada 70 de 80. Tempo 47 min de 240 (cronometro do HTML).
LP 3/5 | INF 5/5 | CE 27/30. NOVO RECORDE da serie (maximo anterior: 34, simulados 13 e 14).
Serie de acertos: 30, 31, 31, 31, 32, 29, 28, 28, 32, 33, 28, 33, 34, 34, 35 (n=15, media 31,27).
Serie de CE:      23, 22, 22, 24, 24, 21, 20, 19, 22, 24, 19, 24, 25, 24, 27.
ATENCAO: Q11-Q18 (legislacao de Curitiba) sao AUTORAIS (nao da banca); a maior parte das questoes de CE vem do TEC com gabarito do TEC.

ERROS (5):
  LP 1.1.8 — Q01 "ao governo americano" (pagar A alguem) = objeto indireto; marcou complemento nominal. Confianca c, 116 s.
  LP 1.1.6 — Q04 "em" = preposicao com valor relacional; marcou conjuncao subordinativa integrante. Duvida, 174 s.
  2.5 — Q28 aplicacoes da topografia (I a V, todas); marcou I-IV. Duvida, 63 s.
  2.6 — Q32 combustao controlada (reducao de peso e volume) = incineracao; marcou pirolise. Duvida, 49 s.
  2.6 — Q33 CONAMA 275/2001: azul = papel/papelao; marcou plastico. Duvida, 49 s.

O QUE ESTE SIMULADO MOSTRA:
  Confianca declarada: certeza 26/27 (96,3%); duvida 8/12 (66,7%); sem declarar 1/1.
  Calibracao boa: so 1 erro com certeza (Q01). Quatro dos cinco erros foram marcados como duvida e todos ja estavam na lista de revisao.
  LP caiu para 3/5 (1.1.8 funcoes sintaticas e 1.1.6 classes de palavras): tema recorrente (S12 Q04 e S13 Q04 tambem sobre 'que'/classes).
  CE 27/30, melhor da serie; 2.6 (residuos, ambiental) concentra 2 dos 3 erros de CE.
  Tempo: 47 min. Mais demoradas: Q02 344 s, Q03 281 s (ambas LP com duvida), Q17 175 s, Q04 174 s, Q14 150 s.

ACUMULADO (15 simulados, 600 questoes; LP e INF por bloco, CE por classificacao): LP 61/75 = 81,3% | INF 68/75 = 90,7% | CE 340/450 = 75,6%
TOTAL 469/600 = 78,2%.$n$,
          'ativo',
          jsonb_build_object('corte',48,'formato','Edital 5/2026-PMC: 5 LP + 5 Inf + 30 CE',
            'erros', jsonb_build_array(1,4,28,32,33),
            'marcadas', jsonb_build_object('1','B','4','A','28','D','32','A','33','A'),
            'gabaritos', jsonb_build_object('1','E','4','B','28','A','32','B','33','D'),
            'confianca_por_questao', '1c 2d 3d 4d 5c 6c 7c 8c 9c 10d 11c 12c 13c 14c 15c 16d 17d 18c 19c 20c 21c 22c 23- 24c 25c 26c 27c 28d 29c 30c 31d 32d 33d 34c 35c 36d 37c 38c 39d 40c',
            'confianca_resumo', jsonb_build_object('certeza','26/27','duvida','8/12','sem_declarar','1/1'),
            'tempo_por_questao_s', '1:116 2:344 3:281 4:174 5:73 6:24 7:15 8:8 9:19 10:59 11:112 12:60 13:41 14:150 15:14 16:69 17:175 18:23 19:27 20:75 21:65 22:21 23:11 24:125 25:24 26:21 27:9 28:63 29:49 30:16 31:75 32:49 33:49 34:5 35:37 36:69 37:15 38:20 39:68 40:16',
            'revisar_depois', jsonb_build_array(2,3,4,10,15,16,17,28,31,32,33,36,39),
            'recorde','35/40, acima do maximo anterior (34, simulados 13 e 14)',
            'acumulado_serie', jsonb_build_object('ce','340/450','lp','61/75','inf','68/75','pct',78.2,'acertos',469,'questoes',600,'simulados',15),
            'por_unidade_edital', jsonb_build_object('2.1','7/7','2.2','2/2','2.3','2/2','2.4','3/3','2.5','1/2','2.6','5/7','2.9','4/4','2.10','2/2','2.11','1/1'),
            'autorais_legislacao', 8, 'gabarito_a_verificar_tec', 'ver 08_tec_cadernos/Questoes_Eng_Civil_S14_S15_gabarito_a_verificar.md',
            'hora_estimada', true, 'fonte_tempo','cronometro do Simulado_15.html',
            'pontuacao_maxima',80,'pontuacao_ponderada',70,'tempo_oficial_min',240))
  returning id into v_sess;

  insert into public.session_results(user_id, session_id, questions_total, correct_total, wrong_total, new_questions,
                                     review_questions, score, score_is_estimate, metadata)
  values (v_user, v_sess, 40, 35, 5, 0, 0, 70, false,
          jsonb_build_object('escala_score','pontos ponderados pelo edital, maximo 80'));

  insert into public.exam_attempts(user_id, session_id, template_id, occurred_at, duration_minutes, origem, notes)
  values (v_user, v_sess, v_tpl, v_ts, 47, 'simulado',
          'Simulado FAFIPA no 15. 35/40 = 70 de 80 pontos em 47 min. LP 3/5, INF 5/5, CE 27/30. Recorde da serie.')
  returning id into v_att;
  insert into public.exam_attempt_blocks(user_id, attempt_id, block_id, correct, wrong) values
    (v_user, v_att, v_b_lp, 3, 2), (v_user, v_att, v_b_inf, 5, 0), (v_user, v_att, v_b_ce, 27, 3);

  for r in
    select * from (values
      ( 1,'LP','1.1.8','MARTHA BATALHA (FAFIPA)','B','E','c',116,'',null),
      ( 2,'LP','1.1.10','MARTHA BATALHA (FAFIPA)',null,'C','d',344,'',null),
      ( 3,'LP','1.1.11','MARTHA BATALHA (FAFIPA)',null,'C','d',281,'',null),
      ( 4,'LP','1.1.6','MARTHA BATALHA (FAFIPA)','A','B','d',174,'',null),
      ( 5,'LP','1.1.8','MARTHA BATALHA (FAFIPA)',null,'E','c',73,'',null),
      ( 6,'INF','1.2.9','TEC CM SAO JOSE DOS PINHAIS 2023',null,'B','c',24,'',null),
      ( 7,'INF','1.2.8','TEC FAZPREV 2023',null,'A','c',15,'',null),
      ( 8,'INF','1.2.7','TEC CM TAMBOARA 2026',null,'C','c',8,'',null),
      ( 9,'INF','1.2.14','TEC CM TAMBOARA 2026',null,'E','c',19,'',null),
      (10,'INF','1.2.10','TEC CM AMAPORA 2023',null,'D','d',59,'',null),
      (11,'CE','2.1','AUTORAL',null,'A','c',112,'',null),
      (12,'CE','2.1','AUTORAL',null,'E','c',60,'',null),
      (13,'CE','2.1','AUTORAL',null,'B','c',41,'',null),
      (14,'CE','2.1','AUTORAL',null,'B','c',150,'',null),
      (15,'CE','2.1','AUTORAL',null,'C','c',14,'',null),
      (16,'CE','2.1','AUTORAL',null,'D','d',69,'',null),
      (17,'CE','2.11','AUTORAL',null,'C','d',175,'',null),
      (18,'CE','2.1','AUTORAL',null,'A','c',23,'',null),
      (19,'CE','2.4','TEC PREF. TOLEDO (PR) 2016',null,'B','c',27,'',null),
      (20,'CE','2.4','CAMPO LARGO',null,'A','c',75,'',null),
      (21,'CE','2.4','TEC CM SAO JOSE DOS PINHAIS 2023',null,'A','c',65,'',null),
      (22,'CE','2.3','TEC PREF. TOLEDO (PR) 2016',null,'D','c',21,'',null),
      (23,'CE','2.3','TEC PREF. TOLEDO (PR) 2016',null,'E','-',11,'',null),
      (24,'CE','2.9','CAMPO LARGO',null,'C','c',125,'',null),
      (25,'CE','2.9','TEC CM SAO JOSE DOS PINHAIS 2023',null,'B','c',24,'',null),
      (26,'CE','2.2','TEC PREF. TOLEDO (PR) 2016',null,'E','c',21,'',null),
      (27,'CE','2.5','TEC EMDUR-TOLEDO 2015',null,'B','c',9,'',null),
      (28,'CE','2.5','TEC PREF. TIBAGI 2019','D','A','d',63,'',null),
      (29,'CE','2.6','TEC PREF. TOLEDO (PR) 2016',null,'C','c',49,'',null),
      (30,'CE','2.6','TEC PREF. TOLEDO (PR) 2016',null,'E','c',16,'',null),
      (31,'CE','2.6','TEC CISPAR 2024',null,'A','d',75,'',null),
      (32,'CE','2.6','TEC PREF. TOLEDO (PR) 2016','A','B','d',49,'',null),
      (33,'CE','2.6','TEC PREF. TOLEDO (PR) 2016','A','D','d',49,'',null),
      (34,'CE','2.10','CAMPO MOURAO',null,'D','c',5,'',null),
      (35,'CE','2.10','TRES BARRAS',null,'C','c',37,'',null),
      (36,'CE','2.9','TEC CAGEPAR 2016',null,'D','d',69,'',null),
      (37,'CE','2.2','TEC PREF. TOLEDO (PR) 2016',null,'D','c',15,'',null),
      (38,'CE','2.9','TEC CM SAO JOSE DOS PINHAIS 2023',null,'E','c',20,'',null),
      (39,'CE','2.6','TEC PREF. MARIALVA 2017',null,'D','d',68,'',null),
      (40,'CE','2.6','TEC PREF. TOLEDO (PR) 2016',null,'A','c',16,'',null)
    ) as t(q, bloco, unidade, prova, marcada, gab, conf, seg, _x, qorig)
    order by 1
  loop
    insert into public.questions(user_id, question_set_id, external_id, year, tags, metadata)
    values (v_user, v_set, 'S15 Q' || lpad(r.q::text,2,'0'), 2026,
            jsonb_strip_nulls(jsonb_build_object('questao',r.q,'unidade',r.unidade,'gabarito',r.gab,'simulado',15,
              'prova_origem',r.prova,'questao_origem',r.qorig,'marcada',r.marcada)),
            jsonb_build_object('carregado_por','migration 0140'))
    returning id into v_q;
    insert into public.question_attempts(user_id, question_id, session_id, attempted_at, is_correct, contact_type,
                                         time_seconds, metadata)
    values (v_user, v_q, v_sess, v_ts, (r.marcada is null), 'primeira_tentativa', r.seg,
            jsonb_build_object('carregado_por','migration 0140','confianca',
              case r.conf when 'c' then 'certeza' when 'd' then 'duvida' when 'x' then 'chute' else 'sem_marcar' end));
    n_tot := n_tot + 1; if r.marcada is null then n_ok := n_ok + 1; end if;
  end loop;

  if n_tot <> 40 then raise exception '0140: esperava 40 questoes, inseri %', n_tot; end if;
  if n_ok  <> 35 then raise exception '0140: esperava 35 acertos, contei %', n_ok; end if;
  raise notice '0140: Simulado FAFIPA 15 registrado: 35/40';
end $$;
