-- Mapa do Maranhao: a tabela "Prioridade" so tinha as 50 especificas. Inclui as 30 gerais
-- (peso 1 contra peso 2 das especificas: 0,1111 ponto por questao, em vez de 0,1333) numa linha so.
-- A distribuicao das 30 por materia nao consta do edital; por isso a linha e um bloco unico.
-- Altera apenas a configuracao de exibicao (exam_map_config); nenhum dado de estudo e alterado.
update exam_map_config
set config = jsonb_set(
      jsonb_set(
        config,
        '{prio,rows}',
        (config->'prio'->'rows') || jsonb_build_array(jsonb_build_object(
          'nome', 'Conhecimentos gerais (30 questões: Português, Matemática e RL, Informática, Geografia e História do MA)',
          'q', 30,
          'mult', 0.1111,
          'discs', jsonb_build_array('Língua Portuguesa', 'Informática', 'Matemática', 'Raciocínio Lógico'),
          'fonte', 'painel'
        ))
      ),
      '{prio,nota}',
      to_jsonb('Ganho = questões esperadas × lacuna até 100% × peso da questão na nota final (0,133 ponto por específica; 0,111 por geral, porque as gerais têm peso 1 e as específicas peso 2, ambos em escala 0 a 10 - edital 01/2026, cap. 9). Específicas: 50 questões divididas pela proporção do TEC (auditoria governamental sem TCEs/TCMs, que não são do cargo 33); estimativa minha. Gerais: 30 questões em um bloco só, porque o edital não informa quantas vêm de cada matéria; o acerto usa Português, Informática, Matemática e RL do painel (Geografia e História do MA não têm questões). Acerto usado = nível geral no painel (todas as bancas).'::text)
    ),
    updated_at = now()
where exam_id = '5cec16fa-6125-488b-83ad-3d4fda27366f'
  and jsonb_array_length(config->'prio'->'rows') = 4
  and config->'prio'->'rows'->3->>'nome' = 'Inglês técnico';
