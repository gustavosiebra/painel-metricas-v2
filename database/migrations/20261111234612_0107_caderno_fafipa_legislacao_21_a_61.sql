-- Exportado em 16/12/2026 de supabase_migrations.schema_migrations (version 20261111234612, name 0107_caderno_fafipa_legislacao_21_a_61).
-- O arquivo nao existia no repositorio (auditoria docs/06, D1). Conteudo identico ao aplicado no banco.

-- 0107 — Caderno FAFIPA, questoes 021 a 061 (unidade 2.1), 11/11/2026
--
-- AUTORIZADO pelo usuario ("quero sim").
--
-- 41 questoes da secao 2.1 do caderno, resolvidas em 1h11 (71 min). Bloco
-- homogeneo, uma unidade so: o tempo e MEDIDO, nao rateado, diferente da
-- migration 0106.
--
-- RESULTADO: 23 acertos em 32 computadas = 71,9%
--   respondidas ........ 36
--   nao respondidas ..... 5  (024 a 028, deixadas em branco por ele)
--   ANULADAS pela banca . 3  (057, 058, 059 — constam na lista oficial da errata)
--   sem gabarito ........ 1  (030, Medianeira; a banca nunca publicou definitivo)
--   no placar ........... 32
--   erros ............... 9  (031, 032, 033, 039, 047, 054, 055, 060, 061)
--
-- ============================================================
-- CORRECAO DE PARSER, que quase virou erro de dado
-- ============================================================
-- O leitor de gabarito que eu vinha usando agrupava a tabela por linha com
-- round(y/3), e esse arredondamento quebrava algumas linhas: as questoes 030,
-- 057 e 059 voltavam vazias e eu as teria registrado como "sem gabarito".
-- Tres delas sao ANULADAS, nao sem gabarito — tratamento diferente.
-- Refiz o parser pareando cada numero com a letra por COORDENADA (mesma faixa
-- de y, deslocamento de x entre 20 e 60 pt). Resultado: 769 de 769 gabaritos
-- lidos, zero ausencia, zero conflito.
-- Em seguida revalidei as 44 questoes de caderno ja registradas pelas
-- migrations 0102, 0104 e 0106: ZERO divergencia. Os dados ja gravados estao
-- corretos; o defeito so teria afetado este bloco.
--
-- ============================================================
-- O RECORTE QUE IMPORTA, e ele piorou
-- ============================================================
-- Das 32 computadas, 24 cobram conteudo que vale para Curitiba (norma federal,
-- regra replicada da Constituicao Federal, ou conceito de licenciamento e
-- parametros urbanisticos identico em Curitiba) e 8 sao norma municipal de
-- outro municipio, sem transferencia.
--
--   vale para Curitiba ... 24 questoes, 18 acertos = 75,0%
--   nao transfere ........  8 questoes,  5 acertos = 62,5%
--
-- SEIS DOS NOVE ERROS SAO EM CONTEUDO QUE TRANSFERE:
--   031 obrigatoriedade de alvara de construcao
--   033 auto de infracao
--   047 competencia privativa e tributos (CF art. 30)
--   054 improbidade administrativa (CF art. 37, par. 4o)
--   060 area construida, taxa de ocupacao, beirais e sacadas computaveis
--   061 hipoteses de embargo de obra
-- Alvara, auto de infracao, embargo e parametros de edificacao sao o nucleo
-- dos itens 2.1.5 (Decreto 2.397/2023) e 2.1.6 (Lei 11.095/2004) do edital.
--
-- Isso INVERTE o quadro do bloco anterior (questoes 001 a 020, migration
-- 0102), onde ele fazia 81,8% no que vale e 62,5% no que nao vale. O que
-- vale caiu para 75,0%.
-- Acumulado de 2.1 no caderno: vale 27/35 = 77,1% | nao transfere 10/16 = 62,5%.
--
-- GABARITOS DAS NAO RESPONDIDAS, para conferencia dele: 024 E, 025 D,
-- 026 D, 027 A, 028 B. Entram no painel como questao sem tentativa.

do $$
declare
  v_user uuid := 'b0d56062-0a37-48de-ae34-5aa79be0aa2a';
  v_exam uuid; v_board uuid; v_qs uuid; v_disc uuid; v_sess uuid; v_qid uuid;
  v_tot int; v_ac int; v_err int; rq record; n int := 0;
