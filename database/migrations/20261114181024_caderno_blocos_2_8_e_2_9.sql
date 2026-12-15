-- Exportado em 16/12/2026 de supabase_migrations.schema_migrations (version 20261114181024, name caderno_blocos_2_8_e_2_9).
-- O arquivo nao existia no repositorio (auditoria docs/06, D1). Conteudo identico ao aplicado no banco.

-- 0120 — Blocos 2.8 (157-170) e 2.9 (171-188) do caderno, 38 min, 14/11/2026
-- Folha com as letras marcadas, sem correcao. Corrigi contra o gabarito da
-- banca lido do PDF (parser por coordenada) e, onde a banca nao publicou,
-- contra gabaritos_determinados.json (migration 0111).
--   2.8  11/13  (166 e 168 erradas; 167 EM ABERTO, fora do placar)
--   2.9  13/17  (178, 182, 184, 187 erradas; 185 EM ABERTO, fora do placar)
--   24/30 = 80,0%. Tempo rateado por questao: 2.8 16,6 min, 2.9 21,4 min.
-- 168, 169 (Codigo de Mercedes) e 186 (Codigo de Medianeira) sao lei municipal
-- alheia, vazamento da 0113; marcadas com a tag, classificacao mantida.
do $$
declare
  v_user uuid := 'b0d56062-0a37-48de-ae34-5aa79be0aa2a';
  v_exam uuid := '8dfb6aba-99fa-4513-8e23-1fb3d60fe68d';
  v_board uuid := 'e7e5c690-d2a7-4335-b55c-2bdfff4563db';
  v_disc uuid := '34982203-64ae-4486-8ee5-ce125f29993c';
  s28 uuid; s29 uuid; set28 uuid; set29 uuid; v_q uuid; r record;
  n int := 0; ok28 int := 0; ok29 int := 0; t28 int := 0; t29 int := 0;
