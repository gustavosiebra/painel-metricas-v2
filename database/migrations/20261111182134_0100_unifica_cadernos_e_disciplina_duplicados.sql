-- Exportado em 16/12/2026 de supabase_migrations.schema_migrations (version 20261111182134, name 0100_unifica_cadernos_e_disciplina_duplicados).
-- O arquivo nao existia no repositorio (auditoria docs/06, D1). Conteudo identico ao aplicado no banco.

-- 0100 — Unifica cadernos duplicados e corrige o ano errado do Decreto 383
--
-- AUTORIZADO pelo usuario em 11/11/2026 ("sim, unificar os tres casos").
--
-- ACHADO AO LEVANTAR A ESTRUTURA A PEDIDO DELE: o acervo de cadernos ja tinha
-- duplicacao fragmentando o rastreamento, que e exatamente o que ele quer
-- evitar. Tres casos:
--
-- CASO 1 — Decreto 383 (ETP), dois cadernos, um com o ANO ERRADO
--   d48af4b0 'DECRETO 383/2021 - Regulamenta a elaboracao do ETP' .. 2 sessoes, 20 q
--   f3453f21 'Decreto 383/2023 - Regulamento o ETP' ................ 1 sessao,  0 q
--   O edital de Curitiba, item 2.1.13, cobra o Decreto Municipal no 383, de
--   10 de marco de 2023. Nao existe 383/2021 na materia. O nome ficou errado.
--   Mantido o d48af4b0 (tem as 20 questoes), renomeado corretamente, e as
--   sessoes do f3453f21 migram para ele.
--
-- CASO 2 — Decreto 2.397/2023 (edificacoes), dois cadernos, 1 sessao cada
--   ce4bd7b1 'Decreto Municipal no 2.397/2023 - Regulamentacao das edificacoes'
--   fe88f89c 'DECRETO No 2397 Dispoe sobre a Regulamentacao das Edificacoes'
--   Mantido o ce4bd7b1 (nome mais completo e no padrao dos demais).
--
-- CASO 3 — a disciplina 'Legislacao Especifica' estava duplicada
--   9c5b311e .. 28 cadernos, 26 sessoes .. a boa
--   d40732c0 ..  1 caderno,   1 sessao  .. duplicata orfa, criada por engano
--   A orfa ja foi removida pela migration 0099, junto com a reversao da 0098.
--   Nada a fazer aqui; fica o registro para quem ler o historico.
--
-- NADA E APAGADO SEM MIGRAR. As sessoes dos cadernos descartados sao
-- repontadas para o caderno mantido antes do delete, entao nenhum historico
-- de estudo se perde. Os vinculos com topicos do edital tambem migram, sem
-- criar duplicata.

do $$
declare
  v_user uuid := 'b0d56062-0a37-48de-ae34-5aa79be0aa2a';
  keep_383 uuid := 'd48af4b0-cece-4505-bd85-083454945c69';
  drop_383 uuid := 'f3453f21-7378-41fc-945e-f283364f9207';
  keep_239 uuid := 'ce4bd7b1-93ce-4b89-9321-1e151b98ed3c';
  drop_239 uuid := 'fe88f89c-5ea3-4e3a-bc25-b6e016a7eacf';
  n int;
begin
  -- ---------- CASO 1 ----------
  update public.study_sessions set question_set_id = keep_383
   where user_id=v_user and question_set_id = drop_383;
  get diagnostics n = row_count;
  raise notice 'Decreto 383: % sessoes migradas', n;

  insert into public.exam_topic_question_sets(topic_id, question_set_id)
  select x.topic_id, keep_383 from public.exam_topic_question_sets x
   where x.question_set_id = drop_383
     and not exists (select 1 from public.exam_topic_question_sets y
                      where y.topic_id=x.topic_id and y.question_set_id=keep_383);
  delete from public.exam_topic_question_sets where question_set_id = drop_383;
  delete from public.question_sets where id = drop_383;

  update public.question_sets
     set name = 'Decreto Municipal nº 383/2023 - Estudo Técnico Preliminar (ETP)',
         metadata = coalesce(metadata,'{}'::jsonb) || jsonb_build_object(
           'unificado_em','2026-11-11',
           'migration','0100',
           'nome_anterior','DECRETO 383/2021 - Regulamenta a elaboração do estudo técnico preliminar - ETP',
           'correcao','o ano estava errado: o edital de Curitiba (item 2.1.13) cobra o Decreto Municipal nº 383, de 10 de março de 2023',
           'absorveu','caderno duplicado "Decreto 383/2023 - Regulamento o ETP" (f3453f21), com suas sessoes')
   where id = keep_383;

  -- ---------- CASO 2 ----------
  update public.study_sessions set question_set_id = keep_239
   where user_id=v_user and question_set_id = drop_239;
  get diagnostics n = row_count;
  raise notice 'Decreto 2.397: % sessoes migradas', n;

  insert into public.exam_topic_question_sets(topic_id, question_set_id)
  select x.topic_id, keep_239 from public.exam_topic_question_sets x
   where x.question_set_id = drop_239
     and not exists (select 1 from public.exam_topic_question_sets y
                      where y.topic_id=x.topic_id and y.question_set_id=keep_239);
  delete from public.exam_topic_question_sets where question_set_id = drop_239;
  delete from public.question_sets where id = drop_239;

  update public.question_sets
     set metadata = coalesce(metadata,'{}'::jsonb) || jsonb_build_object(
           'unificado_em','2026-11-11',
           'migration','0100',
           'absorveu','caderno duplicado "DECRETO Nº 2397 Dispoe sobre a Regulamentacao das Edificacoes" (fe88f89c), com sua sessao')
   where id = keep_239;

  -- ---------- CONFERENCIA ----------
  if exists (select 1 from public.question_sets
              where user_id=v_user and name ilike '%383%' and name not ilike '%383/2023%') then
    raise exception 'sobrou caderno do Decreto 383 fora do padrao';
  end if;
  if (select count(*) from public.question_sets where user_id=v_user and name ilike '%2397%' or name ilike '%2.397%') <> 1 then
    raise exception 'esperava 1 caderno do Decreto 2.397, ha %',
      (select count(*) from public.question_sets where user_id=v_user and (name ilike '%2397%' or name ilike '%2.397%'));
  end if;
  if exists (select 1 from public.disciplines where id='d40732c0-90f6-435d-b716-740b3987c037') then
    raise warning 'a disciplina duplicada ainda existe; deveria ter saido na 0099';
  end if;

  raise notice '0100 concluida';
end $$;
