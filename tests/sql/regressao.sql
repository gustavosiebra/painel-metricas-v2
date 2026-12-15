-- Regressao SQL do painel (somente leitura). Rodar no SQL Editor do Supabase; cada linha deve ter ok = true.
-- Criado na auditoria de 16/12/2026.

-- 1. Wilson: exemplo documentado em docs/03 (242 de 378 -> 60.803)
select 'wilson 242/378 = 60.803' as teste,
       round(wilson_lower_bound(242, 378)::numeric, 3) = 60.803 as ok;

-- 2. Nenhuma view do schema public sem security_invoker
select 'views sem security_invoker = 0' as teste,
       count(*) = 0 as ok
from pg_class c join pg_namespace n on n.oid = c.relnamespace
where n.nspname = 'public' and c.relkind = 'v'
  and not coalesce((select option_value = 'true' from pg_options_to_table(c.reloptions)
                    where option_name = 'security_invoker'), false);

-- 3. anon sem SELECT em tabelas e views do public
select 'anon sem select em tabelas/views = 0' as teste, count(*) = 0 as ok
from information_schema.role_table_grants
where table_schema = 'public' and grantee = 'anon' and privilege_type = 'SELECT';

-- 4. Nenhuma policy aplicada ao papel public
select 'policies com role public = 0' as teste, count(*) = 0 as ok
from pg_policies where schemaname = 'public' and 'public' = any(roles);

-- 5. anon nao executa funcoes do public
select 'anon sem execute em funcoes = 0' as teste, count(*) = 0 as ok
from information_schema.routine_privileges
where routine_schema = 'public' and grantee in ('anon','PUBLIC') and privilege_type = 'EXECUTE';

-- 6. Padroes de parametros (devem bater com PARAM_DEFAULTS em frontend/js/services/parameterService.js)
select 'param_default wilson 55/70' as teste,
       param_default('wilson_thresholds') = '{"atencao":55,"consolidado":70}'::jsonb as ok;
select 'param_default minimos 30' as teste,
       param_default('diagnostico_min_n') = '30'::jsonb and param_default('estabilidade_min_n') = '30'::jsonb as ok;
