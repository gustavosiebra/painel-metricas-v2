-- 02/01/2027: disciplina "Topografia e Georreferenciamento" (sem vinculo com concurso, edital, Mapa ou caderno).
-- Uso: registrar estudo de topografia, georreferenciamento, geoprocessamento e sensoriamento remoto em qualquer concurso.
-- Mesmo padrao de "Auditoria Interna": linha global (user_id nulo), status ativo; so cria se ainda nao existir.
insert into disciplines (name, status, metadata)
select 'Topografia e Georreferenciamento', 'ativo', '{}'::jsonb
where not exists (select 1 from disciplines where name = 'Topografia e Georreferenciamento');
