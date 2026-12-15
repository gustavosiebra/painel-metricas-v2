-- COPIA DE REFERENCIA do que esta registrado em supabase_migrations.schema_migrations (version 20261212210216, name mapas_padrao_maranhao).
-- NAO aplicar: o arquivo do repositorio e 20261212140000_mapas_padrao_maranhao.sql. Ver database/migrations/DIVERGENCIAS.md.

do $$
declare ex uuid; c jsonb; s int; g int; i int; it jsonb; t int; ids uuid[] := array['59ddf38d-0ccb-4bd1-8ec3-42d5dfee9327','f0f05c48-d51d-4e05-9b64-6354d767fe7b']::uuid[];
begin
  foreach ex in array ids loop
    select config into c from exam_map_config where exam_id = ex;
    for s in 0 .. jsonb_array_length(c->'secoes') - 1 loop
      for g in 0 .. jsonb_array_length(c->'secoes'->s->'grupos') - 1 loop
        for i in 0 .. jsonb_array_length(c->'secoes'->s->'grupos'->g->'itens') - 1 loop
          it := c->'secoes'->s->'grupos'->g->'itens'->i;
          select position into t from exam_topics where exam_id = ex and name = it->>'a' limit 1;
          if t is not null then
            c := jsonb_set(c, array['secoes', s::text, 'grupos', g::text, 'itens', i::text, 'pos'], to_jsonb(t));
          end if;
        end loop;
      end loop;
    end loop;
    update exam_map_config set config = c where exam_id = ex;
  end loop;

  update exam_map_config set config = jsonb_set(jsonb_set(jsonb_set(config,
      '{cards,1}', '{"k":"Horas de estudo","cls":"","live":"horas"}'::jsonb),
      '{cards,2}', '{"d":"banca única; multibanca não entra","k":"CETREDE no painel","cls":"a","live":"banca"}'::jsonb),
      '{cards,3,d}', to_jsonb('08h às 12h · local sai em 14/01 · elimina: P1 (40 q) menos de 20 acertos; P2 (20 q) menos de 10'::text))
   where exam_id = '59ddf38d-0ccb-4bd1-8ec3-42d5dfee9327';
  update exam_map_config set config = jsonb_set(jsonb_set(config,
      '{cards,2}', '{"d":"banca única; multibanca não entra","k":"IBGP no painel","cls":"a","live":"banca"}'::jsonb),
      '{cards,3,d}', to_jsonb('específicas 20 q × 3 pts = 60 de 100 · discursiva 30 pts · títulos até 6,5 · elimina: menos de 60 pontos ou zerar um conteúdo (RL tem só 5 q)'::text))
   where exam_id = 'f0f05c48-d51d-4e05-9b64-6354d767fe7b';
end $$;
