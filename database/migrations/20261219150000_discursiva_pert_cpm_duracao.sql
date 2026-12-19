-- 19/12/2026: usuario informou duracao da discursiva PERT-CPM: 20 min.
update study_sessions set duration_minutes=20, metadata = jsonb_set(metadata,'{duracao_informada}','true'::jsonb), notes = replace(notes,'Duracao nao informada.','Duracao: 20 min (informada em 19/12).') where study_type='discursiva' and question_set_id='c9ffb93c-efa0-46a7-b229-dfc57cfc3002' and occurred_at::date='2026-12-19';
