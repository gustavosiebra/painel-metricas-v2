-- Exportado em 16/12/2026 de supabase_migrations.schema_migrations (version 20261111182230, name 0101_cadernos_mesclados_por_unidade_do_edital).
-- O arquivo nao existia no repositorio (auditoria docs/06, D1). Conteudo identico ao aplicado no banco.

-- 0101 — Cria os 13 cadernos mesclados, um por unidade do edital de Curitiba
--
-- AUTORIZADO pelo usuario em 11/11/2026: "Por unidade do edital, com origem
-- marcada". Ele pediu explicitamente para NAO juntar tudo num caderno so,
-- porque precisa rastrear por tema.
--
-- NOMENCLATURA: segue o padrao que ele ja usa no painel ("Topicos Mesclados
-- de Auditoria Governamental", "Topicos Mesclados de Controle Externo" etc),
-- acrescentando o codigo da unidade para ordenar e amarrar ao Anexo II.
--
-- POR QUE POR UNIDADE E NAO POR DISCIPLINA: as disciplinas do painel
-- (Edificacoes, Obras Hidricas, Legislacao Especifica) nao tem relacao 1:1 com
-- as unidades do edital. Uma unidade cairia em duas disciplinas e vice-versa,
-- e a prova e cobrada por unidade. A disciplina continua preenchida, para as
-- views que agregam por ela, mas o caderno e a unidade.
--
-- MAPEAMENTO DISCIPLINA -> UNIDADE, e ele e uma ESCOLHA minha, nao um dado:
--   2.1  Legislacao Especifica    (legislacao municipal)
--   2.2  Edificacoes
--   2.3  Edificacoes
--   2.4  Edificacoes              (geotecnia nao tem disciplina propria)
--   2.5  Obras Hidricas           (10 dos 13 subitens sao hidrologia/drenagem;
--                                  os subitens 2.5.11 e 2.5.12 sao rodoviarios
--                                  e ficariam melhor em Obras Rodoviarias)
--   2.6  Obras Hidricas
--   2.7  Edificacoes
--   2.8  Edificacoes
--   2.9  Edificacoes
--   2.10 Edificacoes
--   2.11 Direito Administrativo   (Lei 14.133)
--   LP   Lingua Portuguesa
--   INF  Informatica
-- Se o usuario preferir outro mapeamento, e um UPDATE de discipline_id.
--
-- RASTREABILIDADE DA ORIGEM, que e o ponto central do pedido dele: cada
-- questao carrega em tags a prova FAFIPA de origem e o campo
-- 'legislacao_de_curitiba' (true/false/null). Isso resolve o risco que eu
-- levantei: 14 das 20 questoes de legislacao do caderno FAFIPA cobram a Lei
-- Organica ou o Estatuto de OUTRO municipio (Amapora, Campo Mourao, Ivaipora,
-- Douradina, Goioere, Japura). Se entrassem no mesmo balde sem marcacao,
-- inflariam a metrica de 2.1 para Curitiba, que e a unica que cai na prova.
-- Com a marcacao da para medir os dois lados sem nunca somar por engano.
--
-- ESTES CADERNOS NAO SAO VINCULADOS A exam_topic_question_sets de proposito.
-- Vincular um caderno a varios subitens e justamente o que produz a dupla
-- contagem corrigida pela migration 0094. A cobertura por unidade sai da view
-- v_questoes_por_unidade, criada aqui.

do $$
declare
  v_user uuid := 'b0d56062-0a37-48de-ae34-5aa79be0aa2a';
  v_exam uuid;
  d_leg  uuid := '9c5b311e-c889-4442-bb0b-1a4a9689cccb';  -- Legislacao Especifica (a boa)
  d_edi  uuid := '34982203-64ae-4486-8ee5-ce125f29993c';  -- Edificacoes
  d_hid  uuid := '910b8aaf-105a-4a84-9835-59c27ff21c6b';  -- Obras Hidricas
  d_dad  uuid := 'da477c41-15d7-42e6-977b-03523dee40f8';  -- Direito Administrativo
  d_lp   uuid := '5ad4e965-0224-4d28-b7da-9612e65eeb72';  -- Lingua Portuguesa
  d_inf  uuid := 'f0a1f7cb-1ad0-4b72-9628-ef43caba1dab';  -- Informatica
  r record; n int := 0;
begin
  select id into v_exam from public.exams
   where user_id=v_user and name='Prefeitura de Curitiba 2026';
  if v_exam is null then raise exception 'concurso de Curitiba nao encontrado'; end if;

  for r in
    select * from (values
      ('2.1','Legislação Municipal, Urbanística e de Edificações', d_leg, 1),
      ('2.2','Materiais e Técnicas de Construção',                 d_edi, 2),
      ('2.3','Estruturas',                                         d_edi, 3),
      ('2.4','Geologia, Geotecnia e Mecânica dos Solos',           d_edi, 4),
      ('2.5','Hidrologia, Drenagem e Obras de Infraestrutura',     d_hid, 5),
      ('2.6','Saneamento e Meio Ambiente',                         d_hid, 6),
      ('2.7','Arquitetura, Urbanismo e Acessibilidade',            d_edi, 7),
      ('2.8','Planejamento, Orçamento e Gerenciamento de Obras',   d_edi, 8),
      ('2.9','Patologia, Qualidade e Segurança das Obras',         d_edi, 9),
      ('2.10','Avaliações, Perícias e Documentação Técnica',       d_edi,10),
      ('2.11','Licitações e Contratos de Obras e Serviços',        d_dad,11),
      ('1.1','Língua Portuguesa',                                  d_lp, 12),
      ('1.2','Noções de Informática',                              d_inf,13)
    ) t(un, nome, disc, ord)
  loop
    if exists (select 1 from public.question_sets
                where user_id=v_user and metadata->>'unidade_edital'=r.un
                  and metadata->>'tipo'='mesclado_por_unidade') then
      raise notice 'caderno da unidade % ja existe; pulando', r.un;
      continue;
    end if;

    insert into public.question_sets(user_id, discipline_id, exam_id, name, source,
                                     status, learning_level, metadata)
    values (v_user, r.disc, v_exam,
            'Tópicos Mesclados — ' || r.un || ' ' || r.nome,
            'caderno mesclado por unidade do Anexo II do Edital 5/2026-PMC',
            'ativo', 'novo',
            jsonb_build_object(
              'origem','migration 0101',
              'tipo','mesclado_por_unidade',
              'unidade_edital', r.un,
              'ordem', r.ord,
              'criado_em','2026-11-11',
              'regra','questoes de qualquer fonte que caiam nesta unidade do edital; a fonte fica em tags.prova_origem e tags.legislacao_de_curitiba de cada questao',
              'nao_vinculado_a_topicos','de proposito: vincular um caderno a varios subitens gera a dupla contagem corrigida na migration 0094'));
    n := n + 1;
  end loop;

  raise notice '0101: % cadernos criados', n;
end $$;

-- View por unidade cobrindo TODAS as fontes, com a origem separada.
-- Nao substitui a v_simulados_por_unidade (0096), que segue so com simulados.
create or replace view public.v_questoes_por_unidade as
with pesos(unidade, nome, subitens) as (values
  ('2.1','Legislacao Municipal, Urbanistica e de Edificacoes',13),
  ('2.2','Materiais e Tecnicas de Construcao',8),
  ('2.3','Estruturas',5),
  ('2.4','Geologia, Geotecnia e Mecanica dos Solos',5),
  ('2.5','Hidrologia, Drenagem e Obras de Infraestrutura',13),
  ('2.6','Saneamento e Meio Ambiente',6),
  ('2.7','Arquitetura, Urbanismo e Acessibilidade',3),
  ('2.8','Planejamento, Orcamento e Gerenciamento de Obras',5),
  ('2.9','Patologia, Qualidade e Seguranca das Obras',5),
  ('2.10','Avaliacoes, Pericias e Documentacao Tecnica',6),
  ('2.11','Licitacoes e Contratos de Obras e Servicos de Engenharia',12)
),
tot as (select sum(subitens)::numeric s from pesos),
base as (
  select q.user_id, q.tags->>'unidade' as unidade,
         case when q.tags ? 'simulado' then 'simulado' else 'caderno' end as origem,
         (q.tags->>'legislacao_de_curitiba')::boolean as de_curitiba,
         count(*)::int as questoes,
         count(*) filter (where qa.is_correct)::int as acertos
    from public.questions q
    join public.question_attempts qa on qa.question_id = q.id
   group by 1,2,3,4
)
select b.user_id, b.unidade, p.nome, b.origem, b.de_curitiba,
       b.questoes, b.acertos, (b.questoes - b.acertos) as erros,
       round(100.0*b.acertos/b.questoes,1) as pct_acerto,
       round(100.0*p.subitens/t.s,1)       as pct_edital,
       round(30.0*p.subitens/t.s,1)        as questoes_esperadas_prova
  from base b
  cross join tot t
  left join pesos p on p.unidade = b.unidade;

comment on view public.v_questoes_por_unidade is
'Desempenho por unidade do edital somando simulados e cadernos, com a coluna origem
separando os dois e de_curitiba marcando se a questao de legislacao e realmente da
legislacao curitibana. NUNCA some linhas de origem diferente sem olhar a coluna
de_curitiba: questao de Lei Organica de outro municipio nao mede 2.1 de Curitiba.
Ver migration 0101.';
