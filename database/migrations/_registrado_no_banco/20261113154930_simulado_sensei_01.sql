-- COPIA DE REFERENCIA do que esta registrado em supabase_migrations.schema_migrations (version 20261113154930, name simulado_sensei_01).
-- NAO aplicar: o arquivo do repositorio e 0114_simulado_sensei_01.sql. Ver database/migrations/DIVERGENCIAS.md.

do $$
declare
  v_user uuid := 'b0d56062-0a37-48de-ae34-5aa79be0aa2a';
  v_disc uuid := '9c5b311e-c889-4442-bb0b-1a4a9689cccb';
  v_set  uuid;
  v_sess uuid;
  r record;
  v_q uuid;
  n_ok int := 0; n_tot int := 0;
begin
  select id into v_set from public.question_sets
   where user_id = v_user and name = 'Simulado Sensei 01 — Prefeitura de Curitiba';
  if v_set is null then
    insert into public.question_sets(user_id, discipline_id, name, source, status, learning_level, metadata)
    values (v_user, v_disc, 'Simulado Sensei 01 — Prefeitura de Curitiba',
            'Projeto Sensei da Aprovacao — planeja.senseiconcursos.com.br', 'ativo', 'novo',
            jsonb_build_object(
              'banca','SENSEI',
              'formato','40 questoes: LP 01-05, INF 06-10, CE 11-40 (igual ao edital 5/2026-PMC)',
              'tempo_oficial_min',240,
              'arquivo','FAFIPA/SIMULADOS/simuladoSensei.pdf',
              'observacao','questoes compiladas de varias bancas e autorais; NAO e FAFIPA, nao entra no benchmark por prova de origem'))
    returning id into v_set;
  end if;

  insert into public.study_sessions(user_id, occurred_at, discipline_id, question_set_id,
                                    study_type, duration_minutes, notes, status, metadata)
  values (v_user, '2026-11-12 20:00:00-03', v_disc, v_set, 'simulado', 89,
          'Simulado 01 do Projeto Sensei para a Prefeitura de Curitiba. 40 questoes em 89 min de 240 permitidos. 32 acertos. Correcao autodeclarada: o gabarito oficial esta na plataforma Planeja e nao foi fornecido.',
          'ativo',
          jsonb_build_object(
            'banca','SENSEI','tempo_permitido_min',240,'tempo_usado_pct',37.1,
            'min_por_questao',2.2,'pontos_escala_curitiba',64.00,
            'correcao','autodeclarada: usuario informou os 8 numeros errados e a letra marcada'))
  returning id into v_sess;

  for r in
    select * from (values
      ( 1,'LP' ,'1.1.LP', null), ( 2,'LP' ,'1.1.LP', null), ( 3,'LP' ,'1.1.LP', null),
      ( 4,'LP' ,'1.1.LP', null), ( 5,'LP' ,'1.1.LP', null),
      ( 6,'INF','1.2.INF',null), ( 7,'INF','1.2.INF',null), ( 8,'INF','1.2.INF',null),
      ( 9,'INF','1.2.INF',null), (10,'INF','1.2.INF',null),
      (11,'CE','2.4' ,null), (12,'CE','2.4' ,null), (13,'CE','2.4' ,null),
      (14,'CE','2.6' ,null), (15,'CE','2.6' ,null),
      (16,'CE','2.3' ,'C' ), (17,'CE','2.9' ,null), (18,'CE','2.9' ,null),
      (19,'CE','2.3' ,null), (20,'CE','IND' ,'A' ), (21,'CE','2.6' ,null),
      (22,'CE','2.4' ,'A' ), (23,'CE','2.6' ,null), (24,'CE','2.1' ,'C' ),
      (25,'CE','2.11',null), (26,'CE','2.1' ,null), (27,'CE','2.1' ,'D' ),
      (28,'CE','2.1' ,null), (29,'CE','2.6' ,null), (30,'CE','2.6' ,null),
      (31,'CE','2.6' ,'E' ), (32,'CE','2.5' ,'B' ), (33,'CE','2.5' ,'D' ),
      (34,'CE','2.11',null), (35,'CE','2.11',null), (36,'CE','2.11',null),
      (37,'CE','2.11',null), (38,'CE','2.10',null), (39,'CE','2.10',null),
      (40,'CE','2.8' ,null)
    ) as t(q, bloco, unidade, marcada)
    order by 1
  loop
    insert into public.questions(user_id, question_set_id, external_id, year, tags)
    values (v_user, v_set, 'SENSEI01-' || lpad(r.q::text,2,'0'), 2026,
            jsonb_strip_nulls(jsonb_build_object(
              'banca','SENSEI','sensei',1,'questao_sensei', r.q,
              'bloco', r.bloco,'unidade', r.unidade,
              'prova_origem','SENSEI 01 - Curitiba',
              'marcada', r.marcada,
              'gabarito_oficial_indisponivel', true)))
    returning id into v_q;

    insert into public.question_attempts(user_id, question_id, session_id, attempted_at,
                                         is_correct, contact_type)
    values (v_user, v_q, v_sess, '2026-11-12 20:00:00-03',
            (r.marcada is null), 'primeira_tentativa');

    n_tot := n_tot + 1;
    if r.marcada is null then n_ok := n_ok + 1; end if;
  end loop;

  if n_tot <> 40 then raise exception '0114: esperava 40 questoes, inseri %', n_tot; end if;
  if n_ok  <> 32 then raise exception '0114: esperava 32 acertos, contei %',  n_ok;  end if;

  insert into public.session_results(user_id, session_id, questions_total, correct_total,
                                     wrong_total, new_questions, review_questions,
                                     score, score_is_estimate, metadata)
  values (v_user, v_sess, 40, 32, 8, 40, 0, 64.00, true,
          jsonb_build_object(
            'escala','2,00 pontos por questao, igual ao edital 5/2026-PMC (80 na objetiva)',
            'por_bloco', jsonb_build_object(
              'LP',  jsonb_build_object('n',5,'acertos',5,'pct',100.0),
              'INF', jsonb_build_object('n',5,'acertos',5,'pct',100.0),
              'CE',  jsonb_build_object('n',30,'acertos',22,'pct',73.3)),
            'score_is_estimate_porque','gabarito oficial esta no Planeja e nao foi fornecido; correcao autodeclarada pelo usuario'));

  update public.questions set tags = tags || jsonb_build_object('gabarito_determinado','D',
      'gabarito_fonte','ABNT NBR 6118, item 15.8.1: para Nd >= 0,10 fcd Ac o indice de esbeltez nao pode ultrapassar 200','gabarito_confianca','alta')
   where user_id=v_user and tags->>'banca'='SENSEI' and (tags->>'questao_sensei')::int=16;
  update public.questions set tags = tags || jsonb_build_object('gabarito_determinado','C',
      'gabarito_fonte','ABNT NBR 5410, Tabela 25: esquema TN, Uo=220V, situacao 1, tempo 0,40 s; excecao de 5,0 s para circuitos de distribuicao e terminais que alimentem so equipamentos fixos','gabarito_confianca','alta')
   where user_id=v_user and tags->>'banca'='SENSEI' and (tags->>'questao_sensei')::int=20;
  update public.questions set tags = tags || jsonb_build_object('gabarito_determinado','C',
      'gabarito_fonte','ABNT NBR 6122, item 9.2.2.1 e Tabela 6: helice continua monitorada e pre-moldadas, 100 estacas','gabarito_confianca','media')
   where user_id=v_user and tags->>'banca'='SENSEI' and (tags->>'questao_sensei')::int=22;
  update public.questions set tags = tags || jsonb_build_object('gabarito_determinado','B',
      'gabarito_fonte','ABNT NBR 12216, item 5.21.4: chuveiro de emergencia e dispositivo lava-olhos','gabarito_confianca','alta')
   where user_id=v_user and tags->>'banca'='SENSEI' and (tags->>'questao_sensei')::int=31;
  update public.questions set tags = tags || jsonb_build_object('gabarito_determinado','C',
      'gabarito_fonte','medidas NAO estruturais de drenagem sao as de gestao: controle de lancamentos, zoneamento urbano, educacao ambiental. Jardim de chuva e telhado verde sao estruturais compensatorias','gabarito_confianca','alta')
   where user_id=v_user and tags->>'banca'='SENSEI' and (tags->>'questao_sensei')::int=32;
  update public.questions set tags = tags || jsonb_build_object('gabarito_determinado','C',
      'gabarito_fonte','diques e polders sao medidas estruturais INTENSIVAS, agem no leito, aceleram o escoamento e podem transferir a cheia para jusante','gabarito_confianca','alta')
   where user_id=v_user and tags->>'banca'='SENSEI' and (tags->>'questao_sensei')::int=33;
  update public.questions set tags = tags || jsonb_build_object(
      'gabarito_fonte','EM ABERTO: nao tenho o texto da Lei Municipal 15.511/2019 de Curitiba','gabarito_confianca','aberta')
   where user_id=v_user and tags->>'banca'='SENSEI' and (tags->>'questao_sensei')::int=24;
  update public.questions set tags = tags || jsonb_build_object(
      'gabarito_fonte','EM ABERTO: nao conferi a Lei Organica de Curitiba. A alternativa C reproduz a redacao do art. 168 da CF (entrega ate o dia vinte de cada mes) e e a candidata mais provavel, mas nao foi confirmada','gabarito_confianca','aberta')
   where user_id=v_user and tags->>'banca'='SENSEI' and (tags->>'questao_sensei')::int=27;

  raise notice '0114 ok';
end $$;
