-- Exportado em 16/12/2026 de supabase_migrations.schema_migrations (version 20261111182053, name 0099_reverte_0098_aplicada_sem_autorizacao).
-- O arquivo nao existia no repositorio (auditoria docs/06, D1). Conteudo identico ao aplicado no banco.

-- 0099 — Reverte integralmente a migration 0098
--
-- MOTIVO: a 0098 foi aplicada SEM AUTORIZACAO. O usuario perguntou "como
-- colocar a resolucao no painel?" — uma pergunta sobre metodo — e eu executei
-- em vez de responder. Ele classificou como erro grave e mandou reverter.
--
-- E a TERCEIRA vez que ajo antes de perguntar nesta preparacao:
--   0076  retratei uma conclusao com base em metadado de arquivo, sem perguntar
--   0087  registrei ressalva na Q04 do simulado 11 por defeito de material
--   0098  registrei uma sessao inteira em resposta a uma pergunta de metodo
-- Nas duas primeiras eu registrei a licao e repeti assim mesmo. Fica aqui de
-- novo, agora como regra dura: NENHUMA escrita no painel sem "pode aplicar"
-- explicito do usuario.
--
-- ALEM DO PROBLEMA DE PROCESSO, a 0098 tinha dois defeitos tecnicos reais:
--   1. vinculou tudo a disciplina 'Legislacao Especifica' de id
--      d40732c0-90f6-435d-b716-740b3987c037, que e uma DUPLICATA orfa — a
--      disciplina de verdade e 9c5b311e-c889-4442-bb0b-1a4a9689cccb, com 28
--      cadernos. Meu 'limit 1' pegou a errada porque assumi que so havia uma.
--   2. marcou as questoes de 2.5 (Hidrologia) e 2.7 (Acessibilidade) como
--      Legislacao Especifica, porque usou uma disciplina so para as 31.
--
-- O conteudo (31 questoes, 23 acertos em 28, 49 min) sera recarregado nas
-- migrations seguintes, na estrutura por unidade do edital que o usuario
-- escolheu em 11/11/2026.

do $$
declare
  v_user uuid := 'b0d56062-0a37-48de-ae34-5aa79be0aa2a';
  n_att int; n_q int; n_sr int; n_ss int; n_qs int; n_disc int;
begin
  delete from public.question_attempts
   where user_id=v_user and metadata->>'carregado_por'='migration 0098';
  get diagnostics n_att = row_count;

  delete from public.questions
   where user_id=v_user and metadata->>'carregado_por'='migration 0098';
  get diagnostics n_q = row_count;

  delete from public.session_results
   where session_id in (select id from public.study_sessions
                         where user_id=v_user and notes like 'Caderno FAFIPA, 11/11/2026%');
  get diagnostics n_sr = row_count;

  delete from public.study_sessions
   where user_id=v_user and notes like 'Caderno FAFIPA, 11/11/2026%';
  get diagnostics n_ss = row_count;

  delete from public.question_sets
   where user_id=v_user and metadata->>'origem'='migration 0098';
  get diagnostics n_qs = row_count;

  -- a disciplina duplicada orfa so pode sair se nao sobrou nada apontando
  delete from public.disciplines d
   where d.id='d40732c0-90f6-435d-b716-740b3987c037'
     and not exists (select 1 from public.question_sets x where x.discipline_id=d.id)
     and not exists (select 1 from public.study_sessions x where x.discipline_id=d.id)
     and not exists (select 1 from public.exam_topics x where x.discipline_id=d.id)
     and not exists (select 1 from public.error_records x where x.discipline_id=d.id);
  get diagnostics n_disc = row_count;

  raise notice '0099 revertida: % tentativas, % questoes, % resultados, % sessoes, % cadernos, % disciplina duplicada',
               n_att, n_q, n_sr, n_ss, n_qs, n_disc;

  if exists (select 1 from public.questions where user_id=v_user and tags ? 'caderno') then
    raise exception 'sobrou questao de caderno apos a reversao';
  end if;
  if (select count(*) from public.questions where user_id=v_user) <> 480 then
    raise exception 'esperava voltar a 480 questoes (so os simulados), ha %',
                    (select count(*) from public.questions where user_id=v_user);
  end if;
end $$;
