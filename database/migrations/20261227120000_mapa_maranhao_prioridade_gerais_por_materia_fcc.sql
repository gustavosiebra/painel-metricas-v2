-- Mapa do Maranhao, tabela "Prioridade":
-- (1) a linha unica de gerais (migration 20261227110000) vira 5 linhas, uma por materia;
-- (2) questoes esperadas passam a ser numeros inteiros (estimativa, aprovada pelo usuario em 27/12/2026):
--     gerais (30): LP 12, Mat 4, RL 4, Info 5, Geo/Hist MA 5;
--     especificas (50): Auditoria 31, Obras 12, Licitacoes 6, Ingles tecnico 1;
-- (3) Licitacoes perde o percentual fixo (66,4% vinha de todas as bancas) e fica "sem dado" por enquanto;
-- (4) a nota explica que o acerto e so da FCC.
-- O edital nao informa questoes por materia; os numeros sao estimativa (nao ha dado oficial).
-- Altera apenas exam_map_config; nenhum dado de estudo e alterado.
update exam_map_config
set config = jsonb_set(
      jsonb_set(
        config,
        '{prio,rows}',
        (
          select jsonb_agg(
                   case
                     when r->>'nome' like 'Auditoria governamental e controle%' then r || '{"q":31}'::jsonb
                     when r->>'nome' like 'Auditoria de obras%' then r || '{"q":12}'::jsonb
                     when r->>'nome' like 'Licitações e contratos%' then (r - 'pct') || '{"q":6,"fonte":"sem sessões FCC"}'::jsonb
                     when r->>'nome' = 'Inglês técnico' then r || '{"q":1}'::jsonb
                     else r end
                   order by ord)
          from jsonb_array_elements(config->'prio'->'rows') with ordinality as t(r, ord)
          where r->>'nome' not like 'Conhecimentos gerais%'
        ) || jsonb_build_array(
          jsonb_build_object('nome','Língua Portuguesa (geral)','q',12,'mult',0.1111,'discs',jsonb_build_array('Língua Portuguesa'),'fonte','FCC'),
          jsonb_build_object('nome','Matemática (geral)','q',4,'mult',0.1111,'discs',jsonb_build_array('Matemática'),'fonte','FCC'),
          jsonb_build_object('nome','Raciocínio lógico (geral)','q',4,'mult',0.1111,'discs',jsonb_build_array('Raciocínio Lógico'),'fonte','FCC'),
          jsonb_build_object('nome','Informática (geral)','q',5,'mult',0.1111,'discs',jsonb_build_array('Informática'),'fonte','FCC'),
          jsonb_build_object('nome','Geografia e História do Maranhão (geral)','q',5,'mult',0.1111)
        )
      ),
      '{prio,nota}',
      to_jsonb('Ganho = questões esperadas × lacuna até 100% × peso da questão na nota final (0,133 ponto por específica; 0,111 por geral, porque as gerais têm peso 1 e as específicas peso 2, ambos em escala 0 a 10 - edital 01/2026, cap. 9). Acerto usado = só questões da FCC em sessões de banca única (as mesmas da coluna "só neste concurso"); sem sessões FCC a linha fica sem dado. O edital informa só o total (30 gerais e 50 específicas); as questões por matéria são estimativa minha, sem dado oficial: gerais = Português 12 (faixa 10 a 15), Matemática 4, RL 4, Informática 5, Geografia e História do MA 5; específicas = Auditoria 31, Obras 12, Licitações 6, Inglês técnico 1 (aparece uma vez no edital e uma vez em 712 questões FCC no TEC; pode valer 0). Amostras FCC pequenas (RL: 10 questões) oscilam muito.'::text)
    ),
    updated_at = now()
where exam_id = '5cec16fa-6125-488b-83ad-3d4fda27366f'
  and jsonb_array_length(config->'prio'->'rows') = 5
  and config->'prio'->'rows'->4->>'nome' like 'Conhecimentos gerais%';
