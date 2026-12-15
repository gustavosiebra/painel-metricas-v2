-- Fase 5 (auditoria 16/12/2026, D4): COPIA dos 14 laudos de user_parameters para tabela propria.
-- Nada e removido de user_parameters. Desfazer: drop table public.analysis_notes;
create table if not exists public.analysis_notes (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  key text not null,
  scope text,
  value jsonb not null,
  source_updated_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (user_id, key)
);
comment on table public.analysis_notes is 'Laudos e analises (documentos JSON), separados dos parametros lidos pelo codigo (user_parameters).';

alter table public.analysis_notes enable row level security;
create policy analysis_notes_own on public.analysis_notes
  for all to authenticated
  using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));

revoke all on public.analysis_notes from anon;
revoke truncate, trigger, references on public.analysis_notes from authenticated;
grant select, insert, update, delete on public.analysis_notes to authenticated;

insert into public.analysis_notes (user_id, key, scope, value, source_updated_at)
select user_id, key, scope, value, updated_at
from public.user_parameters
where key in ('benchmark_fafipa_cruz_machado_2025','benchmark_fafipa_eng_civil_2026','compromisso_realocacao_fila',
  'sensei_01_turma','benchmark_por_prova_de_origem','projecao_classificacao_curitiba','tjce_2026_resultado_final',
  'classificacao_real_paranaeducacao_168','varredura_norma_superada','retratacao_regras_dose_espacamento',
  'medicao_unidade_2_5','concorrencia_curitiba_5_2026','medicao_unidade_2_1','vazamento_legislacao_municipal_alheia')
on conflict (user_id, key) do nothing;
