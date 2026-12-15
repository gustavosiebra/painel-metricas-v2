-- Exportado em 16/12/2026 de supabase_migrations.schema_migrations (version 20261108180407, name 0083_benchmark_fafipa_eng_civil_520_candidatos).
-- O arquivo nao existia no repositorio (auditoria docs/06, D1). Conteudo identico ao aplicado no banco.

-- 0083 — Benchmark real: 520 candidatos a Engenheiro Civil em 11 concursos FAFIPA
-- (narrativa completa no arquivo database/migrations/0083_*.sql e no proprio jsonb)
insert into public.user_parameters (user_id, key, value, scope)
select 'b0d56062-0a37-48de-ae34-5aa79be0aa2a','benchmark_fafipa_eng_civil_2026',
jsonb_build_object(
  'coletado_em','2026-11-08',
  'fonte','Anexos de Resultado Final e Classificacao (AC) publicados pela Fundacao FAFIPA em fafipa.selecao.net.br',
  'total_candidatos',520,'total_concursos',11,
  'observacao_privacidade','nomes nao gravados; apenas notas por disciplina',
  'referencia_principal', jsonb_build_object(
    'concurso','PARANAEDUCACAO Processo Seletivo 013/2026',
    'cargo','ENGENHEIRO CIVIL - CURITIBA','ano',2026,'n',174,
    'estrutura','LPO 16 + RLO 8 + INF 8 + RLCP 8 + CE 60 = 100 pts + 10 titulos',
    'por_que_importa','mesma banca, mesma cidade, mesmo cargo, mesmo ano: melhor aproximacao do conjunto de concorrentes de 06/12',
    'cortes', jsonb_build_object(
      'top1', jsonb_build_object('pontos',95.00,'lpo',100.0,'inf',75.0,'ce',90.0),
      'top5', jsonb_build_object('pontos',87.73,'lpo',85.0,'inf',50.0,'ce',90.0),
      'top10',jsonb_build_object('pontos',84.00,'lpo',86.2,'inf',57.5,'ce',85.5),
      'top30',jsonb_build_object('pontos',78.00,'lpo',84.2,'inf',54.2,'ce',80.7),
      'mediana',jsonb_build_object('pontos',69.00,'lpo',77.3,'inf',46.3,'ce',75.2),
      'ultimo',jsonb_build_object('pontos',60.00,'lpo',73.5,'inf',42.5,'ce',69.0)),
    'ce_min_top30',65.0,'ce_medio_top30',80.7,
    'correlacao_ce_nota_final',0.784,'correlacao_lpo_nota_final',0.303,
    'posicao_do_usuario', jsonb_build_object(
      'portugues', jsonb_build_object('pct',82.0,'percentil',68.4,'melhores_que_ele',55),
      'informatica', jsonb_build_object('pct',86.0,'percentil',98.3,'melhores_que_ele',3),
      'especificas', jsonb_build_object('pct',73.7,'percentil',63.8,'melhores_que_ele',63))),
  'agregado_520', jsonb_build_object(
    'portugues', jsonb_build_object('n',520,'mediana',68.3,'p90',100.0,'usuario',82.0,'percentil',79.0),
    'informatica', jsonb_build_object('n',301,'mediana',50.0,'p90',80.0,'usuario',86.0,'percentil',90.7),
    'especificas', jsonb_build_object('n',520,'mediana',66.7,'p90',86.7,'usuario',73.7,'percentil',65.2)),
  'concursos', jsonb_build_array(
    jsonb_build_object('nome','PARANAEDUCACAO (Eng. Civil Curitiba)','ano',2026,'n',174,'lpo_med',75.0,'ce_med',70.0,'inf_med',50.0),
    jsonb_build_object('nome','Planalto','ano',2026,'n',76,'lpo_med',80.0,'ce_med',66.7),
    jsonb_build_object('nome','Tres Barras - SC','ano',2026,'n',75,'lpo_med',66.7,'ce_med',65.0,'inf_med',60.0),
    jsonb_build_object('nome','Japura','ano',2026,'n',51,'lpo_med',80.0,'ce_med',60.0),
    jsonb_build_object('nome','Campo Mourao','ano',2022,'n',31,'lpo_med',60.0,'ce_med',80.0),
    jsonb_build_object('nome','Lidianopolis','ano',2026,'n',30,'lpo_med',33.3,'ce_med',80.0),
    jsonb_build_object('nome','Jaboti','ano',2026,'n',21,'lpo_med',66.7,'ce_med',85.0),
    jsonb_build_object('nome','Cruz Machado','ano',2025,'n',18,'lpo_med',60.0,'ce_med',57.5,'inf_med',100.0),
    jsonb_build_object('nome','Rio Branco do Sul','ano',2026,'n',18,'lpo_med',70.0,'ce_med',42.5,'inf_med',80.0),
    jsonb_build_object('nome','Goioere','ano',2026,'n',16,'lpo_med',80.0,'ce_med',52.5,'inf_med',80.0),
    jsonb_build_object('nome','Nova Santa Rita - RS','ano',2026,'n',10,'lpo_med',85.0,'ce_med',100.0)),
  'meta_derivada', jsonb_build_object(
    'alvo','entrar no top 30, que e o numero de vagas de Curitiba',
    'ce_necessario',80.7,'ce_atual',73.7,'gap_pp',7.0,
    'traducao','7 pp em 30 questoes de CE = 2,1 questoes = 4,2 pontos de 80'),
  'leitura', jsonb_build_array(
    'CE explica o resultado (correlacao 0,784); Portugues quase nao separa (0,303)',
    'o 86% de Informatica e percentil 98,3 mas vale 10 pontos de 80 e nao decide nada',
    '63 dos 174 concorrentes de Curitiba ja estao acima dele em Especificas'),
  'ressalvas', jsonb_build_array(
    'comparar percentual entre provas diferentes assume dificuldade comparavel; vale como ordem de grandeza, nao equivalencia',
    'a base do usuario (73,7% em CE) vem dos simulados proprios, que sub-amostram as unidades 2.1 e 2.5 do edital de Curitiba',
    'a lista inclui todos os presentes, inclusive despreparados; a referencia util e o corte do top 30, nao a mediana',
    'percentuais por bloco calculados sobre o maximo inferido da estrutura observada nas notas')
),'benchmark'
where not exists (select 1 from public.user_parameters
  where user_id='b0d56062-0a37-48de-ae34-5aa79be0aa2a' and key='benchmark_fafipa_eng_civil_2026');
