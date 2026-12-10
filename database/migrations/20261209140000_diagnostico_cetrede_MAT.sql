-- Diagnostico frio CETREDE Matematica (20 questoes TEC), 09/12/2026.
-- AUTORIZADO: usuario enviou o resumo do caderno para registro. Gabarito: o do TEC (folhas finais do PDF).
-- Disciplina do painel: Matematica (sem exam_topics: conteudo registrado como LACUNA em questions.tags).
-- error_records NAO preenchido: tipo (T1..T7) e causa sao do usuario.
do $$
declare
  v_user uuid := 'b0d56062-0a37-48de-ae34-5aa79be0aa2a';
  v_exam uuid := '59ddf38d-0ccb-4bd1-8ec3-42d5dfee9327';
  v_board uuid := '55928250-e7c0-4014-8463-39895b8ef3b2';
  v_disc uuid := 'e462da4b-5209-4fd7-b26f-6faf3eae21a4';
  v_set uuid; v_sess uuid; v_q uuid; r record; n_ok int:=0; n_tot int:=0;
begin
  if exists (select 1 from public.study_sessions where user_id=v_user and metadata->>'origem_dado'='diag_cetrede_MAT_2026-12-09') then
    raise notice 'diag CETREDE MAT: ja existe'; return;
  end if;
  insert into public.question_sets(user_id,discipline_id,exam_id,name,source,status,learning_level,metadata)
  values (v_user,v_disc,v_exam,'Diagnostico frio CETREDE Matematica (TEC)','TEC Concursos - banco CETREDE, Matematica','ativo','novo',
    jsonb_build_object('fonte','TEC','tipo','diagnostico_frio','banca','CETREDE','total_questoes',20,'arquivo','Concursos/2027/2027-01_CETREDE_Boa-Viagem-CE/05_simulados/Diagnostico_CETREDE_MAT.html',
      'selecao','questoes legiveis dentro dos topicos do edital de Boa Viagem, proporcional a incidencia no banco TEC; ordem embaralhada; enunciado recortado do PDF'))
  returning id into v_set;
  insert into public.study_sessions(user_id,occurred_at,exam_id,discipline_id,question_set_id,study_type,duration_minutes,notes,status,metadata,board_id)
  values (v_user,now(),v_exam,v_disc,v_set,'questao',93.2,
    'Diagnostico frio CETREDE Matematica: 20 questoes TEC, primeira tentativa, sem consulta, ordem aleatoria. Tempo = soma do tempo por questao medido pelo HTML (relogio com pausa); o HTML reportou 94 min. Gabarito do TEC. Matematica nao tem conteudos no painel (tag LACUNA). Certeza nao marcada em 5 questoes (nao_marcada).',
    'ativo', jsonb_build_object('origem_dado','diag_cetrede_MAT_2026-12-09','fonte','TEC','tipo','diagnostico_frio','caderno','CETREDE_MAT','gabarito','TEC folhas finais','tempo_s',5591),v_board)
  returning id into v_sess;
  for r in select (e->>0)::int n, e->>1 tec, e->>2 resp, e->>3 gab, e->>4 conf, (e->>5)::int sec, e->>6 disc, e->>7 cont, nullif(e->>8,'')::int ano, e->>9 prova
             from jsonb_array_elements($j$[[1, "2918757", "B", "B", "certeza", 814, "Matemática", "LACUNA: Matemática: equações de 1º e 2º grau", 2024, "CETREDE - Proc (Pref Caucaia)/Pref Caucaia/2024"], [2, "3967651", "C", "D", "duvida", 727, "Matemática", "LACUNA: Matemática: equações de 1º e 2º grau", 2026, "CETREDE - PEB (Pref Maracanau)/Pref Maracanau/Matematica/2026"], [3, "3965255", "D", "A", "nao_marcada", 906, "Matemática", "LACUNA: Matemática: conjuntos", 2026, "CETREDE - PEB (Pref Maracanau)/Pref Maracanau/Alfabetizador/2026"], [4, "2410490", "D", "D", "duvida", 279, "Matemática", "LACUNA: Matemática: equações de 1º e 2º grau", 2023, "CETREDE - Prof (Pref Caucaia)/Pref Caucaia/Matematica/2023"], [5, "3836100", "A", "D", "duvida", 527, "Matemática", "LACUNA: Matemática: geometria plana", 2026, "CETREDE - Prof (Pref Caridade)/Pref Caridade/Educacdo Basica/Matematica/2026"], [6, "2622518", "B", "B", "certeza", 345, "Matemática", "LACUNA: Matemática: porcentagem", 2023, "CETREDE - Prof (Pref Guaitiba)/Pref Guaiiba/Educacao Infantil/2023"], [7, "3414498", "B", "B", "nao_marcada", 56, "Matemática", "LACUNA: Matemática: geometria plana", 2025, "CETREDE - AAmb (Pref Sao Benedito)/Pref Sdo Benedito/2025"], [8, "3836103", "A", "C", "certeza", 181, "Matemática", "LACUNA: Matemática: geometria espacial", 2026, "CETREDE - Prof (Pref Caridade)/Pref Caridade/Educacao Basica/Matematica/2026"], [9, "2922198", "D", "D", "certeza", 9, "Matemática", "LACUNA: Matemática: regra de três, razão e proporção", 2024, "CETREDE - Ana (Pref Caucaia)/Pref Caucaia/Licenciamento/Ambiental/2024"], [10, "3965257", "C", "C", "nao_marcada", 2, "Matemática", "LACUNA: Matemática: MMC/MDC", 2026, "CETREDE - PEB (Pref Maracanat)/Pref Maracanati/Alfabetizador/2026"], [11, "3418122", "B", "B", "nao_marcada", 81, "Matemática", "LACUNA: Matemática: funções", 2025, "CETREDE - Peda (Pref Sao Benedito)/Pref Sao Benedito/2025"], [12, "2408660", "D", "D", "certeza", 69, "Matemática", "LACUNA: Matemática: frações e dízimas", 2023, "CETREDE - Prof (Pref Caucaia)/Pref Caucaia/Artes/2023"], [13, "3834529", "D", "D", "certeza", 82, "Matemática", "LACUNA: Matemática: geometria plana", 2026, "CETREDE - ASAE (Pref Caridade)/Pref Caridade/2026"], [14, "3420304", "C", "C", "certeza", 420, "Matemática", "LACUNA: Matemática: porcentagem", 2025, "CETREDE - Prof (Pref Sao Benedito)/Pref Sao Benedito/Educacgdo Basica/Matematica/2025"], [15, "2926533", "D", "D", "certeza", 304, "Matemática", "LACUNA: Matemática: operações e expressões", 2024, "CETREDE - Prof (Pref Caucaia)/Pref Caucaia/Matematica/Campo/2024"], [16, "3834525", "E", "E", "certeza", 326, "Matemática", "LACUNA: Matemática: regra de três, razão e proporção", 2026, "CETREDE - ASAE (Pref Caridade)/Pref Caridade/2026"], [17, "2918759", "A", "A", "certeza", 100, "Matemática", "LACUNA: Matemática: unidades de medida", 2024, "CETREDE - Proc (Pref Caucaia)/Pref Caucaia/2024"], [18, "3414503", "C", "C", "nao_marcada", 179, "Matemática", "LACUNA: Matemática: porcentagem", 2025, "CETREDE - AAmb (Pref Sao Benedito)/Pref Sdo Benedito/2025"], [19, "2629894", "A", "C", "certeza", 87, "Matemática", "LACUNA: Matemática: equações de 1º e 2º grau", 2023, "CETREDE - Prof (Pref Icapu/)/Pref Icapui/Matematica/2023"], [20, "2408264", "E", "E", "certeza", 97, "Matemática", "LACUNA: Matemática: regra de três, razão e proporção", 2023, "CETREDE - ASoc (Pref Caucaia)/Pref Caucaia/2023"]]$j$::jsonb) e order by 1 loop
    insert into public.questions(user_id,question_set_id,external_id,board_id,year,tags)
    values (v_user,v_set,'TEC-'||r.tec,v_board,r.ano,
      jsonb_build_object('fonte','TEC','banca','CETREDE','tec_id',r.tec,'prova_origem',r.prova,'disciplina_painel',r.disc,'conteudo_painel',r.cont,
        'caderno','diag_cetrede_MAT','posicao_caderno',r.n,'gabarito',r.gab,'marcada',r.resp,'tipo_medida','frio'))
    returning id into v_q;
    insert into public.question_attempts(user_id,question_id,session_id,attempted_at,is_correct,contact_type,time_seconds,metadata)
    values (v_user,v_q,v_sess,now(),(r.resp=r.gab),'primeira_tentativa',r.sec,
      jsonb_build_object('marcada',r.resp,'gabarito',r.gab,'confianca',r.conf));
    n_tot:=n_tot+1; if r.resp=r.gab then n_ok:=n_ok+1; end if;
  end loop;
  if n_tot<>20 or n_ok<>15 then raise exception 'esperava 20/15, obtive %/%',n_tot,n_ok; end if;
  insert into public.session_results(user_id,session_id,questions_total,correct_total,wrong_total,new_questions,review_questions,score,score_is_estimate,metadata)
  values (v_user,v_sess,20,15,5,20,0,null,false,jsonb_build_object('origem_dado','diag_cetrede_MAT_2026-12-09'));
end $$;
