-- Exportado em 16/12/2026 de supabase_migrations.schema_migrations (version 20261111180346, name 0098_caderno_fafipa_sessao_11_11_31_questoes).
-- O arquivo nao existia no repositorio (auditoria docs/06, D1). Conteudo identico ao aplicado no banco.

-- 0098 — Sessao do Caderno de Questoes FAFIPA em 11/11/2026 (31 questoes)
--
-- REPORTADO pelo usuario em 11/11/2026 com foto da folha de respostas.
-- Tres blocos, cronometrados por ele:
--   q. 001 a 020  unidade 2.1  Legislacao Municipal ........ 31 min
--   q. 117 a 121  unidade 2.5  Hidrologia e Infraestrutura ..  9 min
--   q. 151 a 156  unidade 2.7  Acessibilidade ...............  9 min
--   total 49 min para 31 questoes = 1,58 min por questao
--
-- RESULTADO: 23 acertos em 28 questoes com gabarito = 82,1%.
--   Erros: q.002, q.006, q.007, q.016 (todas de 2.1) e q.156 (2.7).
--   SEM GABARITO PUBLICADO (marcadas ? no caderno, excluidas do placar):
--   q.013 e q.014 (Grandes Rios) e q.152 (Grandes Rios). Mesma regra ja
--   aplicada as anuladas: nao entram no denominador.
--
-- POR QUE ESTA SESSAO IMPORTA: 2.1 e 2.5 sao as duas unidades que lideram a
-- fila de prioridade e as duas com menor exposicao medida nos simulados
-- (0,52x e 0,09x). Esta e a primeira medicao de 2.5 fora dos simulados neste
-- formato e a maior amostra de 2.1 em sessao unica.
--
-- RESSALVA GRAVE SOBRE O BLOCO 2.1, e ela muda a leitura do resultado:
-- das 20 questoes de legislacao, 14 cobram a LEI ORGANICA ou o ESTATUTO DOS
-- SERVIDORES DE OUTRO MUNICIPIO (Amapora, Campo Mourao, Ivaipora, Douradina,
-- Goioere, Japura, Grandes Rios). Lei Organica e norma municipal propria: o
-- conteudo de Curitiba e a Lei Organica de 10/04/1990 e o Estatuto e a Lei
-- 1.656/1958. Acertar a Lei Organica de Goioere NAO prova conhecimento da de
-- Curitiba. Onde o acerto se sustenta e nos pontos replicados da Constituicao
-- Federal (inviolabilidade do vereador art. 29 VIII, vedacoes art. 29 IX,
-- irredutibilidade art. 37 XV, competencias comuns art. 23, financiamento do
-- SUS art. 195 e 198) e na Lei Federal 6.766/1979.
-- Portanto os 82,1% NAO devem ser lidos como medicao de 2.1 para Curitiba.
-- Valem como treino de raciocinio sobre estrutura de lei organica; nao
-- substituem leitura direta da legislacao curitibana.
--
-- As 31 questoes entram em questions/question_attempts com tags marcando
-- 'caderno' em vez de 'simulado', para NAO contaminar a v_simulados_por_unidade
-- nem a serie dos simulados.

do $$
declare
  v_user uuid := 'b0d56062-0a37-48de-ae34-5aa79be0aa2a';
  v_exam uuid; v_disc uuid; v_board uuid; v_qs uuid; v_sess uuid; v_qid uuid;
  n int := 0; rq record;
