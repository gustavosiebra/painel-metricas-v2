-- Mapa Maranhao: cada item do edital passa a carregar "pos" (exam_topics.position), usado para o nivel por item
-- (sessoes de questoes cujo caderno esta em exam_topic_question_sets). Itens "Sem classificacao"/"Questoes mescladas" ficam sem pos.
do $$
declare ex constant uuid := '5cec16fa-6125-488b-83ad-3d4fda27366f'; c jsonb; s int; g int; i int; n int := 0; it jsonb;
begin
  select config into c from exam_map_config where exam_id = ex;
  for s in 0 .. jsonb_array_length(c->'secoes') - 1 loop
    for g in 0 .. jsonb_array_length(c->'secoes'->s->'grupos') - 1 loop
      for i in 0 .. jsonb_array_length(c->'secoes'->s->'grupos'->g->'itens') - 1 loop
        it := c->'secoes'->s->'grupos'->g->'itens'->i;
        if (it->>'a') like 'Sem classificação%' or (it->>'a') like 'Questões mescladas%' then continue; end if;
        n := n + 1;
        c := jsonb_set(c, array['secoes', s::text, 'grupos', g::text, 'itens', i::text, 'pos'], to_jsonb(n));
      end loop;
    end loop;
  end loop;
  update exam_map_config set config = c where exam_id = ex;
end $$;
