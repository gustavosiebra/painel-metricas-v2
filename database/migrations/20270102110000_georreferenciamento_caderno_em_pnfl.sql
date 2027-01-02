-- 02/01/2027: corrige a migration 20270102100000.
-- O pedido era um CADERNO dentro da disciplina PNFL, nao uma disciplina nova. Remove a disciplina criada por engano
-- (so se nao tiver nenhuma referencia) e cria o caderno "Georreferenciamento" em PNFL, sem concurso, edital ou Mapa.
-- A troca de disciplina (ex.: topografia propria) pode ser feita depois; nada aqui impede.
delete from disciplines d
where d.name = 'Topografia e Georreferenciamento'
  and not exists (select 1 from study_sessions s where s.discipline_id = d.id)
  and not exists (select 1 from question_sets q where q.discipline_id = d.id)
  and not exists (select 1 from exam_topics t where t.discipline_id = d.id)
  and not exists (select 1 from exam_disciplines e where e.discipline_id = d.id);

insert into question_sets (user_id, discipline_id, name, status, learning_level, metadata)
select 'b0d56062-0a37-48de-ae34-5aa79be0aa2a', d.id, 'Georreferenciamento', 'ativo', 'novo',
       '{"criado_em":"2027-01-02","observacao":"estudo de georreferenciamento e sensoriamento remoto; sem exam_id de proposito, serve a qualquer concurso"}'::jsonb
from (select id from disciplines where name = 'PNFL' limit 1) d
where not exists (
  select 1 from question_sets q
  where q.discipline_id = d.id and q.name = 'Georreferenciamento'
    and q.user_id = 'b0d56062-0a37-48de-ae34-5aa79be0aa2a');
