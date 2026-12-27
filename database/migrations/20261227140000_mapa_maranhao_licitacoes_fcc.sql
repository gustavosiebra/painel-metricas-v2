-- Mapa do Maranhao, tabela "Prioridade": a linha "Licitacoes e contratos (Lei 14.133)" passa a usar o acerto
-- FCC da disciplina Direito Administrativo (50 questoes FCC de banca unica, todas de licitacoes e contratos,
-- conferidas por caderno em 27/12/2026). Altera apenas exam_map_config; nenhum dado de estudo e alterado.
update exam_map_config
set config = jsonb_set(
      config,
      '{prio,rows}',
      (
        select jsonb_agg(
                 case when r->>'nome' like 'Licitações e contratos%'
                      then (r - 'fonte') || '{"discs":["Direito Administrativo"],"fonte":"FCC"}'::jsonb
                      else r end
                 order by ord)
        from jsonb_array_elements(config->'prio'->'rows') with ordinality as t(r, ord)
      )
    ),
    updated_at = now()
where exam_id = '5cec16fa-6125-488b-83ad-3d4fda27366f'
  and exists (select 1 from jsonb_array_elements(config->'prio'->'rows') r where r->>'nome' like 'Licitações e contratos%');
