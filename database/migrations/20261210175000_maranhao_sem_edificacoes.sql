-- Edital do Maranhão (Anexo V) não lista conteúdo de Edificações (estruturas, materiais, execução técnica): disciplina fora do vínculo e do Mapa.
delete from exam_disciplines where exam_id='5cec16fa-6125-488b-83ad-3d4fda27366f' and discipline_id='34982203-64ae-4486-8ee5-ce125f29993c';
update exam_map_config set config = jsonb_set(
  jsonb_set(config, '{ded,rows}', (select jsonb_agg(r) from jsonb_array_elements(config->'ded'->'rows') r where r->>'disc' is distinct from 'Edificações')),
  '{secoes,0,grupos,1,nivel,discs}', '["PNFL"]'::jsonb), updated_at=now()
where exam_id='5cec16fa-6125-488b-83ad-3d4fda27366f';
