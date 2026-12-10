-- 0136 - Simulado FAFIPA 14 (Prefeitura de Curitiba), 25/11/2026
--
-- AUTORIZADO pelo usuario em 25/11/2026 ("vamos la"): enviou o resumo gerado por Simulado_14.html
-- ("Simulado 14 FAFIPA - 34/40 (68/80) ...") e aceitou o registro na rotina de sempre.
--
-- RESULTADO: 34/40 = 85,0% | 68 de 80 pontos | 43 min de 240. LP 5/5 | INF 5/5 | CE 24/30.
--   Empata o recorde da serie (34, simulado 13). Serie de acertos: 30,31,31,31,32,29,28,28,32,33,28,33,34,34 (n=14, media 31,0).
--   Serie de CE: 23,22,22,24,24,21,20,19,22,24,19,24,25,24.
-- CORRECAO: automatica, pelo gabarito embutido no HTML (versao reconstruida em 25/11/2026).
--   Hora da sessao (14:00) e arbitraria; duracao e tempo por questao vieram do cronometro do HTML.
-- ATENCAO: simulado reconstruido: 7 questoes de legislacao de Curitiba sao AUTORAIS (nao da banca) e
--   LP vem do texto de Martha Batalha (FAFIPA). Cinco questoes de Eng. Civil do TEC tem gabarito do TEC
--   marcado "a verificar" (TEC 24 e 96 neste simulado).
--
-- ERROS (6): marcada -> gabarito, confianca, segundos
--   Q12 B -> A  CE 2.1  LO Curitiba art. 152: Plano Diretor = 2/3 da Camara, 2 votacoes, intersticio 10 dias   duvida  51 s (autoral)
--   Q15 E -> A  CE 2.1  Decreto 2.397/2023 arts. 30, 40, 41 (V/F): marcou o inverso exato (F,F,V,V; certo V,V,F,F)  duvida 123 s (autoral)
--   Q21 D -> E  CE 2.4  indice de vazios e = Vv/Vs = 0,90/1,20 = 0,75; marcou 1,333 (Vs/Vv)    CERTEZA 109 s (TEC Toledo 2016, pos. 13)
--   Q25 A -> E  CE 2.9  causa INTRINSECA de deterioracao: insuficiencia de armaduras; marcou variacao de temperatura (extrinseca)  sem marcar 23 s (Arapongas 2020 Q15)
--   Q29 C -> D  CE 2.5  emulsao asfaltica aplicada com espargidor; marcou motoscraper         CERTEZA  40 s (Arapongas 2020 Q28)
--   Q33 C -> E  CE 2.6  residuos de construcao: ceramica, argamassa, concreto, solo = Classe A; marcou Classe B  duvida 135 s (Arapongas 2020 Q25)
--
-- POR UNIDADE (CE): 2.1 6/8 | 2.2 3/3 | 2.3 1/1 | 2.4 2/3 | 2.5 0/1 | 2.6 4/5 | 2.7 1/1 | 2.8 1/1 | 2.9 2/3 | 2.10 2/2 | 2.11 2/2.
--   LP: 1.1.3, 1.1.4, 1.1.5, 1.1.6, 1.1.7 todas 1/1. INF: 1.2.1, 1.2.7 (x2), 1.2.8, 1.2.9 todas certas.
-- Fronteiras de classificacao: LP Q1 (genero/tipologia) em 1.1.3; Q2 (conector "Ainda assim") em 1.1.4;
--   Q3 (digrafos/hiato) em 1.1.5; Q4 (classes de palavras) em 1.1.6; Q5 (expressao figurada) em 1.1.7.
--   INF Q8 (log de eventos do Windows) e Q10 (chmod, Linux) em 1.2.7; Q9 (NVMe) em 1.2.1.
--   2.1.x (legislacao municipal) agrupada em 2.1, como nos simulados anteriores.

