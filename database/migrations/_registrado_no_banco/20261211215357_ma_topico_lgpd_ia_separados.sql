-- COPIA DE REFERENCIA do que esta registrado em supabase_migrations.schema_migrations (version 20261211215357, name ma_topico_lgpd_ia_separados).
-- NAO aplicar: o arquivo do repositorio e 20261211200000_ma_topico_lgpd_ia_separados.sql. Ver database/migrations/DIVERGENCIAS.md.

do $$
declare ex constant uuid := '5cec16fa-6125-488b-83ad-3d4fda27366f'; c jsonb; base exam_topics%rowtype;
begin
  for i in reverse 58..53 loop
    update exam_topics set position = i + 1 where exam_id = ex and position = i;
  end loop;
  select * into base from exam_topics where exam_id = ex and position = 52;
  update exam_topics set name = 'LGPD e governo digital', tec_count = 118 where exam_id = ex and position = 52;
  insert into exam_topics (user_id, exam_id, discipline_id, parent_id, position, name, expected_questions, notes, grupo, tec_count)
  values (base.user_id, ex, base.discipline_id, null, 53, 'Inteligência artificial (conceitos, IA generativa)', null, 'MA ger. Informática | TEC: 72', base.grupo, 72);
  update exam_topics set notes = regexp_replace(notes, 'TEC: [^|]*$', 'TEC: ' || coalesce(tec_count::text, 'sem dado'))
   where exam_id = ex and notes ~ 'TEC: [^|]*$';
  select config into c from exam_map_config where exam_id = ex;
  c := jsonb_set(c, '{secoes,1,grupos,3,itens}',
        ((c #> '{secoes,1,grupos,3,itens}') - 7)
        || jsonb_build_array(
             jsonb_build_object('a','LGPD e governo digital','n',118,'it','Inf','lvl',null),
             jsonb_build_object('a','Inteligência artificial (conceitos, IA generativa)','n',72,'it','Inf','lvl',null)));
  c := jsonb_set(c, '{secoes,1,den}', '2976');
  c := jsonb_set(c, '{top,dir,rows}', $j$[["Interpretação de textos (LP)",770],["Coesão e conectivos (LP)",259],["Reescrita de frases (LP)",228],["Figuras de linguagem (LP)",141],["LGPD e governo digital (Info)",118],["Tempos e modos verbais (LP)",111],["Concordância (LP)",110],["Estatística: posição e dispersão (Mat)",109],["Pontuação (LP)",103],["Vozes do verbo (LP)",89]]$j$::jsonb);
  c := jsonb_set(c, '{top,nota}', to_jsonb('Estatística (posição e dispersão), LGPD e IA entram pelos itens literais do edital. A contagem de IA (72) é majoritariamente machine learning técnico; pode superestimar o que a prova cobra.'::text));
  c := jsonb_set(c, '{fora,single}', ((c #> '{fora,single}') ||
        $j$[{"a":"Ética no serviço público: códigos de conduta (judiciário, estaduais, municipais, Decreto 1.171)","n":73},
            {"a":"Legislação profissional de Engenharia (CONFEA/CREA, ART, código de ética)","n":8}]$j$::jsonb));
  update exam_map_config set config = c where exam_id = ex;
end $$;
