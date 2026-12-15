-- COPIA DE REFERENCIA do que esta registrado em supabase_migrations.schema_migrations (version 20261020183939, name 0041_desempenho_relativo_separa_reencontro).
-- NAO aplicar: o arquivo do repositorio e 0041_desempenho_relativo_separa_reencontro.sql. Ver database/migrations/DIVERGENCIAS.md.

drop view if exists public.v_desempenho_relativo cascade;
create view public.v_desempenho_relativo as
select ss.user_id, ss.id as session_id,
  (ss.occurred_at at time zone 'America/Fortaleza')::date as data,
  date_trunc('week', (ss.occurred_at at time zone 'America/Fortaleza'))::date as semana,
  ss.study_type,
  case when ss.study_type = 'caderno_erros' then 'reencontro' else 'primeira' end as passada,
  ss.discipline_id, ss.question_set_id, ss.exam_id,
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

comment on view public.v_desempenho_relativo is
  'Delta contra os demais usuarios do TEC, por sessao. ATENCAO a coluna passada: em caderno_erros o usuario esta na SEGUNDA passada (questoes que ja errou) e os demais na PRIMEIRA. O delta ali mede efeito de exposicao previa, nao superioridade, e NAO entra nos agregados.';

drop view if exists public.v_desempenho_relativo_semana cascade;
create view public.v_desempenho_relativo_semana as
select user_id, semana, count(*) as sessoes, sum(questions_total) as questoes,
  sum(correct_total) as acertos,
  round(100.0 * sum(correct_total) / sum(questions_total), 2) as acerto_pct,
  round(sum(peer_correct_pct * questions_total) / sum(questions_total), 2) as peer_pct,
  round(100.0 * sum(correct_total) / sum(questions_total)
        - sum(peer_correct_pct * questions_total) / sum(questions_total), 2) as delta_pp
from public.v_desempenho_relativo
where passada = 'primeira'
group by user_id, semana;

comment on view public.v_desempenho_relativo_semana is
  'Delta semanal ponderado por questoes, SOMENTE primeira passada. Caderno de erros fica fora: incluir inflava o delta em +7,4 pp na medicao de 20/10/2026 e pesava 32% do total de questoes.';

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
where r.passada = 'primeira'
group by r.user_id, r.discipline_id, d.name;

grant select on public.v_desempenho_relativo            to authenticated;
grant select on public.v_desempenho_relativo_semana     to authenticated;
grant select on public.v_desempenho_relativo_disciplina to authenticated;
