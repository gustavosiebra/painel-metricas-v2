-- Vincula 11 cadernos ja estudados aos itens do edital Maranhao (FCC). Aplicada via apply_migration em 2026-12-25.
insert into exam_topic_question_sets (user_id, topic_id, question_set_id)
select 'b0d56062-0a37-48de-ae34-5aa79be0aa2a'::uuid, t.id, v.qs::uuid
from (values
 ('8b368e79-2db6-4bf2-a337-691439e0d31b',33,'Operações, expressões, potenciação'),
 ('b4dcdc00-e3e6-4135-ade6-c6ad4d10136e',45,'Excel e planilhas (Office e Google Sheets)'),
 ('be08d522-344f-44d5-9425-f9291b9b538e',47,'Word e editores'),
 ('961c15d5-eed9-4ef8-afff-f2f64bc2c20d',49,'Segurança: malware, senhas, firewall, backup'),
 ('bc055364-8a52-474a-9f8d-fb4fa4eb2fd6',54,'Hardware, armazenamento e equipamentos de rede'),
 ('cc0ea58d-f53e-407e-822a-4feb0851f4dc',2,'Riscos, controles internos, COSO, materialidade'),
 ('b9651a1d-2233-43eb-a45e-bad8788d2e77',19,'Alterações contratuais, acréscimos e supressões'),
 ('b2e440f7-987e-4591-8252-8e871d96c855',10,'Orçamento, composição de custos, quantitativos, curva ABC'),
 ('cd08cc1c-ef1e-4284-bbaa-3d76f3ec51f7',7,'Planejamento, metodologia, técnicas e procedimentos'),
 ('3994ff47-db14-4219-a273-12c639181e24',48,'Google Workspace, Drive, Gmail'),
 ('62b9c59a-b85d-4995-ae52-9cf7f724161e',15,'Documentação técnica: editais, contratos, aditivos, projetos, diário')
) as v(qs,pos,nm)
join exam_topics t on t.exam_id='5cec16fa-6125-488b-83ad-3d4fda27366f' and t.position=v.pos and t.name=v.nm
where not exists (select 1 from exam_topic_question_sets l where l.topic_id=t.id and l.question_set_id=v.qs::uuid);
