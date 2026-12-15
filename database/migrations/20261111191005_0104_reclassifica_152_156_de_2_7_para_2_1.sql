-- Exportado em 16/12/2026 de supabase_migrations.schema_migrations (version 20261111191005, name 0104_reclassifica_152_156_de_2_7_para_2_1).
-- O arquivo nao existia no repositorio (auditoria docs/06, D1). Conteudo identico ao aplicado no banco.

-- 0104 — Reclassifica as questoes 152 e 156 do caderno FAFIPA: 2.7 -> 2.1
--
-- AUTORIZADO pelo usuario em 11/11/2026, com restricao expressa:
-- "autorizo, mas nao quero que mexa no arquivo do caderno, apenas na
--  classificacao para o painel".
-- O PDF Caderno_Questoes_FAFIPA.pdf NAO foi alterado e as duas questoes
-- continuam impressas na secao 2.7 dele. A divergencia entre o PDF e o painel
-- e DELIBERADA; quem for mexer no caderno depois precisa saber disso.
--
-- ============================================================
-- O QUE ELE ACHOU, E EU TINHA ERRADO
-- ============================================================
-- Ele perguntou se a q.156 servia para a prova de Curitiba. Fui conferir e
-- eram dois erros meus:
--
-- 1. UNIDADE ERRADA. Classifiquei 152 e 156 como 2.7 (Arquitetura, Urbanismo
--    e Acessibilidade) apenas porque estao na secao 2.7 do caderno (151-156).
--    O conteudo das duas e conclusao de obra, vistoria e documento que
--    autoriza a ocupacao — licenciamento municipal, ou seja 2.1:
--      q.152 Grandes Rios, q.20 .. "obra concluida quando tiver condicoes de
--            habitabilidade" (sem gabarito publicado pela banca)
--      q.156 Matinhos, q.44 ..... habite-se, certidao de demolicao e Laudo de
--            Vistoria Tecnica parcial (quarta laje, elevador, escada
--            enclausurada). Gabarito B; ele marcou A e errou na afirmativa V.
--    O edital poe isso em 2.1: a Lei 11.095/2004 (item 2.1.6) trata de
--    execucao, manutencao e conservacao de obras, e o Decreto 2.397/2023
--    (item 2.1.5) trata do CVCO.
--
-- 2. ORIGEM ERRADA. Marquei legislacao_de_curitiba = null nas duas, assumindo
--    que tudo em 2.5 e 2.7 era tecnico e independente de municipio. E falso:
--    as duas sao Codigo de Obras de OUTRO municipio. Passam para false.
--
-- POR QUE NAO TRANSFEREM PARA CURITIBA (conferido no Decreto 2.397/2023):
--   em Curitiba o documento NAO se chama habite-se. E o CVCO, Certificado de
--   Vistoria de Conclusao de Obra. Nao ha uma unica ocorrencia de "habite-se"
--   no decreto. O art. 2o diz que a compatibilidade entre obra e projeto e
--   verificada EXCLUSIVAMENTE quanto aos itens do art. 1o, e o art. 2o, par.
--   5o, que a emissao do CVCO autoriza a ocupacao do imovel, encerrando as
--   responsabilidades do Municipio. A liberacao PARCIAL aparece nos arts. 83
--   a 85 e trata de condominios e da relacao entre o CVCO das unidades e o
--   das areas comuns e da infraestrutura — nada de quarta laje, elevador ou
--   escada enclausurada. O conceito transfere; os criterios, que e o que a
--   questao cobra, nao.
--
-- EFEITO NOS NUMEROS (o total nao muda, so a distribuicao):
--   2.1  20 q / 18 computadas / 14 ac / 4 er / 77,8%
--        -> 22 q / 19 computadas / 14 ac / 5 er / 73,7%
--   2.7   6 q /  5 computadas /  4 ac / 1 er / 80,0%
--        ->  4 q /  4 computadas /  4 ac / 0 er / 100,0%
--   TOTAL 31 q / 28 computadas / 23 ac / 5 er / 82,1% (inalterado)
--
--   As 4 que sobram em 2.7 (151, 153, 154, 155) sao NBR 9050 de verdade e
--   transferem integralmente, porque a 9050 e norma nacional.
--   Em 2.1 o numero de questoes que NAO valem para Curitiba sobe de 8 em 20
--   para 10 em 22 — quase metade do bloco.

do $$
declare
  v_user uuid := 'b0d56062-0a37-48de-ae34-5aa79be0aa2a';
  qs_21 uuid; qs_27 uuid; ss_21 uuid; ss_27 uuid;
  n int; t int; a int; e int;
