-- Exportado em 16/12/2026 de supabase_migrations.schema_migrations (version 20261112140433, name 0109_classificacao_real_168_paranaeducacao).
-- O arquivo nao existia no repositorio (auditoria docs/06, D1). Conteudo identico ao aplicado no banco.

-- 0109 — A classificacao REAL dos 168 do PARANAEDUCACAO, e duas correcoes minhas
--
-- AUTORIZADO pelo usuario em 12/11/2026 ("sim").
--
-- Ele pediu para saber onde cairia repetindo o melhor, o pior e o resultado
-- mediano, e perguntou se os titulos apareciam na lista. Fui buscar a lista
-- completa em vez de seguir interpolando os seis pontos de corte da 0083.
--
-- FONTE: Editais 28/2026 (resultado da prova objetiva) e 32/2026 (resultado
-- definitivo da prova de titulos) do Processo Seletivo 013/2026 do
-- PARANAEDUCACAO, cargo 8028 ENGENHEIRO CIVIL - CURITIBA, banca FAFIPA.
-- 168 candidatos com nota por bloco e titulacao individual.
-- O cargo foi identificado por cruzamento de nomes entre os dois editais:
-- 20 de 20 bateram em 8028, zero nos outros quatro cargos.
-- Dados gravados em FAFIPA/_mapa/paranaeducacao_168.json, SEM nomes nem
-- numeros de inscricao: so notas e flags de titulacao.
--
-- ============================================================
-- ERRO MEU 1: "mediana de medianas" nao e mediana
-- ============================================================
-- Eu vinha usando o perfil "mediana" da 0083 (LPO 77,3 / INF 46,3 / CE 75,2),
-- que da 57,48 nos pesos de Curitiba, como se fosse o candidato mediano.
-- Nao e: sao as medianas de CADA BLOCO empilhadas, e esse candidato nao
-- existe. A mediana REAL dos 168 e 52,75. O campo e quase 5 pontos mais
-- fraco do que eu vinha dizendo.
-- Consequencia pratica: todas as posicoes que estimei por interpolacao
-- estavam erradas, e a do pior cenario estava grosseiramente errada —
-- eu disse "~130a" e a real e 49a.
--
-- ============================================================
-- ERRO MEU 2: tratei 10 pontos de titulos como coisa pequena
-- ============================================================
-- Eu disse ao usuario que os titulos "deixaram de ser variavel e viraram
-- constante", e tratei a constante como se fosse irrelevante. Com a lista na
-- mao, a distribuicao de titulos convertida para a regra de Curitiba e:
--     8,00 pts ...  9 candidatos (5,4%)
--     6,00 pts ...  6 candidatos (3,6%)
--     2,00 pts ... 63 candidatos (37,5%)
--     0,00 pts ... 90 candidatos (53,6%)   <-- mais da METADE do campo
--   media 1,39 | mediana 0,00
-- Apenas 14 dos 168 tem mestrado e 1 tem doutorado.
-- Os 10,00 dele (mestrado 6 + duas especializacoes 4) sao a maior vantagem
-- isolada que ele tem — maior que os +3,49 de Informatica.
--
-- ============================================================
-- A CLASSIFICACAO REAL (objetiva reescalada para 80 pts de Curitiba)
-- ============================================================
--    1o lugar .... 71,50      mediana (84o) .... 52,75
--    5o lugar .... 66,50      168o ............. 41,25
--   10o lugar .... 64,25
--   24o lugar .... 60,50   <- ultima vaga de ampla concorrencia em Curitiba
--   30o lugar .... 58,75   <- ultima das 30 vagas
--
-- ONDE ELE CAIRIA, so objetiva:
--   melhor simulado  66,00 ->   6o de 168
--   mediana dos 12   62,00 ->  19o
--   media dos 12     61,25 ->  21o
--   acumulado 480 q  61,12 ->  22o   (margem de +2,37 sobre o 30o)
--   pior simulado    55,24 ->  49o
--
-- COM OS 10,00 DE TITULOS DELE:
--   melhor    76,00 -> 1o a 2o
--   mediana   72,00 -> 2o a 3o
--   media     71,25 -> 2o a 4o
--   acumulado 71,12 -> 2o a 4o
--   pior      65,24 -> 13o a 26o   <- ainda DENTRO das 30 vagas
--
-- A FAIXA existe porque o dado de titulos do PARANAEDUCACAO e CENSURADO: la
-- a especializacao vale 1,00 com teto de 1,00 e nao distingue 1 de 3 titulos.
-- Em Curitiba vale 2,00 cada ate 6,00. No PISO (todos com 1 especializacao)
-- nenhum dos 168 passaria dos 10,00 dele; no TETO (todos com 3) oito
-- passariam, chegando a 12,00.
--
-- ============================================================
-- RESSALVAS, e sao fortes
-- ============================================================
-- 1. Transcrevi 106 nomes do edital de titulos e 100 casaram com a objetiva.
--    Pode faltar candidato. Nao e lista oficial, e reconstrucao.
-- 2. O PARANAEDUCACAO e PROCESSO SELETIVO TEMPORARIO. Curitiba e concurso
--    efetivo na capital com 30 vagas. E razoavel esperar campo mais forte e
--    mais gente com titulo. Referencia, nao previsao.
-- 3. As notas dele vem de simulado em casa; as deles, de prova real.
-- 4. Os percentuais por bloco foram transpostos de uma estrutura para outra
--    (la INF valia 8% da prova e CE 60%; em Curitiba 12,5% e 75%). Os blocos
--    RLO e RLCP do PARANAEDUCACAO foram descartados por nao existirem aqui.

