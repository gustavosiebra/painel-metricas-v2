-- Diagnostico frio CETREDE, caderno A (19 questoes TEC, Engenharia Civil e Auditoria de Obras), 08/12/2026.
-- AUTORIZADO: usuario enviou o resumo do caderno para registro. Gabarito: o do TEC (folhas finais do PDF).
-- question_sets exige discipline_id: usada Edificacoes (dominante); a disciplina real de cada questao esta em questions.tags.
-- error_records NAO preenchido: tipo (T1..T7) e causa sao do usuario.
do $$
declare
  v_user uuid := 'b0d56062-0a37-48de-ae34-5aa79be0aa2a';
  v_exam uuid := '59ddf38d-0ccb-4bd1-8ec3-42d5dfee9327';
  v_board uuid := '55928250-e7c0-4014-8463-39895b8ef3b2';
  v_set uuid; v_sess uuid; v_q uuid; r record; n_ok int:=0; n_tot int:=0;
begin
  if exists (select 1 from public.study_sessions where user_id=v_user and metadata->>'origem_dado'='diag_cetrede_A_2026-12-08') then
    raise notice 'diag CETREDE A: ja existe'; return;
  end if;
  insert into public.question_sets(user_id,discipline_id,exam_id,name,source,status,learning_level,metadata)
  values (v_user,'34982203-64ae-4486-8ee5-ce125f29993c',v_exam,'Diagnostico frio CETREDE A (TEC, Eng. Civil)','TEC Concursos - banco CETREDE, Engenharia Civil e Auditoria de Obras','ativo','novo',
    jsonb_build_object('fonte','TEC','tipo','diagnostico_frio','banca','CETREDE','total_questoes',19,'arquivo','Concursos/2027/2027-01_CETREDE_Boa-Viagem-CE/05_simulados/Diagnostico_CETREDE_A.html',
      'selecao','sorteio aleatorio entre as questoes legiveis por OCR, sem figura, dentro do edital de Boa Viagem (excluidas: transito, saneamento, pericias, sem assunto); ordem embaralhada'))
  returning id into v_set;
  insert into public.study_sessions(user_id,occurred_at,exam_id,discipline_id,question_set_id,study_type,duration_minutes,notes,status,metadata,board_id)
  values (v_user,now(),v_exam,null,v_set,'questao',21.7,
    'Diagnostico frio CETREDE caderno A: 19 questoes TEC, primeira tentativa, sem consulta, ordem aleatoria. Tempo = soma do tempo por questao medido pelo HTML (relogio com pausa). Gabarito do TEC (folhas finais do PDF). Tema/conteudo seguem as disciplinas e conteudos do painel (Curitiba); Instalacoes prediais e Topografia nao tem conteudo equivalente no painel (tag LACUNA).',
    'ativo', jsonb_build_object('origem_dado','diag_cetrede_A_2026-12-08','fonte','TEC','tipo','diagnostico_frio','caderno','CETREDE_A','gabarito','TEC folhas finais','tempo_s',1301),v_board)
  returning id into v_sess;
  for r in select (e->>0)::int n, e->>1 tec, e->>2 resp, e->>3 gab, e->>4 conf, (e->>5)::int sec, e->>6 disc, e->>7 cont, nullif(e->>8,'')::int ano, e->>9 prova
             from jsonb_array_elements($j$[[1, "1920606", "B", "B", "certeza", 73, "LACUNA", "Instalações prediais (sem conteúdo no painel)", 2022, "CETREDE - Eng (UFC)/UFC/Civil/2022"], [2, "2922584", "A", "A", "duvida", 53, "Edificações", "Técnicas e processos construtivos: alvenarias, revestimentos, pisos, esquadrias e demais sistemas", 2024, "CETREDE - Arqt (Pref Caucaia)/Pref Caucaia/2024"], [3, "2922553", "A", "A", "duvida", 50, "Edificações", "Projeto e dimensionamento de estruturas de concreto (pilares, vigas e lajes) conforme NBR 6118", 2024, "CETREDE - Arqt (Pref Caucaia)/Pref Caucaia/2024"], [4, "1920583", "D", "C", "chute", 100, "PNFL", "Elaboração de orçamento: levantamento e quantificação de serviços, composição de custos unitários, custos diretos e indiretos", 2022, "CETREDE - Eng (UFC)/UFC/Civil/2022"], [5, "2922379", "A", "A", "certeza", 39, "LACUNA", "Instalações prediais (sem conteúdo no painel)", 2024, "CETREDE - Ana (Pref Caucaia)/Pref Caucaia/Licenciamento/Urbano/2024"], [6, "1617874", "E", "E", "duvida", 5, "LACUNA", "Instalações prediais (sem conteúdo no painel)", 2019, "CETREDE - Eng (Pref SGDA)/Pref SGDA/Civil/2019"], [7, "2923203", "A", "B", "certeza", 10, "LACUNA", "Instalações prediais (sem conteúdo no painel)", 2024, "CETREDE - Eng (Pref Caucaia)/Pref Caucaia/Civil/2024"], [8, "1136169", "E", "A", "duvida", 63, "Edificações", "Análise e comportamento estrutural: ações e combinações, estados limites e segurança estrutural", 2019, "CETREDE - Eng (Juazeiro N)/Pref Juazeiro do N/Civil/2019"], [9, "2922383", "E", "E", "duvida", 117, "Edificações", "NR-18 - Segurança e Saúde no Trabalho na Indústria da Construção", 2024, "CETREDE - Ana (Pref Caucaia)/Pref Caucaia/Licenciamento/Urbano/2024"], [10, "1945470", "E", "A", "certeza", 187, "PNFL", "Planejamento, gerenciamento, organização, programação e controle de projetos e obras", 2021, "CETREDE - Audint (Pref Icapui)/Pref Icapui/Engenharia/2021"], [11, "2922386", "A", "D", "certeza", 8, "PNFL", "Elaboração de orçamento: levantamento e quantificação de serviços, composição de custos unitários, custos diretos e indiretos", 2024, "CETREDE - Ana (Pref Caucaia)/Pref Caucaia/Licenciamento/Urbano/2024"], [12, "2152496", "C", "B", "duvida", 129, "Edificações", "Análise e comportamento estrutural: ações e combinações, estados limites e segurança estrutural", 2021, "CETREDE - ECiv (Paraipaba)/Pref Paraipaba/2021"], [13, "1945456", "C", "C", "certeza", 5, "Edificações", "Técnicas e processos construtivos: alvenarias, revestimentos, pisos, esquadrias e demais sistemas", 2021, "CETREDE - Audint (Pref Icapui)/Pref Icapui/Engenharia/2021"], [14, "1138824", "C", "C", "certeza", 46, "LACUNA", "Instalações prediais (sem conteúdo no painel)", 2019, "CETREDE - Tecno (Juazeiro N)/Pref Juazeiro do N/Edificagées/2019"], [15, "1136177", "B", "B", "duvida", 150, "Edificações", "Projeto e dimensionamento de estruturas de concreto (pilares, vigas e lajes) conforme NBR 6118", 2019, "CETREDE - Eng (Juazeiro N)/Pref Juazeiro do N/Civil/2019"], [16, "2922552", "E", "E", "duvida", 106, "Edificações", "Projeto e dimensionamento de estruturas de concreto (pilares, vigas e lajes) conforme NBR 6118", 2024, "CETREDE - Arqt (Pref Caucaia)/Pref Caucaia/2024"], [17, "1617798", "B", "B", "certeza", 11, "Edificações", "Técnicas e processos construtivos: alvenarias, revestimentos, pisos, esquadrias e demais sistemas", 2019, "CETREDE - Eng (Pref SGDA)/Pref SGDA/Civil/2019"], [18, "2923195", "D", "D", "certeza", 29, "Obras Rodoviárias", "Fundações superficiais e profundas", 2024, "CETREDE - Eng (Pref Caucaia)/Pref Caucaia/Civil/2024"], [19, "1945460", "E", "E", "duvida", 120, "Obras Rodoviárias", "Fundações superficiais e profundas", 2021, "CETREDE - Audint (Pref Icapui)/Pref Icapui/Engenharia/2021"]]$j$::jsonb) e order by 1 loop
    insert into public.questions(user_id,question_set_id,external_id,board_id,year,tags)
    values (v_user,v_set,'TEC-'||r.tec,v_board,r.ano,
      jsonb_build_object('fonte','TEC','banca','CETREDE','tec_id',r.tec,'prova_origem',r.prova,'disciplina_painel',r.disc,'conteudo_painel',r.cont,
        'caderno','diag_cetrede_A','posicao_caderno',r.n,'gabarito',r.gab,'marcada',r.resp,'tipo_medida','frio'))
    returning id into v_q;
    insert into public.question_attempts(user_id,question_id,session_id,attempted_at,is_correct,contact_type,time_seconds,metadata)
    values (v_user,v_q,v_sess,now(),(r.resp=r.gab),'primeira_tentativa',r.sec,
      jsonb_build_object('marcada',r.resp,'gabarito',r.gab,'confianca',r.conf));
    n_tot:=n_tot+1; if r.resp=r.gab then n_ok:=n_ok+1; end if;
  end loop;
  if n_tot<>19 or n_ok<>13 then raise exception 'esperava 19/13, obtive %/%',n_tot,n_ok; end if;
  insert into public.session_results(user_id,session_id,questions_total,correct_total,wrong_total,new_questions,review_questions,score,score_is_estimate,metadata)
  values (v_user,v_sess,19,13,6,19,0,null,false,jsonb_build_object('origem_dado','diag_cetrede_A_2026-12-08'));
end $$;
