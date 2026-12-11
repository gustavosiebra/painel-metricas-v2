-- Maranhao: separa "IA generativa, LGPD, governo digital" em dois topicos proprios (LGPD+governo digital / IA).
-- Posicoes 53-58 (Geografia/Historia MA) passam para 54-59. Contagens: TEC FCC 2020-2026 (arquivo de 11/12/2026, 6.247 q).
do $$
declare ex constant uuid := '5cec16fa-6125-488b-83ad-3d4fda27366f'; c jsonb; base exam_topics%rowtype;
begin
  -- libera a posicao 53 deslocando 53..58 -> 54..59 (ordem decrescente)
  for i in reverse 58..53 loop
    update exam_topics set position = i + 1 where exam_id = ex and position = i;
  end loop;

  select * into base from exam_topics where exam_id = ex and position = 52;

  update exam_topics set name = 'LGPD e governo digital', tec_count = 118
   where exam_id = ex and position = 52;

  insert into exam_topics (user_id, exam_id, discipline_id, parent_id, position, name, expected_questions, notes, grupo, tec_count)
  values (base.user_id, ex, base.discipline_id, null, 53, 'Inteligência artificial (conceitos, IA generativa)', null,
          'MA ger. Informática | TEC: 72', base.grupo, 72);

  -- notas com a contagem atual do TEC
  update exam_topics set notes = regexp_replace(notes, 'TEC: [^|]*$', 'TEC: ' || coalesce(tec_count::text, 'sem dado'))
   where exam_id = ex and notes ~ 'TEC: [^|]*$';

  -- Mapa: troca o item unico por dois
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
