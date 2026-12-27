-- Mapa do Maranhao: na tabela "Acertos por disciplina", Auditoria Governamental e Controle Externo
-- aparecem numa linha so ("Auditoria e Controle"). Altera apenas a configuracao de exibicao
-- (exam_map_config); nenhuma sessao, caderno, questao ou disciplina e alterada.
update exam_map_config
set config = jsonb_set(
      jsonb_set(config, '{ded,rows,0,grupo}', '"Auditoria e Controle"'),
      '{ded,rows,1,grupo}', '"Auditoria e Controle"'),
    updated_at = now()
where exam_id = '5cec16fa-6125-488b-83ad-3d4fda27366f'
  and config->'ded'->'rows'->0->>'disc' = 'Auditoria Governamental'
  and config->'ded'->'rows'->1->>'disc' = 'Controle Externo';
