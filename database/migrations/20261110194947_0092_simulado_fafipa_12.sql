-- Exportado em 16/12/2026 de supabase_migrations.schema_migrations (version 20261110194947, name 0092_simulado_fafipa_12).
-- O arquivo nao existia no repositorio (auditoria docs/06, D1). Conteudo identico ao aplicado no banco.

do $$
declare
  v_user uuid := 'b0d56062-0a37-48de-ae34-5aa79be0aa2a';
  v_exam uuid := '8dfb6aba-99fa-4513-8e23-1fb3d60fe68d';
  v_tpl  uuid := '59e345e4-02cd-4edb-8987-a566eb20d3c2';
  v_when timestamptz := '2026-11-10 20:30:00-03';
  v_sess uuid; v_att uuid; v_lp uuid; v_inf uuid; v_ce uuid;
begin
  if exists (select 1 from public.study_sessions
             where user_id=v_user and study_type='simulado' and notes like 'Simulado FAFIPA no 12 %') then
    raise notice 'simulado 12 ja registrado'; return;
  end if;
  select id into v_lp  from public.exam_template_blocks where template_id=v_tpl and name='Língua Portuguesa';
  select id into v_inf from public.exam_template_blocks where template_id=v_tpl and name='Noções de Informática';
  select id into v_ce  from public.exam_template_blocks where template_id=v_tpl and name='Conhecimentos Específicos';

  insert into public.study_sessions (user_id, occurred_at, exam_id, study_type, duration_minutes, notes, metadata)
  values (v_user, v_when, v_exam, 'simulado', 90,
'Simulado FAFIPA no 12 — provas anteriores da banca, formato do Edital 5/2026-PMC.
RESULTADO: 33/40 = 82,5%. Pontuacao ponderada 66 de 80. Tempo 90 min (1h30).
LP 4/5 | INF 5/5 | CE 24/30. EMPATA O RECORDE da serie, junto com o simulado 10.
Serie de acertos: 30, 31, 31, 31, 32, 29, 28, 28, 32, 33, 28, 33.
Serie de CE:      23, 22, 22, 24, 24, 21, 20, 19, 22, 24, 19, 24.
Caderno sem questoes anuladas e sem enunciado truncado (conferido antes da resolucao).

ERROS (7), por unidade do edital:
  2.1 Legislacao Municipal — DOIS erros
    Q21 Codigo de Edificacoes e Obras do Municipio: atribuicoes do Executivo x responsabilidades
        do profissional. Gabarito V,V,F,V; marcou F,V,F,V — errou o primeiro item.
    Q39 desmembramento irregular do solo urbano: a consequencia e CRIME contra a Administracao
        Publica; marcou multa com interdicao da area. Confundiu sancao administrativa com tipificacao penal.
  2.11 Licitacoes — Q13 modos de disputa: no aberto os lances sao publicos e sucessivos, podendo
        ser crescentes ou decrescentes; marcou a descricao do modo FECHADO (valor unico, sem alteracao).
  2.9 Seguranca — Q15 NR-18, medidas por profundidade de escavacao; erro de associacao de colunas.
  2.2 Materiais — Q27 impermeabilizacao ADERIDA e a totalmente aderida ao substrato; marcou a
        definicao de membrana moldada no local, que e outro conceito.
  2.3 Estruturas — Q32 NBR 6120, carga em reservatorios: deve ser o maximo compativel com o sistema
        de extravasao; marcou media operacional de consumo.
  LP 1.1.8 — Q04 oracao subordinada adjetiva ("que cobra de cada um de nos..."); marcou que o periodo
        tem apenas coordenacao. Terceiro erro de funcoes sintaticas na serie.

DIVERGENCIA DE TRANSCRICAO: as letras das questoes 04 e 39 vieram inicialmente iguais ao gabarito e
foram corrigidas pelo usuario para C e D. Ambas sao erro real. Setima e oitava ocorrencia na serie.

O QUE ESTE SIMULADO MOSTRA:
  2.1 LEVA DOIS ERROS, E ERA A UNIDADE QUE ONTEM FECHOU 90,9% EM 88 QUESTOES (migration 0089).
  As 88 de ontem eram leis: 15.511, 6.766, Lei Organica, 11.095, Decreto 383. As duas erradas hoje
  sao APLICACAO: Codigo de Edificacoes e consequencia juridica de parcelamento irregular. A unidade
  nao e homogenea — ele domina o texto das leis e erra quando a questao pede o efeito pratico.
  Acumulado de 2.1 nos simulados cai de 86,4% para 80,8% (21/26).

  2.7 Acessibilidade: 2/2 pela primeira vez em quatro simulados. Acumulado sobe de 38,9% para 45,0%
  (9/20). Primeiro sinal positivo da unidade desde o simulado 8, mas com n=2 nao e evidencia.

  2.3 Estruturas segue caindo: 21/33 = 63,6%, o pior do edital depois de 2.7.

  TEMPO: 90 min, o terceiro melhor rendimento da serie. A correlacao tempo x acerto segue negativa.

ACUMULADO (12 simulados, 480 questoes): LP 49/60 = 81,7% | INF 53/60 = 88,3% | CE 264/360 = 73,3%
TOTAL 366/480 = 76,2%.',
  jsonb_build_object(
    'formato','Edital 5/2026-PMC: 5 LP + 5 Inf + 30 CE',
    'erros', jsonb_build_array(4,13,15,21,27,32,39),
    'marcadas', jsonb_build_object('4','C','13','E','15','E','21','D','27','D','32','D','39','D'),
    'gabaritos', jsonb_build_object('4','A','13','D','15','B','21','B','27','B','32','A','39','A'),
    'divergencia_transcricao','as letras das Q04 e Q39 vieram iguais ao gabarito e foram corrigidas para C e D pelo usuario; ambas sao erro real. Setima e oitava ocorrencia na serie.',
    'pontuacao_ponderada',66,'pontuacao_maxima',80,'corte',48,'tempo_oficial_min',240,
    'recorde','empata o melhor da serie (33/40), junto com o simulado 10',
    'por_unidade_edital', jsonb_build_object(
      '2.1','2/4','2.2','2/3','2.3','3/4','2.4','2/2','2.5','0/0','2.6','0/0',
      '2.7','2/2','2.8','2/2','2.9','3/4','2.10','1/1','2.11','5/6','nao_classificadas','2/2'),
    'acumulado_por_unidade', jsonb_build_object(
      '2.1','21/26','2.2','33/46','2.3','21/33','2.4','25/34','2.5','5/6','2.6','34/47',
      '2.7','9/20','2.8','29/34','2.9','25/36','2.10','14/20','2.11','40/49'),
    'acumulado_serie', jsonb_build_object('simulados',12,'questoes',480,'acertos',366,'pct',76.2,
      'lp','49/60','inf','53/60','ce','264/360'),
    'achado_2_1','a unidade nao e homogenea: 90,9% em 88 questoes de TEXTO DE LEI (migration 0089) contra dois erros hoje em APLICACAO — Codigo de Edificacoes e consequencia juridica de parcelamento irregular. Acumulado nos simulados cai de 86,4% para 80,8%.',
    'achado_2_7','2/2 pela primeira vez em quatro simulados; acumulado sobe de 38,9% para 45,0%. Com n=2 nao e evidencia, mas e o primeiro sinal desde o #8.',
    'achado_2_3','21/33 = 63,6%, segue como o pior do edital depois de 2.7',
    'padrao_dos_erros','seis dos sete sao recall de definicao, valor ou consequencia; o unico de analise e a Q04 de sintaxe'
  ))
  returning id into v_sess;

  insert into public.session_results (user_id, session_id, questions_total, correct_total, wrong_total,
    new_questions, review_questions, score, score_is_estimate, metadata)
  values (v_user, v_sess, 40, 33, 7, 0, 0, 66.00, false,
    jsonb_build_object('escala_score','pontos ponderados pelo edital, maximo 80'));

  insert into public.exam_attempts (user_id, template_id, occurred_at, origem, duration_minutes, session_id, notes)
  values (v_user, v_tpl, v_when, 'simulado', 90, v_sess,
    'Simulado FAFIPA no 12. 33/40 = 66 de 80 pontos em 90 min. LP 4/5, INF 5/5, CE 24/30.')
  returning id into v_att;

  insert into public.exam_attempt_blocks (user_id, attempt_id, block_id, correct, wrong)
  values (v_user, v_att, v_lp, 4, 1), (v_user, v_att, v_inf, 5, 0), (v_user, v_att, v_ce, 24, 6);

  raise notice 'simulado 12 gravado';
end $$;
