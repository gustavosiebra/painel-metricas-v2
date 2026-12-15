-- Exportado em 16/12/2026 de supabase_migrations.schema_migrations (version 20261109231405, name 0088_corrige_lista_de_erros_simulado_10).
-- O arquivo nao existia no repositorio (auditoria docs/06, D1). Conteudo identico ao aplicado no banco.

-- 0088 — Corrige a lista de erros do simulado 10
--
-- A migration 0081 retirou a Q24 da lista (gabarito definitivo B, que foi o que
-- ele marcou) e gravou erros = [14,20,28,37,39,40]. São SEIS, mas o resultado é
-- 33/40, ou seja SETE erros. A Q08 (Informática, criptografia assimétrica)
-- sumiu da lista por descuido meu na reescrita do array.
--
-- Conferência: exam_attempt_blocks do simulado 10 registra INF 4/5, logo existe
-- exatamente um erro de Informática — a Q08. A nota, o score e os blocos sempre
-- estiveram corretos; só o array de diagnóstico estava incompleto.
--
-- Lista correta: 8, 14, 20, 28, 37, 39, 40.

do $$
declare v_sess uuid; v_n int;
begin
  select id into v_sess from public.study_sessions
   where user_id='b0d56062-0a37-48de-ae34-5aa79be0aa2a'
     and study_type='simulado' and notes like 'Simulado FAFIPA no 10 %';
  if v_sess is null then raise exception 'simulado 10 nao encontrado'; end if;

  update public.study_sessions
     set metadata = metadata || jsonb_build_object(
       'erros', jsonb_build_array(8,14,20,28,37,39,40),
       'correcao_0088','a 0081 gravou seis erros quando sao sete; a Q08 (INF, criptografia assimetrica) caiu do array por descuido na reescrita. Nota, score e blocos sempre estiveram corretos.')
   where id = v_sess;

  select jsonb_array_length(metadata->'erros') into v_n from public.study_sessions where id=v_sess;
  if v_n <> 7 then raise exception 'esperado 7 erros, encontrado %', v_n; end if;
  raise notice 'lista de erros do simulado 10 corrigida para 7 itens';
end $$;
