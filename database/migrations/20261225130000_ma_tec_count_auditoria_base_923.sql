-- Itens 1-9 (auditoria) do Maranhao: tec_count = questoes TEC FCC 2020-2026 do caderno de 923 q (25/12/2026),
-- so itens do edital e norma vigente (inclui limitrofes; exclui 7 revogadas e 22 em quarentena). Aplicada via apply_migration.
update exam_topics set tec_count=v.n
from (values (1,77),(2,65),(3,40),(4,5),(5,2),(6,1),(7,54),(8,12),(9,53)) v(pos,n)
where exam_topics.exam_id='5cec16fa-6125-488b-83ad-3d4fda27366f' and exam_topics.position=v.pos;
update exam_topics set notes = regexp_replace(notes, 'TEC: [^|]*$', 'TEC: ' || coalesce(tec_count::text,'sem dado'))
where exam_id='5cec16fa-6125-488b-83ad-3d4fda27366f' and position between 1 and 9 and notes ~ 'TEC: [^|]*$';
