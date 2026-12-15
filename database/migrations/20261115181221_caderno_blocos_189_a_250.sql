-- Exportado em 16/12/2026 de supabase_migrations.schema_migrations (version 20261115181221, name caderno_blocos_189_a_250).
-- O arquivo nao existia no repositorio (auditoria docs/06, D1). Conteudo identico ao aplicado no banco.

-- 0122 — Caderno FAFIPA, questoes 189-250, 72 min, 15/11/2026. FECHA O CADERNO.
--
-- 62 questoes. Corrigidas contra o gabarito da banca lido do PDF por
-- coordenada; onde a banca nao publicou, contra gabaritos_determinados.json
-- (0111). A 241 fica EM ABERTO (ja estava marcada como aberta na 0111).
--
-- CLASSIFICACAO CORRIGIDA, conforme pedido expresso do usuario.
-- O caderno imprime "2.10 — ... (17 questoes)" e "2.11 — Licitacoes (17)", mas
-- a secao 2.11 vai na verdade de 206 a 250 (45 questoes): o gerador despejou
-- ali toda a sobra. Li as 45 uma a uma e reclassifiquei:
--   2.1   218, 219 (alvara/aprovacao de projeto, Mercedes), 234 (auto de
--         infracao, Grandes Rios), 241 (aprovacao de projeto, Medianeira)
--         + 200 (EIV, Mercedes), que estava em 2.10
--   2.2   243 (membrana epoxidica), 249 (argila, telhas)
--   2.3   229 (dimensionamento de lajes)
--   2.6   226 (ODS energia), 228, 231, 232, 240, 242 (rede de distribuicao)
--   2.8   215 (orcamento), 244 (layout de canteiro)
--   2.9   224, 239 (qualidade e seguranca), 250 (erro humano)
--   2.10  223, 225, 237, 238 (ART, depreciacao), 248 (Codigo de Etica)
--   FORA  201, 220, 222, 227, 230, 245, 246 — estatutos de servidores e Leis
--         Organicas de outros municipios. Nao sao Engenharia Civil nem o
--         edital 5/2026-PMC. Sao parte do vazamento mapeado na 0113; o usuario
--         havia dito para deixar, mas agora pediu classificacao correta, o que
--         revoga aquela instrucao.
--
-- RESULTADO
--   bruto           46/61 = 75,4%
--   dentro do edital 41/54 = 75,9%   (7 questoes FORA, 5 acertos)
--   1,16 min por questao
--
-- Ressalva: de 189 a 199 e 202 a 205 nao reli questao a questao; mantive a
-- unidade 2.10 da secao impressa, conferida por amostra (192, 197, 198, 199,
-- 202, 203 batem). Se alguma dessas estiver fora de 2.10, nao foi detectada.
do $$
declare
  v_user uuid := 'b0d56062-0a37-48de-ae34-5aa79be0aa2a';
  v_exam uuid := '8dfb6aba-99fa-4513-8e23-1fb3d60fe68d';
  v_board uuid := 'e7e5c690-d2a7-4335-b55c-2bdfff4563db';
  v_disc uuid := '34982203-64ae-4486-8ee5-ce125f29993c';
  v_set uuid; v_sess uuid; v_q uuid; r record;
  n int := 0; ok int := 0; comgab int := 0;
