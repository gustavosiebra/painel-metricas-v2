-- Exportado em 16/12/2026 de supabase_migrations.schema_migrations (version 20261111182419, name 0102_caderno_fafipa_11_11_em_tres_sessoes).
-- O arquivo nao existia no repositorio (auditoria docs/06, D1). Conteudo identico ao aplicado no banco.

-- 0102 — A sessao de 11/11/2026 do Caderno FAFIPA, agora em TRES sessoes
--
-- AUTORIZADO pelo usuario em 11/11/2026. Substitui a 0098 (revertida pela
-- 0099), que havia juntado os tres temas numa sessao so — exatamente o que
-- ele nao queria.
--
-- Reportado por ele com foto da folha de respostas. Cada bloco vira uma
-- sessao propria, no caderno da sua unidade, com o tempo que ele cronometrou:
--   2.1  q.001-020  31 min  14 acertos em 18 computadas  (77,8%)
--   2.5  q.117-121   9 min   5 acertos em  5 computadas (100,0%)
--   2.7  q.151-156   9 min   4 acertos em  5 computadas  (80,0%)
--   TOTAL            49 min  23 acertos em 28 computadas  (82,1%)
--
-- SEM GABARITO PUBLICADO, fora do denominador (mesma regra das anuladas):
--   q.013, q.014 (2.1) e q.152 (2.7), todas de Grandes Rios. O caderno marca
--   com "?" porque a banca nunca publicou definitivo para aquela prova.
--
-- ============================================================
-- A MARCACAO DE ORIGEM, motivo de toda esta reestruturacao
-- ============================================================
-- Em 2.1, 8 das 20 questoes cobram a LEI ORGANICA, o ESTATUTO DOS SERVIDORES
-- ou o CODIGO DE OBRAS DE OUTRO MUNICIPIO. Lei Organica e norma propria de
-- cada municipio: o edital de Curitiba cobra a Lei Organica de 10/04/1990
-- (2.1.1) e a Lei 1.656/1958 (2.1.2). Acertar a Lei Organica de Goioere nao
-- mede conhecimento da de Curitiba.
--
-- tags.legislacao_de_curitiba recebe:
--   true   vale para Curitiba (norma federal, regra replicada da CF, ou tema
--          generico de engenharia)
--   false  norma municipal de outro municipio, sem transferencia
--   null   nao se aplica (questoes tecnicas de 2.5 e 2.7)
--
-- Classificacao questao a questao, feita a mao em 11/11/2026:
--   001 true   fluxo generico de aprovacao de projeto
--   002 true   inviolabilidade do vereador = CF art. 29, VIII
--   003 true   vedacoes ao vereador = CF art. 29, IX
--   004 true   Lei Federal 6.766/1979, art. 3o, paragrafo unico
--   005 false  Codigo de Posturas de Campo Largo
--   006 true   pegadinha da "redutividade" = CF art. 37, XV (irredutibilidade)
--   007 false  composicao da Mesa da Camara varia por municipio
--   008 true   vedacoes desde a posse = CF art. 29, IX
--   009 true   comissao representativa no recesso, analogo a CF art. 58, par. 4o
--   010 true   competencias administrativas comuns = CF art. 23
--   011 false  bens municipais na Lei Organica de Douradina
--   012 false  Estatuto dos servidores de Douradina
--   013 false  Codigo de Obras de Grandes Rios  (sem gabarito)
--   014 false  Codigo de Obras de Grandes Rios  (sem gabarito)
--   015 false  iniciativa de emenda a Lei Organica de Goioere
--   016 false  quorum de lei complementar em Goioere
--   017 false  fiscalizacao contabil na Lei Organica de Goioere
--   018 true   responsabilidade tecnica, generico
--   019 true   aquisicao de imovel com avaliacao previa e autorizacao legislativa
--   020 true   financiamento do SUS = CF art. 195 e 198
--
-- Resultado util: so 12 das 20 transferem para Curitiba. O 77,8% do bloco
-- NAO e medicao de 2.1 para a prova de 06/12.

do $$
declare
  v_user uuid := 'b0d56062-0a37-48de-ae34-5aa79be0aa2a';
  v_exam uuid; v_board uuid;
  v_qs uuid; v_sess uuid; v_qid uuid; v_disc uuid;
  v_un text; v_min int; v_tot int; v_ac int; v_err int; v_pct numeric;
  rq record; n int := 0;
