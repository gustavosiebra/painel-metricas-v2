-- COPIA DE REFERENCIA do que esta registrado em supabase_migrations.schema_migrations (version 20261015185523, name 0040_desempenho_relativo).
-- NAO aplicar: o arquivo do repositorio e 0040_desempenho_relativo.sql. Ver database/migrations/DIVERGENCIAS.md.

alter table public.session_results
  add column if not exists peer_correct_pct numeric(5,2),
  add column if not exists difficulty_pct   numeric(5,2);

comment on column public.session_results.peer_correct_pct is
  'Acerto dos demais usuarios no mesmo caderno (%), lido no TEC com o seletor em "Apenas Resolvidas". Benchmark para o delta de desempenho relativo.';
comment on column public.session_results.difficulty_pct is
  'Indice de dificuldade media do caderno (%), metrica propria do TEC. NAO e a taxa de erro dos demais. Registrado para investigacao; nenhuma view consome ainda.';

alter table public.session_results
  drop constraint if exists session_results_peer_correct_pct_check,
  drop constraint if exists session_results_difficulty_pct_check;
alter table public.session_results
  add constraint session_results_peer_correct_pct_check
    check (peer_correct_pct is null or (peer_correct_pct >= 0 and peer_correct_pct <= 100)),
  add constraint session_results_difficulty_pct_check
    check (difficulty_pct is null or (difficulty_pct >= 0 and difficulty_pct <= 100));

drop view if exists public.v_desempenho_relativo cascade;
create view public.v_desempenho_relativo as
select ss.user_id, ss.id as session_id,
  (ss.occurred_at at time zone 'America/Fortaleza')::date as data,
  date_trunc('week', (ss.occurred_at at time zone 'America/Fortaleza'))::date as semana,
  ss.study_type, ss.discipline_id, ss.question_set_id, ss.exam_id,
  sr.questions_total, sr.correct_total,
  round(100.0 * sr.correct_total / sr.questions_total, 2) as acerto_pct,
  sr.peer_correct_pct, sr.difficulty_pct,
  round(100.0 * sr.correct_total / sr.questions_total - sr.peer_correct_pct, 2) as delta_pp
from public.study_sessions ss
join public.session_results sr on sr.session_id = ss.id
where ss.status = 'ativo'
  and ss.study_type in ('questao', 'caderno_erros')
  and sr.questions_total > 0
  and sr.peer_correct_pct is not null;

drop view if exists public.v_desempenho_relativo_semana cascade;
create view public.v_desempenho_relativo_semana as
select user_id, semana, count(*) as sessoes, sum(questions_total) as questoes,
  sum(correct_total) as acertos,
  round(100.0 * sum(correct_total) / sum(questions_total), 2) as acerto_pct,
  round(sum(peer_correct_pct * questions_total) / sum(questions_total), 2) as peer_pct,
  round(100.0 * sum(correct_total) / sum(questions_total)
        - sum(peer_correct_pct * questions_total) / sum(questions_total), 2) as delta_pp
from public.v_desempenho_relativo group by user_id, semana;

drop view if exists public.v_desempenho_relativo_disciplina cascade;
create view public.v_desempenho_relativo_disciplina as
select r.user_id, r.discipline_id, d.name as disciplina,
  count(*) as sessoes, sum(r.questions_total) as questoes,
  round(100.0 * sum(r.correct_total) / sum(r.questions_total), 2) as acerto_pct,
  round(sum(r.peer_correct_pct * r.questions_total) / sum(r.questions_total), 2) as peer_pct,
  round(100.0 * sum(r.correct_total) / sum(r.questions_total)
        - sum(r.peer_correct_pct * r.questions_total) / sum(r.questions_total), 2) as delta_pp,
  min(r.data) as primeira, max(r.data) as ultima
from public.v_desempenho_relativo r
left join public.disciplines d on d.id = r.discipline_id
group by r.user_id, r.discipline_id, d.name;

grant select on public.v_desempenho_relativo            to authenticated;
grant select on public.v_desempenho_relativo_semana     to authenticated;
grant select on public.v_desempenho_relativo_disciplina to authenticated;
