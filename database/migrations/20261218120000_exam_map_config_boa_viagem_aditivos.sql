-- 18/12/2026: aditivos 01 aos Anexos I, II e III da Prefeitura de Boa Viagem lidos; nenhum altera o Engenheiro Civil.
-- Atualiza o primeiro item de "pend" do mapa de Boa Viagem e os metadados do concurso (datas do Aditivo 01 ao Edital).
update exam_map_config
set config = jsonb_set(config, '{pend,0}', to_jsonb('Aditivos 01 aos Anexos I (13/11), II (11/12) e III (13/11) lidos em 18/12: só mudam Coordenador Pedagógico, Laboratorista - SAAE e Agente Administrativo; o Engenheiro Civil não muda. Falta o Aditivo 02 ao Anexo III (listado na página CETREDE de 07/12): conferir se afeta o cargo.'::text)),
    updated_at = now()
where exam_id = '59ddf38d-0ccb-4bd1-8ec3-42d5dfee9327';

update exams
set metadata = (metadata - 'alerta') || jsonb_build_object(
  'inscricoes','06/11 a 17/12/2026 (Aditivo 01 ao Edital, 07/12/2026)',
  'pagamento_ate','2026-12-18',
  'homologacao','2026-12-28',
  'convocacao','2027-01-14',
  'horario_prova','08h00 as 12h00 (nivel superior)',
  'edital','Edital 001/2026 (atualizado 06/11/2026) + Aditivo 01 ao Edital (07/12/2026)',
  'aditivos_anexos','Aditivos 01 aos Anexos I (13/11), II (11/12) e III (13/11) lidos em 18/12: nao alteram Engenheiro Civil. Aditivo 02 ao Anexo III listado na pagina CETREDE (07/12) nao localizado; conferir')
where id = '59ddf38d-0ccb-4bd1-8ec3-42d5dfee9327';