begin
  select id into qs_21 from public.question_sets
   where user_id=v_user and metadata->>'tipo'='mesclado_por_unidade'
     and metadata->>'unidade_edital'='2.1';
  select id into qs_27 from public.question_sets
   where user_id=v_user and metadata->>'tipo'='mesclado_por_unidade'
     and metadata->>'unidade_edital'='2.7';
  if qs_21 is null or qs_27 is null then raise exception 'cadernos 2.1 ou 2.7 nao encontrados'; end if;

  select id into ss_21 from public.study_sessions
   where user_id=v_user and metadata->>'origem'='migration 0102' and question_set_id=qs_21;
  select id into ss_27 from public.study_sessions
   where user_id=v_user and metadata->>'origem'='migration 0102' and question_set_id=qs_27;
  if ss_21 is null or ss_27 is null then raise exception 'sessoes de 11/11 nao encontradas'; end if;

  if not exists (select 1 from public.questions
                  where user_id=v_user and question_set_id=qs_27
                    and (tags->>'questao_caderno')::int in (152,156)) then
    raise notice '0104 ja aplicada; nada a fazer'; return;
  end if;

  -- 1. move as duas questoes de caderno e corrige unidade e origem
  update public.questions
     set question_set_id = qs_21,
         tags = tags || jsonb_build_object('unidade','2.1','legislacao_de_curitiba', false),
         metadata = coalesce(metadata,'{}'::jsonb) || jsonb_build_object(
           'reclassificado_por','migration 0104',
           'em','2026-11-11',
           'de','2.7','para','2.1',
           'motivo','conteudo e conclusao de obra, vistoria e documento de ocupacao = licenciamento municipal (2.1), nao acessibilidade',
           'observacao','o PDF do caderno NAO foi alterado a pedido do usuario; la as duas seguem na secao 2.7')
   where user_id=v_user and question_set_id=qs_27
     and (tags->>'questao_caderno')::int in (152,156);
  get diagnostics n = row_count;
  if n <> 2 then raise exception 'esperava mover 2 questoes, moveu %', n; end if;

  -- 2. move a tentativa da 156 para a sessao de 2.1 (a 152 nao tem tentativa)
  update public.question_attempts qa
     set session_id = ss_21,
         metadata = coalesce(qa.metadata,'{}'::jsonb) || jsonb_build_object('movida_por','migration 0104')
    from public.questions q
   where q.id = qa.question_id and qa.user_id = v_user
     and (q.tags->>'questao_caderno')::int = 156
     and qa.session_id = ss_27;
  get diagnostics n = row_count;
  if n <> 1 then raise exception 'esperava mover 1 tentativa, moveu %', n; end if;

  -- 3. recalcula os dois resultados a partir das tentativas reais
  for n in 1..2 loop
    declare v_ss uuid; v_qs uuid;
    begin
      if n = 1 then v_ss := ss_21; v_qs := qs_21; else v_ss := ss_27; v_qs := qs_27; end if;

      select count(*), count(*) filter (where qa.is_correct), count(*) filter (where not qa.is_correct)
        into t, a, e
        from public.question_attempts qa where qa.session_id = v_ss;

      update public.session_results
         set questions_total = t, correct_total = a, wrong_total = e,
             new_questions = (select count(*) from public.questions q where q.question_set_id = v_qs and q.tags ? 'caderno'),
             score = round(100.0*a/nullif(t,0), 2),
             metadata = coalesce(metadata,'{}'::jsonb) || jsonb_build_object(
               'recalculado_por','migration 0104',
               'motivo','as questoes 152 e 156 mudaram da unidade 2.7 para a 2.1')
       where session_id = v_ss;
    end;
  end loop;

  -- 4. ajusta as notas das duas sessoes
  update public.study_sessions
     set notes = notes || '
[0104] As questoes 152 e 156 foram RECLASSIFICADAS de 2.7 para 2.1: tratam de conclusao de obra, vistoria e
documento que autoriza a ocupacao, que e licenciamento municipal, nao acessibilidade. Em Curitiba o documento
e o CVCO (Decreto 2.397/2023), nao o habite-se, e os criterios de liberacao parcial estao nos arts. 83 a 85.
As duas entram como legislacao_de_curitiba = false. O PDF do caderno nao foi alterado, a pedido do usuario.'
   where id in (ss_21, ss_27);

  -- 5. conferencia
  select count(*) into n from public.questions
   where user_id=v_user and tags ? 'caderno' and tags->>'unidade'='2.1';
  if n <> 22 then raise exception '2.1 deveria ficar com 22 questoes de caderno, tem %', n; end if;

  select count(*) into n from public.questions
   where user_id=v_user and tags ? 'caderno' and tags->>'unidade'='2.7';
  if n <> 4 then raise exception '2.7 deveria ficar com 4 questoes de caderno, tem %', n; end if;

  select sum(questions_total), sum(correct_total) into t, a
    from public.session_results sr
    join public.study_sessions s on s.id = sr.session_id
   where s.metadata->>'origem'='migration 0102';
  if t <> 28 or a <> 23 then
    raise exception 'o total tinha que continuar 23/28, esta %/%', a, t;
  end if;

  raise notice '0104 aplicada: 152 e 156 agora em 2.1; total preservado em 23/28';
end $$;
