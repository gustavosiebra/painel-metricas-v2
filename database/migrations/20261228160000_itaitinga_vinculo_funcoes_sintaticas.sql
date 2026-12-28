-- Itaitinga/CE 2027: inclui o caderno "Funcoes Sintaticas dos Pronomes Relativos" (LP, com sessoes) no item 9 (pronomes).
-- Aprovado pelo usuario em 2026-12-28. Idempotente.
insert into exam_topic_question_sets (user_id, topic_id, question_set_id)
select 'b0d56062-0a37-48de-ae34-5aa79be0aa2a'::uuid, t.id, qs.id
from exams e
join exam_topics t on t.exam_id=e.id and t.position=9
join disciplines d on d.name='Língua Portuguesa'
join question_sets qs on qs.discipline_id=d.id and qs.name='Funções Sintáticas dos Pronomes Relativos'
where e.name='Prefeitura de Itaitinga 2027'
  and exists (select 1 from study_sessions s where s.question_set_id=qs.id and s.user_id='b0d56062-0a37-48de-ae34-5aa79be0aa2a')
  and not exists (select 1 from exam_topic_question_sets x where x.topic_id=t.id and x.question_set_id=qs.id);
