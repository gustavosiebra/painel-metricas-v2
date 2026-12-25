-- Incidencia TEC FCC 2020-2026 (arvore de 11/12/2026, 6.021 q) para os itens novos de Portugues (pos 60-65). Aplicada via apply_migration.
-- 60 Ortografia 8 | 61 Morfossintaxe 157 (sintaxe sem oracoes, classes sem verbo/conjuncao/pronome/artigo-subst-adj, Se, Que) |
-- 62 Formacao de palavras 31 | 63 Sinonimia/semantica 137 | 64 Pronomes 62 (39+3+13+7) | 65 Flexao nominal 12 | 66 sem dado.
update exam_topics set tec_count=v.n, notes=regexp_replace(notes,'TEC: [^|]*$','TEC: '||v.n::text)
from (values (60,8),(61,157),(62,31),(63,137),(64,62),(65,12)) v(pos,n)
where exam_topics.exam_id='5cec16fa-6125-488b-83ad-3d4fda27366f' and exam_topics.position=v.pos;
-- exam_map_config: n dos itens 60-65 igual aos valores acima (jsonb_set no grupo Lingua Portuguesa).
