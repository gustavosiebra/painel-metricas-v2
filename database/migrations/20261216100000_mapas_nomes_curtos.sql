-- Mapas (MA, BV, CT): nomes de colunas, titulos de secao e cards mais curtos e diretos.
-- Textos longos (fontes, metodos) continuam em cfg.sub / ded.nota / prio.nota / secoes[].nota / top.nota /
-- fora.box / horas.box e agora aparecem no bloco recolhivel "Fontes e observacoes" (mapaPage.js).
do $$
begin
  -- Maranhao (FCC)
  update exam_map_config set config =
    jsonb_set(jsonb_set(jsonb_set(jsonb_set(jsonb_set(jsonb_set(jsonb_set(jsonb_set(jsonb_set(config,
      '{ded,bancaCol}', '"Só FCC"'),
      '{prio,col1}', '"Bloco"'),
      '{prio,unit}', '"Ganho (nota 0 a 10)"'),
      '{secoes,0,title}', '"Edital — específicas (50 q, peso 2)"'),
      '{secoes,0,col3}', '"Cai na FCC (de 280 q)"'),
      '{secoes,1,title}', '"Edital — gerais (30 q, peso 1)"'),
      '{secoes,1,col3}', '"Cai na FCC (de 2.976 q)"'),
      '{cards,0}', '{"k":"Questões da FCC","d":"só sessões da FCC, sem multibanca","cls":"a","live":"banca"}'::jsonb),
      '{cards,1,d}', '"4 h · 30 gerais (peso 1) + 50 específicas (peso 2)"')
  where exam_id = '5cec16fa-6125-488b-83ad-3d4fda27366f';

  -- Boa Viagem (CETREDE)
  update exam_map_config set config =
    jsonb_set(jsonb_set(jsonb_set(jsonb_set(jsonb_set(jsonb_set(jsonb_set(jsonb_set(jsonb_set(config,
      '{ded,bancaCol}', '"Só CETREDE"'),
      '{prio,col1}', '"Grupo"'),
      '{prio,unit}', '"Ganho (de 100)"'),
      '{secoes,0,title}', '"Edital — específicas (P2: 20 q, 3,75 pts cada)"'),
      '{secoes,0,col3}', '"Cai na CETREDE (de 309 q)"'),
      '{secoes,1,title}', '"Edital — gerais (P1: 40 q, 0,625 pt cada)"'),
      '{secoes,1,col3}', '"Cai na CETREDE (LP 1.044 · Mat 844)"'),
      '{cards,0}', '{"k":"Questões da CETREDE","d":"só sessões da CETREDE, sem multibanca","cls":"a","live":"banca"}'::jsonb),
      '{cards,1,d}', '"08h às 12h · local sai em 14/01 · elimina: P1 abaixo de 20 acertos ou P2 abaixo de 10"')
  where exam_id = '59ddf38d-0ccb-4bd1-8ec3-42d5dfee9327';

  -- Contagem (IBGP)
  update exam_map_config set config =
    jsonb_set(jsonb_set(jsonb_set(jsonb_set(jsonb_set(jsonb_set(jsonb_set(jsonb_set(jsonb_set(jsonb_set(jsonb_set(jsonb_set(jsonb_set(config,
      '{ded,bancaCol}', '"Só IBGP"'),
      '{prio,col1}', '"Bloco"'),
      '{prio,unit}', '"Ganho (de 100)"'),
      '{secoes,0,title}', '"Edital — específicas (20 q, peso 3)"'),
      '{secoes,0,col3}', '"Cai no IBGP (de 58 q reais)"'),
      '{secoes,1,title}', '"Edital — Língua Portuguesa (10 q, peso 2)"'),
      '{secoes,1,col3}', '"Cai no IBGP (de 463 q)"'),
      '{secoes,2,title}', '"Edital — Raciocínio Lógico-Matemático (5 q, peso 2)"'),
      '{secoes,2,col3}', '"Cai no IBGP (de 172 q)"'),
      '{secoes,3,title}', '"Edital — Município (10 q, peso 1)"'),
      '{secoes,3,col3}', '"Sem questões no TEC"'),
      '{cards,0}', '{"k":"Questões do IBGP","d":"só sessões do IBGP, sem multibanca","cls":"a","live":"banca"}'::jsonb),
      '{cards,1,d}', '"20 específicas × 3 pts = 60 · discursiva 30 · títulos até 6,5 · elimina: menos de 60 pts ou zerar um conteúdo"')
  where exam_id = 'f0f05c48-d51d-4e05-9b64-6354d767fe7b';
end $$;
