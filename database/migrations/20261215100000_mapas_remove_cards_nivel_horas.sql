-- Mapas (MA, BV, CT): cards "Meu nivel" e "Horas de estudo" saem; o bloco "Onde estou / Como estou"
-- (calculado em mapaPage.js) passa a mostrar cobertura, nivel e horas por bloco (gerais x especificas).
update exam_map_config
set config = jsonb_set(config, '{cards}',
  coalesce((select jsonb_agg(c order by o) from jsonb_array_elements(config->'cards') with ordinality as t(c, o)
            where coalesce(c->>'live','') not in ('nivel','horas')), '[]'::jsonb))
where exam_id in ('5cec16fa-6125-488b-83ad-3d4fda27366f','59ddf38d-0ccb-4bd1-8ec3-42d5dfee9327','f0f05c48-d51d-4e05-9b64-6354d767fe7b');
