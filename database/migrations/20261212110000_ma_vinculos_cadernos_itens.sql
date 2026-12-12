-- Maranhao: vincula cadernos ja estudados ao item do edital (um caderno -> um item; ambiguo = item mais proximo)
insert into exam_topic_question_sets (user_id, topic_id, question_set_id)
select 'b0d56062-0a37-48de-ae34-5aa79be0aa2a', t.id, q.id
from (values
 ('Planejamento e Controle de Obras',14),
 ('Fiscalização de Obras Públicas',16),
 ('Eficácia das Decisões do TCU',4),
 ('Natureza Jurídica e Tipos de Funções dos Tribunais de Contas',4),
 ('Abrangência do Controle (art. 70 da CF)',4),
 ('Excel 2016',45),
 ('Word 2016',47),
 ('Conceitos Gerais sobre Webmails',48),
 ('Funções Sintáticas dos Pronomes Relativos',24),
 ('Questões Variadas de Verbo',26),
 ('Profissionais de Auditoria Governamental',9)
) v(caderno, pos)
join question_sets q on q.name = v.caderno
join exam_topics t on t.exam_id='5cec16fa-6125-488b-83ad-3d4fda27366f' and t.position = v.pos
where not exists (select 1 from exam_topic_question_sets x where x.topic_id=t.id and x.question_set_id=q.id);
