-- 0138 - Sensei 02: ranking atualizado para 8 participantes (25/11/2026)
--
-- AUTORIZADO pelo usuario em 25/11/2026: "atualizando o resultado do simulado 2 do sensei"
-- (3 telas do Planeja).
-- RANKING: 6o de 8 (antes 3o de 4), media da turma 31,6 (antes 30,5). Entraram:
--   PPHH 34/6 em 9 min; Canditato Anonimo 34/6 em 30 min; Godzilla Concurseiro 34/6 em 35 min;
--   Tiago Costa 29/11 em 2 min. O usuario (30 acertos, 57 min) fica abaixo de 3 empatados em 34 e de 2 com 33 e 31.
-- RESSALVA: 40 questoes em 2 min e em 9 min nao e leitura; o ranking tem participantes
--   que provavelmente nao fizeram a prova nas condicoes reais. Nao uso a turma como referencia absoluta.
-- ASSUNTOS: percentuais da Turma recalculados com n=8 (coluna inclui o usuario). Acertos e % do
--   usuario nao mudam. Uma questao por assunto = 12,5 pontos percentuais por pessoa.
do $$
declare
  v_user uuid := 'b0d56062-0a37-48de-ae34-5aa79be0aa2a';
  v_sess uuid;
begin
  select s.id into v_sess from public.study_sessions s
   where s.user_id=v_user and s.metadata->>'sensei'='2' and s.study_type='simulado';
  if v_sess is null then raise exception '0138: sessao Sensei 02 nao encontrada'; end if;
  if (select (metadata->'ranking'->>'de')::int from public.study_sessions where id=v_sess) = 8 then
    raise notice '0138: ja aplicada'; return;
  end if;

  update public.study_sessions
     set notes = replace(notes, '3o de 4 na turma (media 30,5)', '6o de 8 na turma (media 31,6)')
                 || ' [0138] Ranking atualizado em 25/11: 6o de 8, media 31,6; 3 participantes com 34; tempos de 2 e 9 min indicam prova nao feita em condicao real.',
         metadata = metadata || jsonb_build_object(
           'ranking', jsonb_build_object('posicao',6,'de',8,'media_turma_acertos',31.6,
             'outros', jsonb_build_array(
               jsonb_build_object('nome','PPHH','acertos',34,'erros',6,'tempo','9min'),
               jsonb_build_object('nome','Canditato Anonimo','acertos',34,'erros',6,'tempo','30min'),
               jsonb_build_object('nome','Godzilla Concurseiro','acertos',34,'erros',6,'tempo','35min'),
               jsonb_build_object('nome','Gauderio','acertos',33,'erros',7,'tempo','1h04'),
               jsonb_build_object('nome','MFGDAP','acertos',31,'erros',9,'tempo','56min'),
               jsonb_build_object('nome','Tiago Costa','acertos',29,'erros',11,'tempo','2min'),
               jsonb_build_object('nome','Ze gotinha','acertos',28,'erros',12,'tempo','40min')),
             'aberto_ate','2026-11-30 17:41','criterio_desempate','tempo',
             'amostra','n=8, a coluna Turma por assunto inclui o usuario; tempos de 2 e 9 min sao implausiveis',
             'atualizado_em','2026-11-25'),
           'planeja_por_assunto', jsonb_build_array(
             jsonb_build_array('EDIFICACOES','',12,16,75,73),
             jsonb_build_array('EDIFICACOES','NBR 15575-1',2,3,67,63),
             jsonb_build_array('EDIFICACOES','Instalacoes Prediais',2,3,67,67),
             jsonb_build_array('EDIFICACOES','Estruturas de Concreto',3,4,75,63),
             jsonb_build_array('EDIFICACOES','Geotecnia e Fundacoes',3,4,75,81),
             jsonb_build_array('EDIFICACOES','Impermeabilizacao',1,1,100,100),
             jsonb_build_array('EDIFICACOES','Alvenaria',1,1,100,100),
             jsonb_build_array('INFORMATICA','',4,5,80,90),
             jsonb_build_array('INFORMATICA','Software',2,3,67,83),
             jsonb_build_array('INFORMATICA','Seguranca da Informacao',1,1,100,100),
             jsonb_build_array('INFORMATICA','Internet',1,1,100,100),
             jsonb_build_array('LEGISLACAO MUNICIPAL','Curitiba',3,4,75,78),
             jsonb_build_array('LICITACOES E CONTRATOS','Licitacoes',4,4,100,91),
             jsonb_build_array('OBRAS HIDRICAS','Saneamento',3,4,75,81),
             jsonb_build_array('OBRAS RODOVIARIAS','',1,2,50,81),
             jsonb_build_array('OBRAS RODOVIARIAS','Terraplenagem',0,1,0,63),
             jsonb_build_array('OBRAS RODOVIARIAS','Pavimentacao',1,1,100,100),
             jsonb_build_array('PORTUGUES','',3,5,60,78),
             jsonb_build_array('PORTUGUES','Interpretacao de Textos',0,1,0,13),
             jsonb_build_array('PORTUGUES','Figuras de Linguagem',0,1,0,88),
             jsonb_build_array('PORTUGUES','Oracoes Coordenadas',1,1,100,100),
             jsonb_build_array('PORTUGUES','Preposicao',1,1,100,100),
             jsonb_build_array('PORTUGUES','Classes de Palavras',1,1,100,88)))
   where id = v_sess;

  update public.exam_attempts
     set notes = replace(notes, '3o de 4 na turma (media 30,5)', '6o de 8 na turma (media 31,6)')
   where session_id = v_sess;
  raise notice '0138: Sensei 02 atualizado - 6o de 8, media 31,6';
end $$;
