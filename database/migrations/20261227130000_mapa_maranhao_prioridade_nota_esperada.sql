-- Mapa do Maranhao: liga o calculo da "nota esperada hoje" abaixo da tabela Prioridade
-- (prio.notaEsperada = true). Altera apenas exam_map_config; nenhum dado de estudo e alterado.
update exam_map_config
set config = jsonb_set(config, '{prio,notaEsperada}', 'true'::jsonb),
    updated_at = now()
where exam_id = '5cec16fa-6125-488b-83ad-3d4fda27366f';