do $$
declare
  v_user uuid := 'b0d56062-0a37-48de-ae34-5aa79be0aa2a';
begin
  delete from public.user_parameters
   where user_id = v_user and key = 'classificacao_real_paranaeducacao_168';

  insert into public.user_parameters(user_id, key, value)
  values (v_user, 'classificacao_real_paranaeducacao_168', jsonb_build_object(
    'coletado_em','2026-11-12',
    'fonte','Editais 28/2026 e 32/2026 do Processo Seletivo 013/2026 do PARANAEDUCACAO, cargo 8028 ENGENHEIRO CIVIL - CURITIBA',
    'n',168,
    'arquivo','FAFIPA/_mapa/paranaeducacao_168.json (sem nomes, so notas)',
    'escala','objetiva reescalada para os pesos de Curitiba: LP 10 + INF 10 + CE 60 = 80',
    'classificacao', jsonb_build_object(
      'p1',71.50,'p5',66.50,'p10',64.25,'p24',60.50,'p30',58.75,'mediana',52.75,'ultimo',41.25),
    'titulos_do_campo', jsonb_build_object(
      'com_doutorado',1,'com_mestrado',14,'com_especializacao',71,'sem_nenhum',90,
      'media',1.39,'mediana',0.0,
      'observacao','mais da metade do campo nao entregou titulo nenhum'),
    'posicao_do_usuario', jsonb_build_object(
      'melhor_simulado', jsonb_build_object('obj',66.00,'pos_obj',6,'final',76.00,'pos_final','1o a 2o'),
      'mediana_simulados', jsonb_build_object('obj',62.00,'pos_obj',19,'final',72.00,'pos_final','2o a 3o'),
      'media_simulados', jsonb_build_object('obj',61.25,'pos_obj',21,'final',71.25,'pos_final','2o a 4o'),
      'acumulado', jsonb_build_object('obj',61.12,'pos_obj',22,'final',71.12,'pos_final','2o a 4o'),
      'pior_simulado', jsonb_build_object('obj',55.24,'pos_obj',49,'final',65.24,'pos_final','13o a 26o')),
    'margem_sobre_a_30a_vaga','+2,37 pontos na objetiva com o acumulado; mesmo o pior simulado entra nas 30 vagas quando somados os titulos',
    'erros_meus_corrigidos', jsonb_build_array(
      'eu usava a "mediana" por bloco da 0083 (57,48) como se fosse o candidato mediano; a mediana real e 52,75. Mediana de medianas nao e mediana.',
      'as posicoes que estimei por interpolacao estavam erradas; no pior cenario eu disse ~130a e a real e 49a',
      'eu tratei os 10 pontos de titulos dele como irrelevantes; num campo onde 53,6% nao entregam nada, sao a maior vantagem isolada que ele tem'),
    'ressalvas', jsonb_build_array(
      'reconstrucao a partir de 106 nomes transcritos do edital de titulos, 100 casaram; pode faltar candidato',
      'PARANAEDUCACAO e processo seletivo temporario; Curitiba e concurso efetivo na capital, campo provavelmente mais forte',
      'notas dele de simulado em casa contra notas deles de prova real',
      'blocos RLO e RLCP descartados por nao existirem no edital de Curitiba')));

  raise notice '0109: classificacao real dos 168 gravada';
end $$;
