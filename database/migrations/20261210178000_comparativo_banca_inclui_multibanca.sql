-- Comparativo por banca: sessões com várias bancas entram na linha "Multibanca" já existente.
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
nb as (select sid, count(*) as n, min(board_id::text)::uuid as board_id from bancas group by sid),
mb as (select id from exam_boards where name = 'Multibanca' order by created_at limit 1),
alvo as (
  select s.user_id, s.id as sid, case when nb.n = 1 then nb.board_id else (select id from mb) end as board_id
  from sess s join nb on nb.sid = s.id
)
select a.user_id, a.board_id, eb.name::text as banca_nome,
       (sum(sr.questions_total))::integer as questoes_total,
       (sum(sr.correct_total))::integer as acertos_total,
       wilson_lower_bound((sum(sr.correct_total))::integer, (sum(sr.questions_total))::integer) as wilson_pct
from alvo a
join session_results sr on sr.session_id = a.sid
join exam_boards eb on eb.id = a.board_id
group by a.user_id, a.board_id, eb.name;

update exams set exam_date = '2027-01-17' where name ilike '%Boa Viagem%';
