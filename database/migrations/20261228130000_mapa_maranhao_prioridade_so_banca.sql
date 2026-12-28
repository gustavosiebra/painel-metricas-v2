-- Mapa do Maranhao: liga prio.soBanca. A tabela Prioridade passa a usar so o acerto da banca (FCC) apenas quando
-- esta opcao esta ligada; sem ela o Mapa usa o nivel geral do painel (todas as bancas), como antes de 27/12/2026.
-- Altera apenas exam_map_config.
update exam_map_config
set config = jsonb_set(config, '{prio,soBanca}', 'true'::jsonb), updated_at = now()
where exam_id = '5cec16fa-6125-488b-83ad-3d4fda27366f';
