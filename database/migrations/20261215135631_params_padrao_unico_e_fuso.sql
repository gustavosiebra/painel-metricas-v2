-- 16/12/2026 — Auditoria D3 (docs/06-auditoria-2026-12-16.md), decisões do usuário.
--
-- (a) Limiares padrão num lugar só. Até hoje o padrão de wilson_thresholds estava escrito dentro de
--     4 views (v_diagnostico_caderno, _disciplina, _geral e v_edital_cobertura) como 80/60, enquanto a
--     tela de Configurações (parameterService.PARAM_DEFAULTS) mostrava 70/55. Quem não tem linha própria
--     em user_parameters (6 contas hoje) via diagnóstico em 80/60 e Configurações em 70/55.
--     Agora get_user_param() consulta param_default(chave) antes de usar o default do chamador.
--     Para as chaves que param_default conhece, o valor passado pelas views é ignorado. Para as demais
--     chaves, nada muda. Usuários COM linha própria (você, ab9deffc) não são afetados.
--
-- (b) media_movel_semanal() agrupava por dia UTC; as demais telas usam America/Fortaleza.
--     Passa a agrupar por dia de Fortaleza (3 de 658 sessões mudavam de dia).
--
-- Desfazer: recriar get_user_param com o corpo anterior (select coalesce((select up.value ... limit 1), p_default))
-- e media_movel_semanal com ss.occurred_at::date; drop function param_default(text).

create or replace function public.param_default(p_key text)
returns jsonb
language sql
immutable
set search_path to ''
as $$
  -- Manter igual a PARAM_DEFAULTS em frontend/js/services/parameterService.js.
  select case p_key
    when 'wilson_thresholds'  then '{"atencao": 55, "consolidado": 70}'::jsonb
    when 'diagnostico_min_n'  then '30'::jsonb
    when 'estabilidade_min_n' then '30'::jsonb
    when 'janela_tendencia'   then '{"curta": 100, "longa": 300}'::jsonb
    else null
  end;
$$;

revoke execute on function public.param_default(text) from public, anon;
grant  execute on function public.param_default(text) to authenticated;

create or replace function public.get_user_param(p_user_id uuid, p_key text, p_default jsonb)
returns jsonb
language sql
stable
set search_path to ''
as $$
  select coalesce(
    (select up.value from public.user_parameters up
     where up.user_id = p_user_id and up.scope = 'global' and up.key = p_key
     limit 1),
    public.param_default(p_key),
    p_default
  );
$$;

create or replace function public.media_movel_semanal(p_discipline_id uuid default null)
returns table(dia date, questoes integer, acertos integer, pct_acerto_dia numeric, media_movel_7d numeric)
language sql
stable
set search_path to ''
as $$
  with daily as (
    select
      (ss.occurred_at at time zone 'America/Fortaleza')::date as dia,
      sum(sr.questions_total)::int as questoes,
      sum(sr.correct_total)::int as acertos
    from public.study_sessions ss
    join public.session_results sr on sr.session_id = ss.id
    where ss.status = 'ativo'
      and ss.study_type in ('questao', 'simulado', 'prova_oficial', 'discursiva')
      and (p_discipline_id is null or ss.discipline_id = p_discipline_id)
    group by (ss.occurred_at at time zone 'America/Fortaleza')::date
  )
  select
    d.dia,
    d.questoes,
    d.acertos,
    round(100.0 * d.acertos / nullif(d.questoes, 0), 2) as pct_acerto_dia,
    round(
      avg(100.0 * d.acertos / nullif(d.questoes, 0)) over (
        order by d.dia
        range between '6 days'::interval preceding and current row
      ),
      2
    ) as media_movel_7d
  from daily d
  order by d.dia;
$$;