do $$
declare
  v_user  uuid := 'b0d56062-0a37-48de-ae34-5aa79be0aa2a';
  v_exam  uuid := '8dfb6aba-99fa-4513-8e23-1fb3d60fe68d';
  v_tpl   uuid := '59e345e4-02cd-4edb-8987-a566eb20d3c2';  -- PMC Curitiba
  v_b_lp  uuid := '9f08a4f7-cbfe-4229-ab16-f8ee2bd6d74f';
  v_b_inf uuid := 'ae44d810-271a-4e27-858f-520cbb7cd67b';
  v_b_ce  uuid := '199a8c4c-7df7-4bfa-a77c-859f5b296b1f';
  v_disc  uuid := '9c5b311e-c889-4442-bb0b-1a4a9689cccb';  -- mesma dos question_sets tecnicos da 0095
  v_ts    timestamptz := '2026-11-25 14:00:00-03';
  v_set uuid; v_sess uuid; v_att uuid; v_q uuid;
  r record; n_tot int := 0; n_ok int := 0;
begin
  if exists (select 1 from public.question_sets where user_id=v_user and name='Simulado FAFIPA no 14 (questoes)') then
    raise notice '0136: Simulado 14 ja existe; nada a fazer'; return;
  end if;

  insert into public.question_sets(user_id, discipline_id, exam_id, name, source, status, metadata)
  values (v_user, v_disc, v_exam, 'Simulado FAFIPA no 14 (questoes)',
          'simulado proprio montado a partir de provas FAFIPA', 'inativo',
          jsonb_build_object('origem','migration 0136','simulado',14,
            'observacao','question_set tecnico, criado so para satisfazer a FK NOT NULL de questions.question_set_id; status inativo de proposito'))
  returning id into v_set;

  insert into public.study_sessions(user_id, occurred_at, exam_id, board_id, discipline_id, question_set_id,
                                    study_type, duration_minutes, notes, status, metadata)
  values (v_user, v_ts, v_exam, null, null, null, 'simulado', 43,
$n$Simulado FAFIPA no 14 (reconstruido em 25/11/2026) — formato do Edital 5/2026-PMC.
RESULTADO: 34/40 = 85,0%. Pontuacao ponderada 68 de 80. Tempo 43 min de 240 (cronometro do HTML).
LP 5/5 | INF 5/5 | CE 24/30. Empata o recorde da serie (34, simulado 13).
Serie de acertos: 30, 31, 31, 31, 32, 29, 28, 28, 32, 33, 28, 33, 34, 34 (n=14, media 31,0).
Serie de CE:      23, 22, 22, 24, 24, 21, 20, 19, 22, 24, 19, 24, 25, 24.
ATENCAO: 7 questoes de legislacao de Curitiba sao AUTORAIS (nao da banca); LP vem do texto de Martha Batalha.

ERROS (6):
  2.1 Legislacao — 2 erros autorais, 6/8 na unidade:
    Q12 LO art. 152: Plano Diretor aprovado por 2/3 da Camara, 2 votacoes, intersticio de 10 dias; marcou maioria absoluta e 5 dias. Duvida, 51 s.
    Q15 Decreto 2.397/2023 (V/F): marcou F,F,V,V; certo V,V,F,F (muro frontal 2,50 m com excecoes; mureta 40 cm
        para uso nao habitacional; muro lateral 2,50 m so no recuo frontal e 10 m no restante; madeira 2,00 m das divisas). Duvida, 123 s.
  2.4 Solos — Q21 indice de vazios e = Vv/Vs = 0,75; marcou 1,333 (Vs/Vv). CERTEZA, 109 s.
  2.9 — Q25 causa intrinseca de deterioracao do concreto: insuficiencia de armaduras; marcou variacao de temperatura. Sem marcar, 23 s.
  2.5 — Q29 emulsao asfaltica: espargidor; marcou motoscraper. CERTEZA, 40 s.
  2.6 — Q33 residuos Classe A (ceramica, argamassa, concreto, solo de terraplenagem); marcou Classe B. Duvida, 135 s.

O QUE ESTE SIMULADO MOSTRA:
  Confianca declarada: certeza 27/29 (93,1%); duvida 4/7 (57,1%); sem marcar 2/3.
  Os dois erros com CERTEZA (Q21, Q29) sao os que importam: inversao de relacao e equipamento de pavimentacao.
  Legislacao de Curitiba autoral: 5/7; erros em parametros numericos (quorum, prazo, altura, afastamento).
  Tempo: 43 min. Mais demoradas: Q01 254 s (texto-base), Q02 234 s, Q17 177 s, Q11 147 s, Q33 135 s.

ACUMULADO (14 simulados, 560 questoes; LP e INF por bloco, CE por classificacao): LP 58/70 = 82,9% | INF 63/70 = 90,0% | CE 313/420 = 74,5%
TOTAL 434/560 = 77,5%.$n$,
          'ativo',
          jsonb_build_object('corte',48,'formato','Edital 5/2026-PMC: 5 LP + 5 Inf + 30 CE',
            'erros', jsonb_build_array(12,15,21,25,29,33),
            'marcadas', jsonb_build_object('12','B','15','E','21','D','25','A','29','C','33','C'),
            'gabaritos', jsonb_build_object('12','A','15','A','21','E','25','E','29','D','33','E'),
            'confianca_por_questao', '1c 2d 3c 4c 5c 6c 7c 8c 9c 10c 11c 12d 13c 14c 15d 16c 17d 18- 19c 20c 21c 22c 23c 24- 25- 26- 27c 28c 29c 30c 31c 32c 33d 34d 35c 36c 37c 38d 39c 40c',
            'confianca_resumo', jsonb_build_object('certeza','27/29','duvida','4/7','sem_marcar','2/3'),
            'tempo_por_questao_s', '1:254 2:234 3:80 4:63 5:109 6:13 7:26 8:34 9:41 10:17 11:147 12:51 13:41 14:46 15:123 16:53 17:177 18:71 19:43 20:27 21:109 22:28 23:36 24:6 25:23 26:28 27:38 28:40 29:40 30:19 31:14 32:10 33:135 34:123 35:52 36:4 37:51 38:99 39:62 40:37',
            'revisar_depois', jsonb_build_array(12,33,34),
            'acumulado_serie', jsonb_build_object('ce','313/420','lp','58/70','inf','63/70','pct',77.5,'acertos',434,'questoes',560,'simulados',14),
            'por_unidade_edital', jsonb_build_object('2.1','6/8','2.2','3/3','2.3','1/1','2.4','2/3','2.5','0/1','2.6','4/5','2.7','1/1','2.8','1/1','2.9','2/3','2.10','2/2','2.11','2/2'),
            'autorais_legislacao', 7, 'gabarito_a_verificar_tec', jsonb_build_array('TEC 24','TEC 96'),
            'hora_estimada', true, 'fonte_tempo','cronometro do Simulado_14.html',
            'pontuacao_maxima',80,'pontuacao_ponderada',68,'tempo_oficial_min',240))
  returning id into v_sess;

  insert into public.session_results(user_id, session_id, questions_total, correct_total, wrong_total, new_questions,
                                     review_questions, score, score_is_estimate, metadata)
  values (v_user, v_sess, 40, 34, 6, 0, 0, 68, false,
          jsonb_build_object('escala_score','pontos ponderados pelo edital, maximo 80'));

  insert into public.exam_attempts(user_id, session_id, template_id, occurred_at, duration_minutes, origem, notes)
  values (v_user, v_sess, v_tpl, v_ts, 43, 'simulado',
          'Simulado FAFIPA no 14. 34/40 = 68 de 80 pontos em 43 min. LP 5/5, INF 5/5, CE 24/30.')
  returning id into v_att;
  insert into public.exam_attempt_blocks(user_id, attempt_id, block_id, correct, wrong) values
    (v_user, v_att, v_b_lp, 5, 0), (v_user, v_att, v_b_inf, 5, 0), (v_user, v_att, v_b_ce, 24, 6);

  for r in
    select * from (values
      ( 1,'LP','1.1.3','MARTHA BATALHA (FAFIPA)',null,'D','c',254,'',null),
      ( 2,'LP','1.1.4','MARTHA BATALHA (FAFIPA)',null,'A','d',234,'',null),
      ( 3,'LP','1.1.5','MARTHA BATALHA (FAFIPA)',null,'D','c',80,'',null),
      ( 4,'LP','1.1.6','MARTHA BATALHA (FAFIPA)',null,'C','c',63,'',null),
      ( 5,'LP','1.1.7','MARTHA BATALHA (FAFIPA)',null,'E','c',109,'',null),
      ( 6,'INF','1.2.9','TEC INFORMATICA',null,'A','c',13,'',null),
      ( 7,'INF','1.2.8','TEC INFORMATICA',null,'D','c',26,'',null),
      ( 8,'INF','1.2.7','TEC INFORMATICA',null,'E','c',34,'',null),
      ( 9,'INF','1.2.1','TEC INFORMATICA',null,'C','c',41,'',null),
      (10,'INF','1.2.7','TEC INFORMATICA',null,'A','c',17,'',null),
      (11,'CE','2.1','AUTORAL',null,'B','c',147,'',null),
      (12,'CE','2.1','AUTORAL','B','A','d',51,'',null),
      (13,'CE','2.1','AUTORAL',null,'E','c',41,'',null),
      (14,'CE','2.1','AUTORAL',null,'A','c',46,'',null),
      (15,'CE','2.1','AUTORAL','E','A','d',123,'',null),
      (16,'CE','2.1','AUTORAL',null,'E','c',53,'',null),
      (17,'CE','2.1','AUTORAL',null,'B','d',177,'',null),
      (18,'CE','2.11','MATINHOS',null,'B','-',71,'',60),
      (19,'CE','2.11','PLANALTO',null,'C','c',43,'',30),
      (20,'CE','2.4','TEC TOLEDO (PR) 2016',null,'D','c',27,'',2),
      (21,'CE','2.4','TEC TOLEDO (PR) 2016','D','E','c',109,'',13),
      (22,'CE','2.4','CAMPO LARGO',null,'A','c',28,'',29),
      (23,'CE','2.1','JABOTI',null,'C','c',36,'',21),
      (24,'CE','2.3','TEC TOLEDO (PR) 2016',null,'B','-',6,'',24),
      (25,'CE','2.9','ARAPONGAS','A','E','-',23,'',15),
      (26,'CE','2.9','ARAPONGAS',null,'B','-',28,'',17),
      (27,'CE','2.2','MERCEDES',null,'C','c',38,'',30),
      (28,'CE','2.2','TEC TOLEDO (PR) 2016',null,'C','c',40,'',96),
      (29,'CE','2.5','ARAPONGAS','C','D','c',40,'',28),
      (30,'CE','2.6','ARAPONGAS',null,'B','c',19,'',25),
      (31,'CE','2.6','TEC TOLEDO (PR) 2016',null,'D','c',14,'',136),
      (32,'CE','2.6','TEC CISPAR 2024',null,'B','c',10,'',143),
      (33,'CE','2.6','ARAPONGAS','C','E','d',135,'',26),
      (34,'CE','2.6','CAMPO MOURAO',null,'D','d',123,'',37),
      (35,'CE','2.8','JABOTI',null,'A','c',52,'',29),
      (36,'CE','2.10','TEC CAGEPAR 2016',null,'C','c',4,'',167),
      (37,'CE','2.10','ARAPONGAS',null,'C','c',51,'',19),
      (38,'CE','2.2','GOIOERE',null,'B','d',99,'',40),
      (39,'CE','2.9','TEC CM SJ PINHAIS 2023',null,'E','c',62,'',158),
      (40,'CE','2.7','MATINHOS',null,'D','c',37,'',54)
    ) as t(q, bloco, unidade, prova, marcada, gab, conf, seg, _x, qorig)
    order by 1
  loop
    insert into public.questions(user_id, question_set_id, external_id, year, tags, metadata)
    values (v_user, v_set, 'S14 Q' || lpad(r.q::text,2,'0'), 2026,
            jsonb_strip_nulls(jsonb_build_object('questao',r.q,'unidade',r.unidade,'gabarito',r.gab,'simulado',14,
              'prova_origem',r.prova,'questao_origem',r.qorig,'marcada',r.marcada)),
            jsonb_build_object('carregado_por','migration 0136'))
    returning id into v_q;
    insert into public.question_attempts(user_id, question_id, session_id, attempted_at, is_correct, contact_type,
                                         time_seconds, metadata)
    values (v_user, v_q, v_sess, v_ts, (r.marcada is null), 'primeira_tentativa', r.seg,
            jsonb_build_object('carregado_por','migration 0136','confianca',
              case r.conf when 'c' then 'certeza' when 'd' then 'duvida' when 'x' then 'chute' else 'sem_marcar' end));
    n_tot := n_tot + 1; if r.marcada is null then n_ok := n_ok + 1; end if;
  end loop;

  if n_tot <> 40 then raise exception '0136: esperava 40 questoes, inseri %', n_tot; end if;
  if n_ok  <> 34 then raise exception '0136: esperava 34 acertos, contei %', n_ok; end if;
  raise notice '0136: Simulado FAFIPA 14 registrado: 34/40';
end $$;
