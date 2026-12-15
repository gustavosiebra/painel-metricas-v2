-- Exportado em 16/12/2026 de supabase_migrations.schema_migrations (version 20261115135510, name tjce_resultado_final).
-- O arquivo nao existia no repositorio (auditoria docs/06, D1). Conteudo identico ao aplicado no banco.

-- 0121 — TJ-CE: resultado FINAL substitui o preliminar
--
-- O registro de 09/08/2026 (attempt 321dd860) trazia CG 7/20 e CE 27/40, do
-- gabarito preliminar, e com wrong = 0 nos dois blocos (nunca preenchido).
-- O resultado final publicado corrige os dois para cima em 1 questao
-- (recursos/anulacoes): CG 8/20 e CE 28/40.
--
-- RESULTADO FINAL, cargo D04 AN JUDICIARIO - AREA TEC ADM - ESPEC ENG CIVIL
--   C. Gerais       8/40,0%   nota 4,00   peso 1
--   C. Especificos 28/70,0%   nota 7,00   peso 3
--   Objetiva       6,25  (minimo 6,00 AC / 4,80 cotas)  -> (4,00 + 3x7,00)/4
--   Discursiva     5,10  (minimo 6,00 AC / 4,80 cotas)
--   Pontos        11,35
--   Classificacao objetiva: 255 na ampla, 50 na lista de candidatos negros
--   Classificacao discursiva: 48 na lista de candidatos negros
--   Nao foi classificado para correcao da discursiva pela ampla (item 12.2);
--   entrou pela lista de cotas (item 11.4).
--
-- SUB-PROVAS de C. Gerais (nao cabem em exam_attempt_blocks, que so tem os
-- dois blocos do template; ficam em user_parameters):
--   Lingua Portuguesa                 7/10  70,0%
--   Raciocinio Logico-Matematico      0/5    0,0%
--   Nocoes Dir. Pessoas com Deficiencia 1/3 33,3%
--   Legislacao                        0/2    0,0%
--
-- POR QUE ISTO IMPORTA PARA CURITIBA (06/12/2026)
-- Os 70,0% de CE em prova real, banca diferente, com discursiva no mesmo dia,
-- contra os 72,4% medidos em casa no material FAFIPA: diferenca de 2,4 pp.
-- E a primeira validacao EXTERNA de que a medicao caseira dele nao esta
-- inflada. Vale como ancora de realidade para o Mapa.
-- Transpondo para os pesos de Curitiba (LP 5 + INF 5 + CE 30, 2,00/questao;
-- CE = 75% da objetiva, igual ao TJ-CE): LP 70% -> 7,00 | INF 89,1% medido
-- -> 8,91 | CE 70% -> 42,00 | objetiva ~57,9 de 80. Corte 48 passa, mas fica
-- ABAIXO dos 58,75 estimados para a 30a vaga na objetiva; so os 10 pontos de
-- titulos colocam dentro. A media dos simulados em casa e 61,25: desconto
-- aparente de ~3,3 pontos entre casa e prova real. UMA amostra, banca
-- diferente — indicio, nao medida.
do $$
declare
  v_user uuid := 'b0d56062-0a37-48de-ae34-5aa79be0aa2a';
  v_att  uuid := '321dd860-9473-44fc-b194-916b247b0cf9';
  v_bcg  uuid := 'ad70c01d-3a4f-41ce-a5a4-25319a891bed';
  v_bce  uuid := 'd8b0c07c-b59e-41e9-9dcb-1584007019ee';
  n int;
