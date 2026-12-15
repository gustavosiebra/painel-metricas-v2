-- Exportado em 16/12/2026 de supabase_migrations.schema_migrations (version 20261116135107, name concorrencia_oficial_curitiba_5_2026).
-- O arquivo nao existia no repositorio (auditoria docs/06, D1). Conteudo identico ao aplicado no banco.

-- 0124 — Concorrencia OFICIAL do Concurso 5/2026 de Curitiba
--
-- Fonte: Anexo I do Edital de Deferimento das Inscricoes, 343 paginas,
-- Fundacao FAFIPA. Nomes e numeros de inscricao NAO gravados: so contagens.
-- Arquivo detalhado por cargo: FAFIPA/_mapa/concorrencia_curitiba_5_2026.json
--
-- ENGENHEIRO CIVIL - CURITIBA: 3.072 inscritos deferidos
--   Ampla Concorrencia ................. 2.713
--   Populacao Negra e Povos Indigenas .... 252
--   PcD ................................... 95
--   PcD + PPI ............................. 12
-- Cotistas concorrem TAMBEM na ampla, entao as listas efetivas sao:
--   AC   3.072 para 24 vagas  = 128:1
--   PPI    264 para  4 vagas  =  66:1
--   PcD    107 para  2 vagas  =  54:1
--
-- ============================================================
-- ESTE DADO DERRUBA A PROJECAO DA MIGRATION 0123
-- ============================================================
-- A 0123 projetava a posicao do usuario contra os 168 do PARANAEDUCACAO e
-- concluia que TODOS os 13 cenarios dele entravam nas 30 vagas, com a media em
-- "2o a 4o". O campo real e 18x maior. Reescalando a mesma distribuicao, com
-- 60-70% de presenca:
--
--   cenario        final    posicao AC        posicao PPI
--   melhor (33)    76,00    1o   a  15o       1o a  2o
--   Sensei (32)    74,00    1o   a  29o       1o a  3o
--   media  (30,6)  71,23    13o  a  43o       2o a  5o
--   TJ-CE  (29)    67,90    49o  a 195o       5o a 18o
--   pior   (28)    66,00    120o a 265o      11o a 24o
--
-- A 24a vaga da AC cai NO MEIO da faixa do cenario medio. A conclusao da 0123
-- ("todos os cenarios entram") esta REVOGADA.
--
-- DUAS RESSALVAS QUE PUXAM EM DIRECOES OPOSTAS, nenhuma quantificada:
--  (+) nao sei se os 168 do PARANAEDUCACAO sao todos os presentes ou so os
--      habilitados. Se forem fatia superior, aplicar o percentual deles sobre
--      ~2.000 presentes de Curitiba conta o fraco duas vezes e SUPERESTIMA
--      quantos ficam acima do usuario.
--  (-) Curitiba e concurso EFETIVO na capital; atrai candidato mais forte e
--      mais titulado que um processo seletivo temporario. A vantagem de 10
--      pontos em titulos, quase unica entre os 168, aqui tera dezenas de pares.
--
-- CONSEQUENCIA PRATICA: o corte de 48 segue garantido; as 24 vagas da AC
-- passam a depender do MELHOR dia do usuario, nao do medio; e a variancia dele
-- (dp 1,85 acerto) virou o fator dominante — 5 questoes separam a posicao ~200
-- da ~10.
do $$
declare v_user uuid := 'b0d56062-0a37-48de-ae34-5aa79be0aa2a';
begin
  delete from public.user_parameters where user_id=v_user
     and key in ('concorrencia_curitiba_5_2026','projecao_classificacao_curitiba');

  insert into public.user_parameters(user_id,key,value) values
  (v_user,'concorrencia_curitiba_5_2026', jsonb_build_object(
    'coletado_em','2026-11-16',
    'fonte','Anexo I do Edital de Deferimento das Inscricoes, Concurso Publico 5/2026, Municipio de Curitiba - PR, Fundacao FAFIPA (343 paginas)',
    'privacidade','nomes e numeros de inscricao nao gravados',
    'arquivo','FAFIPA/_mapa/concorrencia_curitiba_5_2026.json',
    'total_geral',17261,'cargos',6,
    'regra','cotistas concorrem tambem na ampla: lista_ac = total do cargo',
    'engenheiro_civil', jsonb_build_object(
      'total',3072,'ac',2713,'ppi',252,'pcd',95,'pcd_ppi',12,
      'lista_ac',3072,'lista_ppi',264,'lista_pcd',107,
      'vagas', jsonb_build_object('total',30,'ac',24,'ppi',4,'pcd',2),
      'relacao', jsonb_build_object('ac','128:1','ppi','66:1','pcd','54:1')),
    'todos_os_cargos', jsonb_build_array(
      jsonb_build_object('cargo','12 - AUDITOR FISCAL DE TRIBUTOS MUNICIPAIS','total',4934,'ac',4274,'ppi',388,'pcd',245),
      jsonb_build_object('cargo','9 - ANALISTA ADMINISTRATIVO','total',3986,'ac',3498,'ppi',275,'pcd',202),
      jsonb_build_object('cargo','14 - ENGENHEIRO CIVIL','total',3072,'ac',2713,'ppi',252,'pcd',95),
      jsonb_build_object('cargo','10 - ANALISTA DE FINANCAS','total',2370,'ac',2144,'ppi',132,'pcd',86),
      jsonb_build_object('cargo','13 - CONTADOR','total',1862,'ac',1638,'ppi',157,'pcd',60),
      jsonb_build_object('cargo','11 - ASSISTENTE SOCIAL','total',1037,'ac',884,'ppi',117,'pcd',35)))),

  (v_user,'projecao_classificacao_curitiba', jsonb_build_object(
    'calculado_em','2026-11-16',
    'revoga','a versao de 0123, que usava campo de 168 e concluia que todos os cenarios entravam nas 30 vagas',
    'campo_real', jsonb_build_object('inscritos_eng_civil',3072,
      'presenca_assumida','60% a 70% (abstencao tipica de concurso)',
      'presentes_estimados','1843 a 2150'),
    'serie_objetiva', jsonb_build_object('n',13,'media_acertos',30.62,'dp_acertos',1.85,
      'media_pontos',61.23,'dp_pontos',3.70,'pior',56,'melhor',66,
      'valores_pontos', jsonb_build_array(60,62,62,62,64,58,56,64,56,66,56,66,64)),
    'probabilidade_de_atingir_N_acertos', jsonb_build_object(
      '30',63.0,'31',41.8,'32',22.7,'33',9.9,'34',3.4,'35',0.9),
    'cenarios', jsonb_build_array(
      jsonb_build_object('cenario','melhor','acertos',33,'final',76.00,'pos_ac','1 a 15','pos_ppi','1 a 2','veredito','dentro'),
      jsonb_build_object('cenario','Sensei','acertos',32,'final',74.00,'pos_ac','1 a 29','pos_ppi','1 a 3','veredito','no limite'),
      jsonb_build_object('cenario','media','acertos',30.6,'final',71.23,'pos_ac','13 a 43','pos_ppi','2 a 5','veredito','no limite: a 24a vaga cai no meio da faixa'),
      jsonb_build_object('cenario','equivalente TJ-CE','acertos',29,'final',67.90,'pos_ac','49 a 195','pos_ppi','5 a 18','veredito','fora'),
      jsonb_build_object('cenario','pior','acertos',28,'final',66.00,'pos_ac','120 a 265','pos_ppi','11 a 24','veredito','fora')),
    'conclusoes', jsonb_build_array(
      'o corte de 48 segue garantido: o usuario nunca chegou perto de falhar',
      'as 24 vagas da ampla passam a depender do MELHOR dia, nao do medio',
      'a lista PPI (66:1) e materialmente mais facil que a ampla (128:1), e empiricamente a lista de cotas pontua abaixo: no TJ-CE ele foi 255o na ampla e 50o na PPI. O usuario declarou PPI mas NAO quer depender disso, inclusive porque ainda passara por heteroidentificacao.',
      'a variancia dele virou o fator dominante: 5 questoes separam a posicao ~200 da ~10',
      'Legislacao Municipal (4,8 questoes, 50-60% em quatro medicoes independentes, unica materia em que a turma do Sensei o vence) deixou de ser a melhor oportunidade de ganho e virou a diferenca entre entrar e nao entrar'),
    'ressalvas_nao_quantificadas', jsonb_build_array(
      'PARA CIMA: se os 168 do PARANAEDUCACAO forem so os habilitados, aplicar o percentual deles sobre os presentes de Curitiba superestima quantos ficam acima do usuario',
      'PARA BAIXO: Curitiba e concurso efetivo na capital; campo mais forte e mais titulado que um processo seletivo temporario',
      'nao sei qual das duas domina; por isso as faixas sao largas e nao foram estreitadas'))
  );
  raise notice '0124 ok';
end $$;
