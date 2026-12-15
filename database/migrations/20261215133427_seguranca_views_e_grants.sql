-- 16/12/2026 — Fase 1 da auditoria (docs/06-auditoria-2026-12-16.md): S1, S2, S5, S8.
--
-- S1: 10 views sem security_invoker rodavam como dono e ignoravam a RLS; um usuário
--     logado qualquer (e o papel anon) lia os dados de estudo de outro usuário.
-- S2: anon e authenticated tinham todos os privilégios (inclui TRUNCATE, que ignora RLS).
-- S5: funções executáveis por PUBLIC/anon que não precisam ser.
-- S8: políticas com papel public em vez de authenticated; auth.uid() sem (select ...).
--
-- Antes (verificado em 16/12/2026): como authenticated de OUTRO usuário (Benjamim),
-- v_caderno_de_erros devolvia 301 linhas, v_edital_cobertura 402, v_tec_questoes 280
-- (dados do usuário b0d56062).
--
-- Desfazer: bloco comentado no final do arquivo.

-- ---------------------------------------------------------------- S1
alter view public.v_caderno_de_erros      set (security_invoker = true);
alter view public.v_edital_cobertura      set (security_invoker = true);
alter view public.v_erros_sem_ficha       set (security_invoker = true);
alter view public.v_erros_simulados       set (security_invoker = true);
alter view public.v_questoes_por_unidade  set (security_invoker = true);
alter view public.v_reteste_questoes      set (security_invoker = true);
alter view public.v_reteste_resumo        set (security_invoker = true);
alter view public.v_simulados_por_unidade set (security_invoker = true);
alter view public.v_tec_questoes          set (security_invoker = true);
alter view public.v_tec_resumo            set (security_invoker = true);

-- ---------------------------------------------------------------- S2
-- anon não precisa de nada em public: o app exige login e a autenticação passa pela API Auth.
revoke all on all tables    in schema public from anon;
revoke all on all sequences in schema public from anon;
-- authenticated não precisa de TRUNCATE (ignora RLS), TRIGGER nem REFERENCES.
revoke truncate, trigger, references on all tables in schema public from authenticated;

-- Objetos futuros criados por postgres (quem aplica as migrations) nascem sem acesso para anon.
alter default privileges for role postgres in schema public revoke all on tables    from anon;
alter default privileges for role postgres in schema public revoke all on sequences from anon;
alter default privileges for role postgres in schema public revoke all on functions from anon;

-- ---------------------------------------------------------------- S5
-- Funções: remover o EXECUTE implícito de PUBLIC e de anon; manter para authenticated
-- (as views e políticas as chamam como o usuário logado).
revoke execute on function public.admin_list_users()                                     from public, anon;
revoke execute on function public.classify_diagnostico(numeric, integer, integer, numeric, numeric) from public, anon;
revoke execute on function public.classify_gap_bucket(integer, jsonb)                    from public, anon;
revoke execute on function public.eficiencia_caderno(integer)                            from public, anon;
revoke execute on function public.get_user_param(uuid, text, jsonb)                      from public, anon;
revoke execute on function public.immutable_unaccent(text)                               from public, anon;
revoke execute on function public.media_movel_semanal(uuid)                              from public, anon;
revoke execute on function public.wilson_lower_bound(integer, integer, numeric)          from public, anon;
grant  execute on function public.admin_list_users()                                     to authenticated;
grant  execute on function public.classify_diagnostico(numeric, integer, integer, numeric, numeric) to authenticated;
grant  execute on function public.classify_gap_bucket(integer, jsonb)                    to authenticated;
grant  execute on function public.eficiencia_caderno(integer)                            to authenticated;
grant  execute on function public.get_user_param(uuid, text, jsonb)                      to authenticated;
grant  execute on function public.immutable_unaccent(text)                               to authenticated;
grant  execute on function public.media_movel_semanal(uuid)                              to authenticated;
grant  execute on function public.wilson_lower_bound(integer, integer, numeric)          to authenticated;
-- Função de gatilho de evento: não é para ser chamada via API por ninguém.
revoke execute on function public.rls_auto_enable() from public, anon, authenticated;

-- ---------------------------------------------------------------- S8
-- Papel explícito (authenticated) e (select auth.uid()) para avaliar uma vez por consulta.
alter policy error_records_delete          on public.error_records          to authenticated;
alter policy error_records_insert          on public.error_records          to authenticated;
alter policy error_records_select          on public.error_records          to authenticated;
alter policy error_records_update          on public.error_records          to authenticated;
alter policy exam_attempt_blocks_all       on public.exam_attempt_blocks    to authenticated;
alter policy exam_attempts_all             on public.exam_attempts          to authenticated;
alter policy exam_template_blocks_all      on public.exam_template_blocks   to authenticated;
alter policy exam_template_rules_all       on public.exam_template_rules    to authenticated;
alter policy exam_templates_all            on public.exam_templates         to authenticated;
alter policy exam_topic_qs_all             on public.exam_topic_question_sets to authenticated;
alter policy exam_topics_all               on public.exam_topics            to authenticated;

alter policy exam_events_own on public.exam_events
  to authenticated
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
alter policy exam_map_config_own on public.exam_map_config
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
alter policy study_session_boards_all_own on public.study_session_boards
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));

-- ================================================================ DESFAZER (não executar junto)
-- alter view public.v_caderno_de_erros      reset (security_invoker);   -- idem para as outras 9
-- grant all on all tables in schema public to anon;
-- grant truncate, trigger, references on all tables in schema public to authenticated;
-- grant execute on function public.admin_list_users(), public.rls_auto_enable() to anon, authenticated, public;
-- (demais funções: grant execute ... to public, anon)
-- alter policy <nome> on public.<tabela> to public;   -- para as 11 políticas do bloco S8 com papel