begin
  select id into v_exam from public.exams
   where user_id=v_user and name='Prefeitura de Curitiba 2026';
  select id into v_disc from public.disciplines where user_id=v_user limit 1;
  select id into v_board from public.exam_boards where name ilike '%fafipa%' limit 1;

  if exists (select 1 from public.questions where user_id=v_user and tags ? 'caderno') then
    raise notice '0098 ja aplicada; nada a fazer'; return;
  end if;

  insert into public.question_sets(user_id, discipline_id, exam_id, name, source,
                                   status, learning_level, metadata)
  values (v_user, v_disc, v_exam, 'Caderno de Questoes FAFIPA — acervo',
          'questoes de provas FAFIPA que nao entraram nos 15 simulados; 769 questoes',
          'ativo', 'novo',
          jsonb_build_object('origem','migration 0098','arquivo','FAFIPA/SIMULADOS/Caderno_Questoes_FAFIPA.pdf',
            'total_questoes',769,'gabarito','conferido contra os definitivos da banca em 08/11/2026'))
  returning id into v_qs;

  insert into public.study_sessions(user_id, occurred_at, exam_id, discipline_id,
                                    question_set_id, study_type, duration_minutes,
                                    board_id, status, notes, metadata)
  values (v_user, '2026-11-11 15:00:00-03', v_exam, v_disc, v_qs, 'questao', 49,
          v_board, 'ativo',
'Caderno FAFIPA, 11/11/2026 — 31 questoes em 49 min (1,58 min/questao).
Blocos: q.001-020 unidade 2.1 em 31 min | q.117-121 unidade 2.5 em 9 min | q.151-156 unidade 2.7 em 9 min.
Resultado: 23/28 = 82,1% (tres questoes sem gabarito publicado foram excluidas do denominador).
Erros: 002, 006, 007, 016 (todas 2.1) e 156 (2.7). Sem gabarito: 013, 014 e 152.
RESSALVA: 14 das 20 questoes de 2.1 cobram Lei Organica ou Estatuto de OUTRO municipio.
Nao medem 2.1 para Curitiba. Ver cabecalho da migration 0098.',
          jsonb_build_object(
            'blocos', jsonb_build_object('2.1','001-020, 31 min','2.5','117-121, 9 min','2.7','151-156, 9 min'),
            'erros', jsonb_build_array(2,6,7,16,156),
            'sem_gabarito', jsonb_build_array(13,14,152),
            'ressalva_2_1','14 das 20 questoes cobram Lei Organica ou Estatuto de outro municipio; nao medem Curitiba'))
  returning id into v_sess;

  insert into public.session_results(user_id, session_id, questions_total, correct_total,
                                     wrong_total, new_questions, review_questions,
                                     score, score_is_estimate, metadata)
  values (v_user, v_sess, 28, 23, 5, 31, 0, 82.14, false,
          jsonb_build_object('resolvidas',31,'sem_gabarito',3,
            'observacao','denominador 28: as questoes 013, 014 e 152 nao tem gabarito publicado pela banca'));

  create temp table _c(qn int, un text, prova text, gab text, marc text, ok boolean) on commit drop;
  insert into _c values
   (1,'2.1','40H CAMPO DO TENENTE','C','C','t'),
   (2,'2.1','AMAPORA','D','C','f'),
   (3,'2.1','AMAPORA','D','D','t'),
   (4,'2.1','CAMPO LARGO','A','A','t'),
   (5,'2.1','CAMPO LARGO','A','A','t'),
   (6,'2.1','CAMPO MOURAO','B','D','f'),
   (7,'2.1','IVAIPORA','B','C','f'),
   (8,'2.1','IVAIPORA','E','E','t'),
   (9,'2.1','IVAIPORA','B','B','t'),
   (10,'2.1','DOURADINA','C','C','t'),
   (11,'2.1','DOURADINA','E','E','t'),
   (12,'2.1','DOURADINA','A','A','t'),
   (13,'2.1','GRANDES RIOS','?','C',null),
   (14,'2.1','GRANDES RIOS','?','A',null),
   (15,'2.1','GOIORE','E','E','t'),
   (16,'2.1','GOIORE','B','D','f'),
   (17,'2.1','GOIORE','B','B','t'),
   (18,'2.1','JABOTI','C','C','t'),
   (19,'2.1','JAPURA','A','A','t'),
   (20,'2.1','JAPURA','D','D','t'),
   (117,'2.5','20H CAMPO DO TENENTE','A','A','t'),
   (118,'2.5','CAMPO LARGO','E','E','t'),
   (119,'2.5','IVAIPORA','A','A','t'),
   (120,'2.5','IVAIPORA','E','E','t'),
   (121,'2.5','IVAIPORA','E','E','t'),
   (151,'2.7','CAMPO LARGO','E','E','t'),
   (152,'2.7','GRANDES RIOS','?','D',null),
   (153,'2.7','PRESIDENTE CASTELO BRANCO','E','E','t'),
   (154,'2.7','UNIFLOR','C','C','t'),
   (155,'2.7','UNIFLOR','D','D','t'),
   (156,'2.7','MATINHOS','B','A','f');

  for rq in select * from _c order by qn loop
    insert into public.questions(user_id, question_set_id, external_id, board_id, year, tags, metadata)
    values (v_user, v_qs, 'CAD ' || lpad(rq.qn::text,3,'0'), v_board, 2026,
            jsonb_strip_nulls(jsonb_build_object(
              'unidade', rq.un, 'caderno', 'FAFIPA', 'questao_caderno', rq.qn,
              'prova_origem', rq.prova,
              'gabarito', nullif(rq.gab,'?'),
              'sem_gabarito_publicado', (rq.gab = '?'),
              'marcada', rq.marc)),
            jsonb_build_object('carregado_por','migration 0098','em','2026-11-11'))
    returning id into v_qid;

    if rq.ok is not null then
      insert into public.question_attempts(user_id, question_id, session_id, attempted_at,
                                           contact_type, is_correct, metadata)
      values (v_user, v_qid, v_sess, '2026-11-11 15:00:00-03', 'primeira_tentativa', rq.ok,
              jsonb_build_object('carregado_por','migration 0098'));
      n := n + 1;
    end if;
  end loop;

  if n <> 28 then raise exception 'esperava 28 tentativas computaveis, foram %', n; end if;
  raise notice '0098: sessao % com 31 questoes e % tentativas', v_sess, n;
end $$;
