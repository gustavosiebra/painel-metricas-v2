-- exam_topics: colunas estruturadas para o Mapa ao vivo (antes só existiam dentro de notes).
alter table exam_topics add column if not exists grupo text, add column if not exists tec_count integer;
update exam_topics set
  grupo = split_part(notes, ' | ', 1),
  tec_count = case when notes ~ 'TEC: [0-9]+$' then substring(notes from 'TEC: ([0-9]+)$')::int else null end
where exam_id in ('59ddf38d-0ccb-4bd1-8ec3-42d5dfee9327','5cec16fa-6125-488b-83ad-3d4fda27366f');
comment on column exam_topics.grupo is 'Bloco/grupo do edital ao qual o tópico pertence (ex.: MA esp. Auditoria de obras)';
comment on column exam_topics.tec_count is 'Questões do TEC (histórico da banca) classificadas neste tópico; null = sem dado';