begin
  select id into v_exam from public.exams
   where user_id=v_user and name='Prefeitura de Curitiba 2026';
  select id into v_board from public.exam_boards where name ilike '%fafipa%' limit 1;

  if exists (select 1 from public.questions where user_id=v_user and tags ? 'caderno') then
    raise notice '0102 ja aplicada; nada a fazer'; return;
  end if;

  create temp table _c(qn int, un text, prova text, gab text, marc text,
                       ok boolean, cwb boolean) on commit drop;
  insert into _c values
   (  1,'2.1','40H CAMPO DO TENENTE','C','C',true ,true ),
   (  2,'2.1','AMAPORA','D','C',false,true ),
   (  3,'2.1','AMAPORA','D','D',true ,true ),
   (  4,'2.1','CAMPO LARGO','A','A',true ,true ),
   (  5,'2.1','CAMPO LARGO','A','A',true ,false),
   (  6,'2.1','CAMPO MOURAO','B','D',false,true ),
   (  7,'2.1','IVAIPORA','B','C',false,false),
   (  8,'2.1','IVAIPORA','E','E',true ,true ),
   (  9,'2.1','IVAIPORA','B','B',true ,true ),
   ( 10,'2.1','DOURADINA','C','C',true ,true ),
   ( 11,'2.1','DOURADINA','E','E',true ,false),
   ( 12,'2.1','DOURADINA','A','A',true ,false),
   ( 13,'2.1','GRANDES RIOS','?','C',null ,false),
   ( 14,'2.1','GRANDES RIOS','?','A',null ,false),
   ( 15,'2.1','GOIORE','E','E',true ,false),
   ( 16,'2.1','GOIORE','B','D',false,false),
   ( 17,'2.1','GOIORE','B','B',true ,false),
   ( 18,'2.1','JABOTI','C','C',true ,true ),
   ( 19,'2.1','JAPURA','A','A',true ,true ),
   ( 20,'2.1','JAPURA','D','D',true ,true ),
   (117,'2.5','20H CAMPO DO TENENTE','A','A',true ,null),
   (118,'2.5','CAMPO LARGO','E','E',true ,null),
   (119,'2.5','IVAIPORA','A','A',true ,null),
   (120,'2.5','IVAIPORA','E','E',true ,null),
   (121,'2.5','IVAIPORA','E','E',true ,null),
   (151,'2.7','CAMPO LARGO','E','E',true ,null),
   (152,'2.7','GRANDES RIOS','?','D',null ,null),
   (153,'2.7','PRESIDENTE CASTELO BRANCO','E','E',true ,null),
   (154,'2.7','UNIFLOR','C','C',true ,null),
   (155,'2.7','UNIFLOR','D','D',true ,null),
   (156,'2.7','MATINHOS','B','A',false,null);

  for v_un, v_min in select * from (values ('2.1',31),('2.5',9),('2.7',9)) t(u,m) loop
    select qs.id, qs.discipline_id into v_qs, v_disc
      from public.question_sets qs
     where qs.user_id=v_user and qs.metadata->>'tipo'='mesclado_por_unidade'
       and qs.metadata->>'unidade_edital'=v_un;
    if v_qs is null then raise exception 'caderno da unidade % nao encontrado', v_un; end if;

    select count(*), count(*) filter (where ok), count(*) filter (where ok is false)
      into v_tot, v_ac, v_err
      from _c where un=v_un and ok is not null;
    v_pct := round(100.0*v_ac/v_tot, 1);

    insert into public.study_sessions(user_id, occurred_at, exam_id, discipline_id,
                                      question_set_id, study_type, duration_minutes,
                                      board_id, status, notes, metadata)
    values (v_user, '2026-11-11 15:00:00-03', v_exam, v_disc, v_qs, 'questao', v_min,
            v_board, 'ativo',
            'Caderno FAFIPA, unidade ' || v_un || ' — 11/11/2026. '
            || v_tot || ' questoes computadas, ' || v_ac || ' acertos ('
            || v_pct || '%), ' || v_min || ' min.'
            || case when v_un='2.1' then
' ATENCAO: 8 das 20 questoes cobram Lei Organica, Estatuto ou Codigo de Obras de OUTRO municipio e NAO medem 2.1 para Curitiba. Ver tags.legislacao_de_curitiba de cada questao e o cabecalho da migration 0102.'
               else '' end,
            jsonb_build_object('origem','migration 0102','caderno','FAFIPA',
              'bloco', (select jsonb_agg(qn order by qn) from _c where un=v_un),
              'sem_gabarito', (select coalesce(jsonb_agg(qn order by qn),'[]'::jsonb) from _c where un=v_un and ok is null),
              'erros', (select coalesce(jsonb_agg(qn order by qn),'[]'::jsonb) from _c where un=v_un and ok is false)))
    returning id into v_sess;

    insert into public.session_results(user_id, session_id, questions_total, correct_total,
                                       wrong_total, new_questions, review_questions,
                                       score, score_is_estimate, metadata)
    values (v_user, v_sess, v_tot, v_ac, v_err,
            (select count(*) from _c where un=v_un), 0,
            round(100.0*v_ac/v_tot, 2), false,
            jsonb_build_object('resolvidas',(select count(*) from _c where un=v_un),
              'sem_gabarito',(select count(*) from _c where un=v_un and ok is null),
              'observacao','questoes sem gabarito publicado pela banca ficam fora do denominador'));

    for rq in select * from _c where un=v_un order by qn loop
      insert into public.questions(user_id, question_set_id, external_id, board_id, year, tags, metadata)
      values (v_user, v_qs, 'CAD ' || lpad(rq.qn::text,3,'0'), v_board, 2026,
              jsonb_strip_nulls(jsonb_build_object(
                'unidade', rq.un,
                'caderno', 'FAFIPA',
                'questao_caderno', rq.qn,
                'prova_origem', rq.prova,
                'gabarito', nullif(rq.gab,'?'),
                'sem_gabarito_publicado', case when rq.gab='?' then true else null end,
                'marcada', rq.marc,
                'legislacao_de_curitiba', rq.cwb)),
              jsonb_build_object('carregado_por','migration 0102','em','2026-11-11'))
      returning id into v_qid;

      if rq.ok is not null then
        insert into public.question_attempts(user_id, question_id, session_id, attempted_at,
                                             contact_type, is_correct, metadata)
        values (v_user, v_qid, v_sess, '2026-11-11 15:00:00-03', 'primeira_tentativa', rq.ok,
                jsonb_build_object('carregado_por','migration 0102'));
        n := n + 1;
      end if;
    end loop;
  end loop;

  if n <> 28 then raise exception 'esperava 28 tentativas, foram %', n; end if;
  if (select count(*) from public.questions where user_id=v_user and tags ? 'caderno') <> 31 then
    raise exception 'esperava 31 questoes de caderno';
  end if;
  raise notice '0102: 3 sessoes, 31 questoes, % tentativas computadas', n;
end $$;
