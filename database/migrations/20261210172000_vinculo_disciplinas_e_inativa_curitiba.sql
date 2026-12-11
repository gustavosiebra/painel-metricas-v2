-- Vínculo de disciplinas com peso aos concursos atuais (critério do usuário: específicas = alto, gerais = baixo)
-- e inativação de Curitiba (prova realizada em 06/12/2026). Aplicada via MCP em 10/12/2026.
-- Maranhão: alto = Auditoria Governamental, Controle Externo, PNFL, Edificações, Direito Administrativo; baixo = LP, Matemática, RL, Informática.
-- Boa Viagem: alto = Edificações, PNFL (P2); baixo = LP, Matemática (P1).
delete from exam_disciplines where exam_id in ('5cec16fa-6125-488b-83ad-3d4fda27366f','59ddf38d-0ccb-4bd1-8ec3-42d5dfee9327');
insert into exam_disciplines (user_id, exam_id, discipline_id, weight)
select 'b0d56062-0a37-48de-ae34-5aa79be0aa2a'::uuid, v.exam_id::uuid, v.disc::uuid, v.peso::weight_level
from (values
 ('5cec16fa-6125-488b-83ad-3d4fda27366f','04324d90-d6fc-4af7-9321-efcf131280f7','alto'),
 ('5cec16fa-6125-488b-83ad-3d4fda27366f','2df74dc0-79e7-41c3-a7ca-7e62d7d7d530','alto'),
 ('5cec16fa-6125-488b-83ad-3d4fda27366f','0b88ae96-52c2-44e5-aadf-e6bd54d7091f','alto'),
 ('5cec16fa-6125-488b-83ad-3d4fda27366f','34982203-64ae-4486-8ee5-ce125f29993c','alto'),
 ('5cec16fa-6125-488b-83ad-3d4fda27366f','da477c41-15d7-42e6-977b-03523dee40f8','alto'),
 ('5cec16fa-6125-488b-83ad-3d4fda27366f','5ad4e965-0224-4d28-b7da-9612e65eeb72','baixo'),
 ('5cec16fa-6125-488b-83ad-3d4fda27366f','e462da4b-5209-4fd7-b26f-6faf3eae21a4','baixo'),
 ('5cec16fa-6125-488b-83ad-3d4fda27366f','e1302117-01d9-4891-b2da-60dbb91eddb3','baixo'),
 ('5cec16fa-6125-488b-83ad-3d4fda27366f','f0a1f7cb-1ad0-4b72-9628-ef43caba1dab','baixo'),
 ('59ddf38d-0ccb-4bd1-8ec3-42d5dfee9327','34982203-64ae-4486-8ee5-ce125f29993c','alto'),
 ('59ddf38d-0ccb-4bd1-8ec3-42d5dfee9327','0b88ae96-52c2-44e5-aadf-e6bd54d7091f','alto'),
 ('59ddf38d-0ccb-4bd1-8ec3-42d5dfee9327','5ad4e965-0224-4d28-b7da-9612e65eeb72','baixo'),
 ('59ddf38d-0ccb-4bd1-8ec3-42d5dfee9327','e462da4b-5209-4fd7-b26f-6faf3eae21a4','baixo')
) as v(exam_id, disc, peso);
update exams set status='inativo' where id='8dfb6aba-99fa-4513-8e23-1fb3d60fe68d';
