-- Exportado em 16/12/2026 de supabase_migrations.schema_migrations (version 20261109225830, name 0086_simulado_fafipa_11).
-- O arquivo nao existia no repositorio (auditoria docs/06, D1). Conteudo identico ao aplicado no banco.

do $$
declare
  v_user uuid := 'b0d56062-0a37-48de-ae34-5aa79be0aa2a';
  v_exam uuid := '8dfb6aba-99fa-4513-8e23-1fb3d60fe68d';
  v_tpl  uuid := '59e345e4-02cd-4edb-8987-a566eb20d3c2';
  v_when timestamptz := '2026-11-09 19:00:00-03';
  v_sess uuid; v_att uuid; v_lp uuid; v_inf uuid; v_ce uuid;
begin
  if exists (select 1 from public.study_sessions
             where user_id=v_user and study_type='simulado' and notes like 'Simulado FAFIPA no 11 %') then
    raise notice 'simulado 11 ja registrado'; return;
  end if;
  select id into v_lp  from public.exam_template_blocks where template_id=v_tpl and name='Língua Portuguesa';
  select id into v_inf from public.exam_template_blocks where template_id=v_tpl and name='Noções de Informática';
  select id into v_ce  from public.exam_template_blocks where template_id=v_tpl and name='Conhecimentos Específicos';

  insert into public.study_sessions (user_id, occurred_at, exam_id, study_type, duration_minutes, notes, metadata)
  values (v_user, v_when, v_exam, 'simulado', 97,
'Simulado FAFIPA no 11 — provas anteriores da banca, formato do Edital 5/2026-PMC.
RESULTADO: 28/40 = 70,0%. Pontuacao ponderada 56 de 80. Tempo 97 min (1h37).
LP 4/5 | INF 5/5 | CE 19/30. Primeiro caderno resolvido ja com os gabaritos definitivos aplicados
(questoes 09 e 17 anuladas pela banca, migration 0082).
Serie de acertos: 30, 31, 31, 31, 32, 29, 28, 28, 32, 33, 28.
Serie de CE:      23, 22, 22, 24, 24, 21, 20, 19, 22, 24, 19.
CE de 19/30 iguala o pior da serie (simulado 8). Sem divergencia de transcricao: os 12 erros conferem.

ERROS POR UNIDADE DO EDITAL (classificados a mao pelo enunciado, nao pelo rotulo impresso):
  2.7 Arquitetura, Urbanismo e Acessibilidade — TRES erros
    Q11 NBR 15575: marcou a definicao de vida util de projeto no lugar de desempenho
    Q12 NBR 9050: alarme de emergencia em sanitario acessivel; marcou interior do boxe, e ao lado do interruptor
    Q25 NBR 9050: confundiu faixa de servico com faixa livre; a faixa livre e 1,20 m de largura e 2,10 m de altura
  2.3 Estruturas — TRES erros
    Q23 NBR 6120: estruturas enterradas, empuxo do solo e hidrostatico; marcou peso proprio e recalque
    Q32 NBR 6118: perdas iniciais na pre-tracao; confundiu retracao inicial com atrito em pontos de desvio
    Q34 NBR 6118: espessura minima de laje; marcou 8 cm onde e 7 cm
  2.2 Materiais e Tecnicas — Q28 manta asfaltica: imprimacao com rolo de la de carneiro, nao primer por fusao
  2.4 Geotecnia — Q40 NBR 6122: carga admissivel x valores caracteristicos em fundacoes
  2.6 Saneamento — Q14 instalacao predial ligada a rede publica nao pode ter outra fonte
  2.8 Planejamento — Q20 Curva S: leitura do deslocamento para esquerda e direita
  2.11 Licitacoes — Q26 fase seguinte a divulgacao do edital e apresentacao de propostas, nao habilitacao
  LP 1.1.8 — Q04 ver ressalva abaixo

RESSALVA NA Q04 — ERRO NAO ATRIBUIVEL A ELE:
A Q04 e uma das SEIS questoes deste caderno cujo enunciado o gerador truncou (04, 05, 22, 30, 37, 38).
Nela nao havia nem imagem nem texto, so a legenda "Enunciado reproduzido da prova original". A questao
(GOIORE q4) pede a classificacao sintatica de uma oracao em destaque dentro de uma frase que NAO FOI
IMPRESSA. Sem a frase e impossivel responder. Mesmo padrao da Q01 do simulado 6.
A nota fica em 28/40 porque o usuario determinou que erro nao se desconta, mas a Q04 nao deve ser usada
para diagnostico. LP efetivo: 4 de 4 questoes respondiveis.
As outras cinco truncadas (05, 22, 30, 37, 38) ele ACERTOU, apesar do defeito.

2.7 PELA QUARTA VEZ SEGUIDA:
  #8 Q18 (desempenho x durabilidade) | #9 Q25 (mesma definicao) | #10 Q14, Q37 (cota e linha guia)
  | #11 Q11, Q12, Q25
Acumulado da unidade: 7/18 = 38,9%, contra 6/14 = 42,9% antes deste simulado. Continua caindo.
A NBR 9050 somada ao painel (13/32) da 20/50 = 40,0% em duas bases independentes.

2.3 ESTRUTURAS VIRA O SEGUNDO BURACO: 18/29 = 62,1%, contra 68,0% antes. Tres erros em quatro questoes,
todos de NBR 6118 e NBR 6120 — valores e prescricoes, nao raciocinio.

NBR 6122 PELA QUINTA VEZ: Q19 e Q36 do #7, Q29 do #9, Q39 do #10, Q40 do #11. Sempre o mesmo nucleo:
valores caracteristicos contra valores de calculo, e carga admissivel contra carga de ruptura.

PADRAO DOS 11 ERROS DE CE: dez sao recall de valor, definicao ou prescricao normativa. Um (Q26) e
sequencia de fases da licitacao. Nenhum e de raciocinio.

TEMPO: 97 min, o segundo mais lento da serie depois do #8 (120 min), e o pior resultado desde o #8.
O #10 saiu em 76 min com 33/40. Mais tempo nao produziu mais acerto.

ACUMULADO (11 simulados, 440 questoes): LP 45/55 = 81,8% | INF 48/55 = 87,3% | CE 240/330 = 72,7%
TOTAL 333/440 = 75,7%. Projecao pelos simulados: 0,818x10 + 0,873x10 + 0,727x60 = 60,5 de 80.',
  jsonb_build_object(
    'formato','Edital 5/2026-PMC: 5 LP + 5 Inf + 30 CE',
    'erros', jsonb_build_array(4,11,12,14,20,23,25,26,28,32,34,40),
    'marcadas', jsonb_build_object('4','E','11','E','12','A','14','A','20','B','23','B','25','A','26','D','28','B','32','E','34','C','40','E'),
    'gabaritos', jsonb_build_object('4','D','11','D','12','E','14','E','20','E','23','D','25','D','26','A','28','C','32','C','34','E','40','D'),
    'anuladas_no_caderno', jsonb_build_array(9,17),
    'divergencia_transcricao','NENHUMA',
    'pontuacao_ponderada',56,'pontuacao_maxima',80,'corte',48,'tempo_oficial_min',240,
    'q04_nao_atribuivel','a Q04 e uma das seis questoes com enunciado truncado pelo gerador; nao havia imagem nem texto. Origem GOIORE q4: pede classificacao sintatica de oracao em destaque numa frase que nao foi impressa. Nota mantida em 28/40 pela regra de nao descontar, mas a questao nao serve para diagnostico.',
    'questoes_truncadas_neste_caderno', jsonb_build_array(4,5,22,30,37,38),
    'truncadas_que_acertou', jsonb_build_array(5,22,30,37,38),
    'por_unidade_edital', jsonb_build_object(
      '2.1','1/1','2.2','3/4','2.3','1/4','2.4','2/3','2.5','0/0','2.6','2/3',
      '2.7','1/4','2.8','1/2','2.9','0/0','2.10','0/0','2.11','3/4','nao_classificadas','4/4'),
    'acumulado_por_unidade', jsonb_build_object(
      '2.1','19/22','2.2','31/43','2.3','18/29','2.4','23/32','2.5','5/6','2.6','34/47',
      '2.7','7/18','2.8','27/33','2.9','22/32','2.10','13/19','2.11','35/43'),
    'acumulado_serie', jsonb_build_object('simulados',11,'questoes',440,'acertos',333,'pct',75.7,
      'lp','45/55','inf','48/55','ce','240/330'),
    'projecao_simulados','60,5 de 80 (0,818x10 + 0,873x10 + 0,727x60)',
    'u27_quarta_vez','quarto simulado seguido com erro em 2.7: #8 Q18, #9 Q25, #10 Q14 e Q37, #11 Q11, Q12 e Q25. Unidade cai de 42,9% para 38,9%. NBR 9050 somada ao painel: 20/50 = 40,0% em duas bases independentes.',
    'u23_novo_buraco','2.3 Estruturas cai de 68,0% para 62,1%; tres erros em quatro questoes, todos de valor ou prescricao da NBR 6118 e da NBR 6120',
    'nbr6122_quinta_vez','Q19 e Q36 do #7, Q29 do #9, Q39 do #10, Q40 do #11 — sempre valores caracteristicos x de calculo, carga admissivel x ruptura',
    'padrao_dos_erros','10 dos 11 erros de CE sao recall de valor, definicao ou prescricao normativa; nenhum e de raciocinio',
    'tempo','97 min, segundo mais lento da serie; o #10 saiu em 76 min com 33/40. Mais tempo nao produziu mais acerto.'
  ))
  returning id into v_sess;

  insert into public.session_results (user_id, session_id, questions_total, correct_total, wrong_total,
    new_questions, review_questions, score, score_is_estimate, metadata)
  values (v_user, v_sess, 40, 28, 12, 0, 0, 56.00, false,
    jsonb_build_object('escala_score','pontos ponderados pelo edital, maximo 80',
      'ressalva','a Q04 estava com enunciado truncado e nao e atribuivel ao desempenho dele'));

  insert into public.exam_attempts (user_id, template_id, occurred_at, origem, duration_minutes, session_id, notes)
  values (v_user, v_tpl, v_when, 'simulado', 97, v_sess,
    'Simulado FAFIPA no 11. 28/40 = 56 de 80 pontos em 97 min. LP 4/5, INF 5/5, CE 19/30.')
  returning id into v_att;

  insert into public.exam_attempt_blocks (user_id, attempt_id, block_id, correct, wrong)
  values (v_user, v_att, v_lp, 4, 1), (v_user, v_att, v_inf, 5, 0), (v_user, v_att, v_ce, 19, 11);

  raise notice 'simulado 11 gravado: %', v_sess;
end $$;