begin
  select id into set28 from public.question_sets where user_id=v_user and name like 'Tópicos Mesclados — 2.8%';
  select id into set29 from public.question_sets where user_id=v_user and name like 'Tópicos Mesclados — 2.9%';
  if set28 is null or set29 is null then raise exception '0120: conjunto 2.8 ou 2.9 nao encontrado'; end if;

  insert into public.study_sessions(user_id,occurred_at,exam_id,board_id,discipline_id,
         question_set_id,study_type,duration_minutes,notes,status,metadata)
  values (v_user,'2026-11-14 15:00:00-03',v_exam,v_board,v_disc,set28,'questao',16.6,
    'Caderno FAFIPA, bloco 157-170 (unidade 2.8 inteira), 14 questoes. 11 acertos, 2 erros, 1 sem gabarito.',
    'ativo',jsonb_build_object('bloco','157-170','unidade','2.8','duracao_e_estimativa',true,
      'rateio','38 min medidos para 157-188; rateados por questao: 14/32 x 38 = 16,6'))
  returning id into s28;

  insert into public.study_sessions(user_id,occurred_at,exam_id,board_id,discipline_id,
         question_set_id,study_type,duration_minutes,notes,status,metadata)
  values (v_user,'2026-11-14 15:17:00-03',v_exam,v_board,v_disc,set29,'questao',21.4,
    'Caderno FAFIPA, bloco 171-188 (unidade 2.9 inteira), 18 questoes. 13 acertos, 4 erros, 1 sem gabarito.',
    'ativo',jsonb_build_object('bloco','171-188','unidade','2.9','duracao_e_estimativa',true,
      'rateio','38 min medidos para 157-188; rateados por questao: 18/32 x 38 = 21,4'))
  returning id into s29;

  insert into public.study_session_boards(user_id,session_id,board_id)
  values (v_user,s28,v_board),(v_user,s29,v_board);

  for r in select * from (values
    (157,'2.8','E','E'),(158,'2.8','A','A'),(159,'2.8','E','E'),(160,'2.8','A','A'),
    (161,'2.8','E','E'),(162,'2.8','B','B'),(163,'2.8','D','D'),(164,'2.8','A','A'),
    (165,'2.8','B','B'),(166,'2.8','B','D'),(167,'2.8',null,'D'),(168,'2.8','D','C'),
    (169,'2.8','D','D'),(170,'2.8','C','C'),
    (171,'2.9','A','A'),(172,'2.9','D','D'),(173,'2.9','C','C'),(174,'2.9','A','A'),
    (175,'2.9','B','B'),(176,'2.9','D','D'),(177,'2.9','A','A'),(178,'2.9','A','C'),
    (179,'2.9','D','D'),(180,'2.9','B','B'),(181,'2.9','A','A'),(182,'2.9','A','D'),
    (183,'2.9','D','D'),(184,'2.9','A','B'),(185,'2.9',null,'C'),(186,'2.9','B','B'),
    (187,'2.9','A','B'),(188,'2.9','A','A')
  ) as t(q, un, gab, marc)
  loop
    select id into v_q from public.questions
     where user_id=v_user and tags ? 'questao_caderno' and (tags->>'questao_caderno')::int=r.q;
    if v_q is null then
      insert into public.questions(user_id,question_set_id,external_id,year,tags)
      values (v_user, case when r.un='2.8' then set28 else set29 end,
        'FAFIPA-CAD-'||lpad(r.q::text,3,'0'), 2026,
        jsonb_strip_nulls(jsonb_build_object('caderno','FAFIPA','questao_caderno',r.q,
          'unidade',r.un,'prova_origem','CADERNO FAFIPA','gabarito',r.gab,'marcada',r.marc,
          'sem_gabarito', case when r.gab is null then true else null end))
        || case when r.q in (162,166,167,178,179,185,186)
             then jsonb_build_object('gabarito_determinado',r.gab,'gabarito_fonte',
                  'sem gabarito oficial da banca; ver migration 0111 / gabaritos_determinados.json')
             else '{}'::jsonb end
        || case when r.q in (168,169,186)
             then jsonb_build_object('lei_municipal_alheia',true,
                  'nota','Codigo de Obras/Posturas de Mercedes (168,169) ou Medianeira (186); nao vale para Curitiba. Ver migration 0113')
             else '{}'::jsonb end)
      returning id into v_q;
    end if;

    if r.gab is not null then
      insert into public.question_attempts(user_id,question_id,session_id,attempted_at,
                                           is_correct,contact_type)
      values (v_user, v_q, case when r.un='2.8' then s28 else s29 end,
              '2026-11-14 15:00:00-03', r.gab = r.marc, 'primeira_tentativa');
      if r.un='2.8' then t28:=t28+1; if r.gab=r.marc then ok28:=ok28+1; end if;
                     else t29:=t29+1; if r.gab=r.marc then ok29:=ok29+1; end if; end if;
    end if;
    n := n + 1;
  end loop;

  if n <> 32 then raise exception '0120: esperava 32 questoes, processei %', n; end if;
  if ok28 <> 11 or t28 <> 13 then raise exception '0120: 2.8 esperado 11/13, obtive %/%', ok28, t28; end if;
  if ok29 <> 13 or t29 <> 17 then raise exception '0120: 2.9 esperado 13/17, obtive %/%', ok29, t29; end if;

  insert into public.session_results(user_id,session_id,questions_total,correct_total,
         wrong_total,new_questions,review_questions,score,score_is_estimate,metadata)
  values (v_user,s28,13,11,2,13,0,84.6,false,
          jsonb_build_object('unidade','2.8','bloco','157-170',
            'fora_do_placar','167 sem gabarito publicado e nao determinada',
            'descontando_lei_municipal_alheia',jsonb_build_object('n',11,'acertos',10,'pct',90.9))),
         (v_user,s29,17,13,4,17,0,76.5,false,
          jsonb_build_object('unidade','2.9','bloco','171-188',
            'fora_do_placar','185 sem gabarito publicado e nao determinada',
            'descontando_lei_municipal_alheia',jsonb_build_object('n',16,'acertos',12,'pct',75.0)));

  raise notice '0120 ok';
end $$;