begin
  update public.exam_attempt_blocks set correct =  8, wrong = 12
   where attempt_id = v_att and block_id = v_bcg;
  update public.exam_attempt_blocks set correct = 28, wrong = 12
   where attempt_id = v_att and block_id = v_bce;
  get diagnostics n = row_count;
  if n <> 1 then raise exception '0121: bloco de CE nao atualizado'; end if;

  update public.exam_attempts
     set notes = 'RESULTADO FINAL (substitui o preliminar de 09/08: CG 7, CE 27). '
       || 'Cargo D04 AN JUDICIARIO - AREA TEC ADM - ESPEC ENG CIVIL, inscricao 0047342k. '
       || 'C. Gerais 8/20 = 4,00 (peso 1) | C. Especificos 28/40 = 7,00 (peso 3) | '
       || 'Objetiva 6,25 (min 6,00 AC / 4,80 cotas) | Discursiva-Redacao 5,10 (min 6,00 / 4,80) | '
       || 'Pontos 11,35. Sub-provas de C. Gerais: LP 7/10, RLM 0/5, Dir. PcD 1/3, Legislacao 0/2. '
       || 'Classificacao objetiva 255 na ampla e 50 na lista de candidatos negros; discursiva 48 na '
       || 'lista de candidatos negros. Nao classificado para correcao da discursiva pela ampla.'
   where id = v_att;

  delete from public.user_parameters where user_id = v_user and key = 'tjce_2026_resultado_final';
  insert into public.user_parameters(user_id, key, value)
  values (v_user, 'tjce_2026_resultado_final', jsonb_build_object(
    'coletado_em','2026-11-15',
    'fonte','pagina de resultado final do candidato, TJ-CE Edital 01/2026',
    'cargo','D04 AN JUDICIARIO - AREA TEC ADM - ESPEC ENG CIVIL',
    'objetiva', jsonb_build_object(
      'c_gerais', jsonb_build_object('n',20,'acertos',8,'pct',40.0,'nota',4.00,'peso',1),
      'c_especificos', jsonb_build_object('n',40,'acertos',28,'pct',70.0,'nota',7.00,'peso',3),
      'nota',6.25,'minimo_ampla',6.00,'minimo_cotas',4.80),
    'sub_provas_c_gerais', jsonb_build_array(
      jsonb_build_object('nome','Lingua Portuguesa','n',10,'acertos',7,'pct',70.0),
      jsonb_build_object('nome','Raciocinio Logico-Matematico','n',5,'acertos',0,'pct',0.0),
      jsonb_build_object('nome','Nocoes sobre Dir. Pessoas com Deficiencia','n',3,'acertos',1,'pct',33.3),
      jsonb_build_object('nome','Legislacao','n',2,'acertos',0,'pct',0.0)),
    'discursiva', jsonb_build_object('nota',5.10,'minimo_ampla',6.00,'minimo_cotas',4.80,
      'situacao','habilitado pelo corte de cotas; abaixo do corte da ampla'),
    'pontos',11.35,
    'classificacao', jsonb_build_object(
      'objetiva_ampla',255,'objetiva_lista_negros',50,'discursiva_lista_negros',48,
      'nota','nao classificado para correcao da discursiva pela ampla (item 12.2); entrou pela lista de cotas (item 11.4)'),
    'leitura_para_curitiba', jsonb_build_object(
      'ancora_externa','CE 70,0% em prova real contra 72,4% medidos em casa no material FAFIPA: diferenca de 2,4 pp. Primeira validacao externa de que a medicao caseira nao esta inflada.',
      'projecao_curitiba_pontos',57.9,
      'projecao_detalhe','LP 70% -> 7,00 | INF 89,1% medido -> 8,91 | CE 70% -> 42,00; escala 2,00/questao, 80 na objetiva',
      'comparacao','passa o corte de 48, mas fica abaixo dos 58,75 estimados para a 30a vaga na objetiva; os 10 pontos de titulos colocam dentro',
      'desconto_casa_vs_prova','media dos simulados em casa 61,25 contra equivalente 57,9 na prova real: ~3,3 pontos. UMA amostra, banca diferente: indicio, nao medida.',
      'alerta','RLM 0/5 e Legislacao 0/2. Zerar 5 questoes de multipla escolha nao e falta de conhecimento: e abandono, falta de tempo ou travamento. Curitiba nao cobra RLM, mas o comportamento importa e nao foi investigado.'),
    'nao_transfere', jsonb_build_array(
      'Raciocinio Logico-Matematico: nao existe no edital 5/2026-PMC',
      'Nocoes sobre Direitos das Pessoas com Deficiencia: nao existe',
      'Legislacao estadual do Ceara: nao existe',
      'Discursiva-Redacao: Curitiba nao tem prova discursiva')));

  raise notice '0121 ok';
end $$;
