-- COPIA DE REFERENCIA do que esta registrado em supabase_migrations.schema_migrations (version 20261116224539, name 0127_gabaritos_caderno_pendentes_e_reclassificacao_pessoal).
-- NAO aplicar: o arquivo do repositorio e 0127_gabaritos_caderno_pendentes_e_reclassificacao_pessoal.sql. Ver database/migrations/DIVERGENCIAS.md.

do $$
declare
  v_user uuid := 'b0d56062-0a37-48de-ae34-5aa79be0aa2a';
  n int;
  rec record;
begin
  -- 1) gabaritos (tags) -- 102,103,109,110,115,185,241
  for rec in select * from (values
    (102,'E','alta','NBR 6122:2022 itens 7.7.1 (60 cm, item I falso), 7.7.2 (1,5 m, item II) e bloco com angulo beta >= 60 graus (item III); confere com o marcador GABARITO PRELIMINAR da prova original (Amapora q19)'),
    (103,'C','alta','NBR 6122:2022 item 3.34: nega medida para uma serie de dez golpes; confere com o marcador GABARITO PRELIMINAR da prova original (Amapora q20)'),
    (109,'C','media','marcador GABARITO PRELIMINAR na prova original (Douradina q48); texto da Lei 21/1998 nao conferido; definitivo da banca nao conferido'),
    (110,'C','media','marcador GABARITO PRELIMINAR na prova original (Douradina q50); texto da LC 39/2012 nao conferido; definitivo da banca nao conferido'),
    (115,'A','media','marcador GABARITO PRELIMINAR na prova original (Presidente Castelo Branco q17); texto da Lei 853/2012 nao conferido; definitivo da banca nao conferido'),
    (185,'C','media','conhecimento tecnico: momentos volventes em lajes maciças geram fissuras inclinadas nos cantos, formando triangulos aproximadamente isosceles; fonte primaria nao consultada; banca nao publicou'),
    (241,'D','alta','Lei 1.100 de Medianeira (Codigo de Obras), art. 8o I e art. 18: consulta previa dos indices urbanisticos (Guia Amarela); banca nao publicou')
  ) as t(q,g,conf,fonte)
  loop
    update public.questions set tags = tags || jsonb_build_object('gabarito',rec.g,'gabarito_confianca',rec.conf,'gabarito_fonte',rec.fonte,'gabarito_determinado','migration 0127 em 16/11/2026')
     where user_id=v_user and (tags->>'questao_caderno')=rec.q::text and tags->>'gabarito' is null;
    get diagnostics n = row_count;
    if n<>1 then raise exception '0127: questao % nao atualizada (%)', rec.q, n; end if;
  end loop;

  -- 2) reclassificacao: regime de pessoal de outro municipio -> FORA do edital (estavam em 2.4 Geologia)
  update public.questions set tags = tags || jsonb_build_object('unidade','FORA','regime_de_pessoal_outro_municipio',true,'reclassificado_por','migration 0127: nao e geologia; regime de pessoal de outro municipio, fora do edital')
   where user_id=v_user and (tags->>'questao_caderno') in ('109','110','115') and tags->>'unidade'='2.4';
  get diagnostics n = row_count;
  if n<>3 then raise exception '0127: reclassificacao esperava 3, fez %', n; end if;

  -- 3) tentativas que faltavam (185 e 241: marcou a correta) + resultado das sessoes
  insert into public.question_attempts(user_id,question_id,session_id,attempted_at,contact_type,is_correct,metadata)
  select v_user,q.id,'9d499652-ed70-4b6b-bd5d-96be3607bf2b','2026-11-14 18:00:00+00','primeira_tentativa',true,'{"criada_em":"migration 0127","motivo":"gabarito antes nao publicado"}'::jsonb
    from public.questions q where q.user_id=v_user and (q.tags->>'questao_caderno')='185' and q.tags->>'marcada'='C'
     and not exists (select 1 from public.question_attempts a where a.question_id=q.id);
  get diagnostics n = row_count; if n<>1 then raise exception '0127: tentativa 185 (%)', n; end if;
  insert into public.question_attempts(user_id,question_id,session_id,attempted_at,contact_type,is_correct,metadata)
  select v_user,q.id,'526b507a-783a-4f98-9fff-05a27f801a97','2026-11-15 19:00:00+00','primeira_tentativa',true,'{"criada_em":"migration 0127","motivo":"gabarito antes nao publicado"}'::jsonb
    from public.questions q where q.user_id=v_user and (q.tags->>'questao_caderno')='241' and q.tags->>'marcada'='D'
     and not exists (select 1 from public.question_attempts a where a.question_id=q.id);
  get diagnostics n = row_count; if n<>1 then raise exception '0127: tentativa 241 (%)', n; end if;

  update public.session_results set questions_total=18, correct_total=14
   where session_id='9d499652-ed70-4b6b-bd5d-96be3607bf2b' and questions_total=17 and correct_total=13 and wrong_total=4;
  get diagnostics n = row_count; if n<>1 then raise exception '0127: resultado 171-188'; end if;
  update public.session_results set questions_total=62, correct_total=48
   where session_id='526b507a-783a-4f98-9fff-05a27f801a97' and questions_total=61 and correct_total=47 and wrong_total=14;
  get diagnostics n = row_count; if n<>1 then raise exception '0127: resultado 189-250'; end if;

  update public.study_sessions set notes = notes || E'\n\n[0127, 16/11/2026] A questao 185 (gabarito C, acerto) passou a contar: 18 questoes, 14 acertos, 4 erros.'
   where id='9d499652-ed70-4b6b-bd5d-96be3607bf2b';
  update public.study_sessions set notes = notes || E'\n\n[0127, 16/11/2026] A questao 241 (gabarito D, acerto) passou a contar: 62 questoes, 48 acertos, 14 erros (ja incluia a correcao da 210 na 0125).'
   where id='526b507a-783a-4f98-9fff-05a27f801a97';
  raise notice '0127 aplicada';
end $$;