begin
  select id into v_exam from public.exams
   where user_id=v_user and name='Prefeitura de Curitiba 2026';
  select id into v_board from public.exam_boards where name ilike '%fafipa%' limit 1;
  select qs.id, qs.discipline_id into v_qs, v_disc from public.question_sets qs
   where qs.user_id=v_user and qs.metadata->>'tipo'='mesclado_por_unidade'
     and qs.metadata->>'unidade_edital'='2.1';
  if v_qs is null then raise exception 'caderno da unidade 2.1 nao encontrado'; end if;

  if exists (select 1 from public.questions where user_id=v_user and tags ? 'caderno'
              and (tags->>'questao_caderno')::int between 21 and 61) then
    raise notice '0107 ja aplicada; nada a fazer'; return;
  end if;

  create temp table _c(qn int, prova text, gab text, marc text,
                       ok boolean, cwb boolean, situacao text) on commit drop;
  insert into _c values
   (21,'JAPURA','E','E',true ,false,null),
   (22,'JAPURA','E','E',true ,true ,null),
   (23,'JAPURA','B','B',true ,true ,null),
   (24,'MARIALVA','E',null,null,true ,'nao_respondida'),
   (25,'MARIALVA','D',null,null,false,'nao_respondida'),
   (26,'MARIALVA','D',null,null,false,'nao_respondida'),
   (27,'MARIALVA','A',null,null,false,'nao_respondida'),
   (28,'MARIALVA','B',null,null,false,'nao_respondida'),
   (29,'MARIALVA','A','A',true ,true ,null),
   (30,'MEDIANEIRA',null,'B',null,true ,'sem_gabarito_publicado'),
   (31,'MERCEDES','A','D',false,true ,null),
   (32,'MERCEDES','A','D',false,false,null),
   (33,'MERCEDES','D','B',false,true ,null),
   (34,'MERCEDES','A','A',true ,true ,null),
   (35,'MERCEDES','D','D',true ,false,null),
   (36,'MARIA HELENA','C','C',true ,true ,null),
   (37,'MARIA HELENA','E','E',true ,true ,null),
   (38,'MARIA HELENA','D','D',true ,false,null),
   (39,'MARIA HELENA','D','A',false,false,null),
   (40,'NOVA SANTA RITA','E','E',true ,true ,null),
   (41,'OURO VERDE DO OESTE','C','C',true ,true ,null),
   (42,'OURO VERDE DO OESTE','E','E',true ,true ,null),
   (43,'OURO VERDE DO OESTE','A','A',true ,true ,null),
   (44,'OURO VERDE DO OESTE','A','A',true ,true ,null),
   (45,'OURO VERDE DO OESTE','C','C',true ,true ,null),
   (46,'PRESIDENTE CASTELO BRANCO','A','A',true ,true ,null),
   (47,'PLANALTO','A','B',false,true ,null),
   (48,'PLANALTO','E','E',true ,true ,null),
   (49,'PLANALTO','A','A',true ,false,null),
   (50,'RIO BRANCO DO SUL','C','C',true ,true ,null),
   (51,'SANTA ISABEL DO IVAI','D','D',true ,true ,null),
   (52,'SANTA ISABEL DO IVAI','A','A',true ,true ,null),
   (53,'SANTA ISABEL DO IVAI','B','B',true ,false,null),
   (54,'CRUZ MACHADO','C','B',false,true ,null),
   (55,'CRUZ MACHADO','C','E',false,false,null),
   (56,'MATINHOS','C','C',true ,true ,null),
   (57,'MATINHOS',null,'D',null,false,'anulada'),
   (58,'MATINHOS',null,'B',null,false,'anulada'),
   (59,'MATINHOS',null,'B',null,false,'anulada'),
   (60,'MATINHOS','C','A',false,true ,null),
   (61,'MATINHOS','D','A',false,true ,null);

  select count(*) filter (where ok is not null),
         count(*) filter (where ok), count(*) filter (where ok is false)
    into v_tot, v_ac, v_err from _c;
  if v_tot <> 32 or v_ac <> 23 or v_err <> 9 then
    raise exception 'placar inesperado: % computadas, % acertos, % erros', v_tot, v_ac, v_err;
  end if;

  insert into public.study_sessions(user_id, occurred_at, exam_id, discipline_id,
                                    question_set_id, study_type, duration_minutes,
                                    board_id, status, notes, metadata)
  values (v_user, '2026-11-11 22:00:00-03', v_exam, v_disc, v_qs, 'questao', 71,
          v_board, 'ativo',
'Caderno FAFIPA, unidade 2.1 — questoes 021 a 061, 11/11/2026. 1h11 (tempo MEDIDO, bloco homogeneo).
41 questoes: 36 respondidas, 5 em branco (024 a 028), 3 anuladas pela banca (057-059), 1 sem gabarito (030).
Placar: 23/32 = 71,9%. Erros: 031, 032, 033, 039, 047, 054, 055, 060, 061.
RECORTE: vale para Curitiba 18/24 = 75,0% | nao transfere 5/8 = 62,5%.
SEIS dos nove erros sao em conteudo que TRANSFERE — alvara, auto de infracao, embargo, parametros de
edificacao, competencia tributaria e improbidade. E o nucleo dos itens 2.1.5 e 2.1.6 do edital.
Inverte o bloco 001-020, onde ele fazia 81,8% no que vale. Ver cabecalho da migration 0107.',
          jsonb_build_object('origem','migration 0107','caderno','FAFIPA',
            'bloco_do_caderno','2.1 Legislacao (questoes 021 a 061)',
            'duracao_e_estimativa', false,
            'respondidas',36,'nao_respondidas', jsonb_build_array(24,25,26,27,28),
            'anuladas', jsonb_build_array(57,58,59),
            'sem_gabarito', jsonb_build_array(30),
            'erros', jsonb_build_array(31,32,33,39,47,54,55,60,61),
            'recorte_curitiba', jsonb_build_object(
              'vale', jsonb_build_object('n',24,'acertos',18,'pct',75.0),
              'nao_transfere', jsonb_build_object('n',8,'acertos',5,'pct',62.5))))
  returning id into v_sess;

  insert into public.session_results(user_id, session_id, questions_total, correct_total,
                                     wrong_total, new_questions, review_questions,
                                     score, score_is_estimate, metadata)
  values (v_user, v_sess, v_tot, v_ac, v_err, 41, 0,
          round(100.0*v_ac/v_tot, 2), false,
          jsonb_build_object('resolvidas',36,'em_branco',5,'anuladas',3,'sem_gabarito',1,
            'observacao','denominador 32: saem as 3 anuladas pela banca, a 030 sem gabarito publicado e as 5 deixadas em branco'));

  for rq in select * from _c order by qn loop
    insert into public.questions(user_id, question_set_id, external_id, board_id, year, tags, metadata)
    values (v_user, v_qs, 'CAD ' || lpad(rq.qn::text,3,'0'), v_board, 2026,
            jsonb_strip_nulls(jsonb_build_object(
              'unidade','2.1', 'caderno','FAFIPA', 'questao_caderno', rq.qn,
              'prova_origem', rq.prova, 'gabarito', rq.gab, 'marcada', rq.marc,
              'legislacao_de_curitiba', rq.cwb,
              'anulada', case when rq.situacao='anulada' then true else null end,
              'sem_gabarito_publicado', case when rq.situacao='sem_gabarito_publicado' then true else null end,
              'nao_respondida', case when rq.situacao='nao_respondida' then true else null end)),
            jsonb_build_object('carregado_por','migration 0107','em','2026-11-11'))
    returning id into v_qid;

    if rq.ok is not null then
      insert into public.question_attempts(user_id, question_id, session_id, attempted_at,
                                           contact_type, is_correct, metadata)
      values (v_user, v_qid, v_sess, '2026-11-11 22:00:00-03', 'primeira_tentativa', rq.ok,
              jsonb_build_object('carregado_por','migration 0107'));
      n := n + 1;
    end if;
  end loop;

  if n <> 32 then raise exception 'esperava 32 tentativas, foram %', n; end if;
  raise notice '0107: 41 questoes, % tentativas, 23/32 = 71,9%%', n;
end $$;