begin
  select id into v_set from public.question_sets
   where user_id=v_user and name like 'Tópicos Mesclados — 2.10%';
  if v_set is null then raise exception '0122: conjunto 2.10 nao encontrado'; end if;

  insert into public.study_sessions(user_id,occurred_at,exam_id,board_id,discipline_id,
         question_set_id,study_type,duration_minutes,notes,status,metadata)
  values (v_user,'2026-11-15 16:00:00-03',v_exam,v_board,v_disc,v_set,'questao',72,
    'Caderno FAFIPA, questoes 189-250 (fecha o caderno). 62 questoes em 72 min. 46 acertos, 15 erros, 1 sem gabarito. Dentro do edital: 41/54 = 75,9%.',
    'ativo',jsonb_build_object('bloco','189-250','unidades','2.1, 2.2, 2.3, 2.6, 2.8, 2.9, 2.10, 2.11 e FORA',
      'hora_estimada',true,'classificacao','reclassificada questao a questao na 0122; a secao impressa 2.11 do caderno era um despejo de sobras'))
  returning id into v_sess;

  insert into public.study_session_boards(user_id,session_id,board_id)
  values (v_user,v_sess,v_board);

  for r in select * from (values
    (189,'2.10','C','C'),(190,'2.10','C','C'),(191,'2.10','C','C'),(192,'2.10','E','E'),
    (193,'2.10','A','A'),(194,'2.10','D','A'),(195,'2.10','B','B'),(196,'2.10','C','C'),
    (197,'2.10','B','A'),(198,'2.10','B','D'),(199,'2.10','B','B'),(200,'2.1','D','D'),
    (201,'FORA','A','D'),(202,'2.10','C','C'),(203,'2.10','D','D'),(204,'2.10','C','C'),
    (205,'2.10','B','B'),(206,'2.11','A','A'),(207,'2.11','A','A'),(208,'2.11','C','C'),
    (209,'2.11','B','B'),(210,'2.11','D','B'),(211,'2.11','B','B'),(212,'2.11','D','D'),
    (213,'2.11','C','C'),(214,'2.11','B','A'),(215,'2.8','D','D'),(216,'2.11','D','A'),
    (217,'2.11','D','D'),(218,'2.1','C','A'),(219,'2.1','C','C'),(220,'FORA','C','C'),
    (221,'2.11','A','A'),(222,'FORA','C','C'),(223,'2.10','B','B'),(224,'2.9','B','B'),
    (225,'2.10','C','C'),(226,'2.6','B','A'),(227,'FORA','C','C'),(228,'2.6','C','A'),
    (229,'2.3','A','A'),(230,'FORA','C','B'),(231,'2.6','A','A'),(232,'2.6','D','D'),
    (233,'2.11','D','D'),(234,'2.1','B','C'),(235,'2.11','A','A'),(236,'2.11','D','D'),
    (237,'2.10','C','C'),(238,'2.10','B','C'),(239,'2.9','C','C'),(240,'2.6','A','A'),
    (241,'2.1',null,'D'),(242,'2.6','A','B'),(243,'2.2','C','C'),(244,'2.8','A','A'),
    (245,'FORA','D','D'),(246,'FORA','E','E'),(247,'2.11','B','B'),(248,'2.10','D','B'),
    (249,'2.2','D','D'),(250,'2.9','B','B')
  ) as t(q, un, gab, marc)
  loop
    select id into v_q from public.questions
     where user_id=v_user and tags ? 'questao_caderno' and (tags->>'questao_caderno')::int=r.q;
    if v_q is null then
      insert into public.questions(user_id,question_set_id,external_id,year,tags)
      values (v_user,v_set,'FAFIPA-CAD-'||lpad(r.q::text,3,'0'),2026,
        jsonb_strip_nulls(jsonb_build_object('caderno','FAFIPA','questao_caderno',r.q,
          'unidade',r.un,'prova_origem','CADERNO FAFIPA','gabarito',r.gab,'marcada',r.marc,
          'sem_gabarito', case when r.gab is null then true else null end,
          'reclassificado_por', case when r.q >= 200 then 'migration 0122' else null end))
        || case when r.q in (192,197,198,199,234,235,236,240,241,242)
             then jsonb_build_object('gabarito_determinado',r.gab,
                  'gabarito_fonte','sem gabarito oficial da banca; ver 0111 / gabaritos_determinados.json')
             else '{}'::jsonb end)
      returning id into v_q;
    else
      update public.questions set tags = tags || jsonb_build_object('unidade',r.un) where id=v_q;
    end if;

    if r.gab is not null then
      insert into public.question_attempts(user_id,question_id,session_id,attempted_at,
                                           is_correct,contact_type)
      values (v_user,v_q,v_sess,'2026-11-15 16:00:00-03', r.gab=r.marc,'primeira_tentativa');
      comgab := comgab + 1;
      if r.gab=r.marc then ok := ok + 1; end if;
    end if;
    n := n + 1;
  end loop;

  if n <> 62 then raise exception '0122: esperava 62, processei %', n; end if;
  if comgab <> 61 or ok <> 46 then raise exception '0122: esperava 46/61, obtive %/%', ok, comgab; end if;

  insert into public.session_results(user_id,session_id,questions_total,correct_total,
         wrong_total,new_questions,review_questions,score,score_is_estimate,metadata)
  values (v_user,v_sess,61,46,15,61,0,75.4,false,
    jsonb_build_object('bloco','189-250','min_por_questao',1.16,
      'fora_do_placar','241 sem gabarito publicado e nao determinada',
      'dentro_do_edital',jsonb_build_object('n',54,'acertos',41,'pct',75.9),
      'fora_do_edital',jsonb_build_object('n',7,'acertos',5,
        'quais','201, 220, 222, 227, 230, 245, 246: estatutos de servidores e Leis Organicas de outros municipios')));

  raise notice '0122 ok';
end $$;
