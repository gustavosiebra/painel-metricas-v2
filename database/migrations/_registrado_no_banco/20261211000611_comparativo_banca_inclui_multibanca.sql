-- COPIA DE REFERENCIA do que esta registrado em supabase_migrations.schema_migrations (version 20261211000611, name comparativo_banca_inclui_multibanca).
-- NAO aplicar: o arquivo do repositorio e 20261210178000_comparativo_banca_inclui_multibanca.sql. Ver database/migrations/DIVERGENCIAS.md.

create or replace view public.v_comparativo_banca with (security_invoker = true) as
with sess as (
  select ss.id, ss.user_id, ss.board_id
  from study_sessions ss
  where ss.status = 'ativo' and ss.study_type in ('questao','simulado','prova_oficial','discursiva')
),
bancas as (
  select id as sid, board_id from sess where board_id is not null
  union
  select b.session_id, b.board_id from study_session_boards b join sess on sess.id = b.session_id
),
nb as (select sid, count(*) as n, min(board_id::text)::uuid as board_id from bancas group by sid)
select s.user_id,
       case when nb.n = 1 then nb.board_id end as board_id,
       (case when nb.n = 1 then eb.name else 'Várias bancas (multibanca)' end)::text as banca_nome,
       (sum(sr.questions_total))::integer as questoes_total,
       (sum(sr.correct_total))::integer as acertos_total,
       wilson_lower_bound((sum(sr.correct_total))::integer, (sum(sr.questions_total))::integer) as wilson_pct
from sess s
join nb on nb.sid = s.id
join session_results sr on sr.session_id = s.id
left join exam_boards eb on eb.id = nb.board_id and nb.n = 1
group by s.user_id, case when nb.n = 1 then nb.board_id end, (case when nb.n = 1 then eb.name else 'Várias bancas (multibanca)' end);
