-- Exportado em 16/12/2026 de supabase_migrations.schema_migrations (version 20261112181224, name 0111_resolve_gabaritos_ausentes_do_caderno).
-- O arquivo nao existia no repositorio (auditoria docs/06, D1). Conteudo identico ao aplicado no banco.

-- 0111 — Resolve os gabaritos que a banca nunca publicou, e reclassifica 069/070
--
-- AUTORIZADO pelo usuario em 12/11/2026 ("sim" as duas perguntas).
--
-- O caderno tem 39 questoes de Conhecimentos Especificos marcadas "?" porque
-- a banca nunca publicou gabarito definitivo: Medianeira (20), Grandes Rios
-- (15) e Campo Largo 2020 (4). Ate aqui elas ficavam fora do denominador.
-- Determinei 33 delas por analise contra a norma ou a lei citada no proprio
-- enunciado. Seis ficam em aberto. A chave completa, com a base de cada uma
-- e o nivel de confianca, esta em FAFIPA/_mapa/gabaritos_determinados.json.
--
-- ESTA MIGRATION so mexe nas 8 que ele JA RESPONDEU. As outras 25 resolvidas
-- ficam na chave em disco, para quando ele fizer aqueles blocos.
--
-- ============================================================
-- AS 8 QUE ENTRAM NO PLACAR
-- ============================================================
--   013  A  (media) marcou C  ERROU   Alvara de Aprovacao nao cobre demolicao
--   014  A  (alta)  marcou A  acertou Alvara de Execucao para implantar loteamento
--   030  B  (alta)  marcou B  acertou cessao do direito de construir nao e sancao
--   069  B  (alta)  marcou E  ERROU   CONFEA 1.025/2009 art. 21, II
--   070  A  (alta)  marcou D  ERROU   CONFEA 1.025/2009 art. 10, I
--   073  C  (alta)  marcou B  ERROU   argamassa cheia preenche os vazios
--   076  A  (alta)  marcou A  acertou pergula = caramanchao
--   152  C  (media) marcou D  ERROU   habitabilidade = garantir seguranca
--   -> 3 acertos e 5 erros em 8 questoes que antes nao contavam
--
-- ============================================================
-- RECLASSIFICACAO: 069 e 070 nao sao 2.2
-- ============================================================
-- As duas tratam de ART e acervo tecnico (Resolucao CONFEA 1.025/2009), que e
-- 2.10 Avaliacoes, Pericias e Documentacao Tecnica, item 2.10.6 do edital.
-- O caderno as colocou na secao de Materiais e Tecnicas. Terceira vez que
-- aparece erro de secao do caderno (ver migrations 0104 e 0106).
-- O PDF do caderno NAO e alterado, pela instrucao permanente do usuario.
--
-- RESSALVA SOBRE A NORMA: a Resolucao 1.025/2009 foi REVOGADA pela 1.137/2023.
-- As questoes 069, 070 e 192 cobram norma revogada. O que transfere para
-- 06/12 e o conceito de que baixa, cancelamento e nulidade sao institutos
-- distintos, nao os numeros de artigo.
--
-- ============================================================
-- NIVEIS DE CONFIANCA, e por que isso importa
-- ============================================================
-- alta  = texto literal da norma ou lei, conferido na fonte (NBR 6118:2026,
--         NBR 9649, NBR 14653-1, NBR 10004, Lei 8.666, Resolucao CONFEA)
-- media = deducao tecnica ou eliminacao, sem texto literal disponivel
-- Das 8 acima, 6 sao alta e 2 (013 e 152) sao media. Nenhuma e chute: as que
-- eu nao consegui fundamentar ficaram EM ABERTO e continuam fora do placar.
--
-- AS 6 QUE FICAM EM ABERTO, e o motivo:
--   167  alternativas de nomenclatura sem fonte normativa localizada
--   185  duas alternativas geometricamente defensaveis para fissuras de canto
--   240  'principal', 'tronco' e 'mestra' sao sinonimos na bibliografia e a
--        prova oferece os tres; a NBR 12218 da pasta esta digitalizada sem
--        camada de texto
--   241  depende do Codigo de Obras de Medianeira, nao localizado
--   mais as 2 de legislacao municipal pura que nao transferem para Curitiba
-- Preferi deixar em aberto a preencher por deducao fraca.

do $$
declare
  v_user uuid := 'b0d56062-0a37-48de-ae34-5aa79be0aa2a';
  qs_210 uuid; ss_210 uuid; rq record; n int := 0; v_qid uuid; v_sess uuid;
begin
  if exists (select 1 from public.questions q
              where q.user_id=v_user and q.tags ? 'caderno'
                and (q.tags->>'questao_caderno')::int in (13,14,30,69,70,73,76,152)
                and q.tags ? 'gabarito') then
    raise notice '0111 ja aplicada; nada a fazer'; return;
  end if;

  create temp table _g(qn int, gab text, conf text, ok boolean, un text, base text) on commit drop;
  insert into _g values
   ( 13,'A','media',false,'2.1', 'Alvara de Aprovacao e para projeto; demolicao tem licenca propria'),
   ( 14,'A','alta' ,true ,'2.1', 'rito padrao de loteamento: alvara de EXECUCAO das obras de infraestrutura'),
   ( 30,'B','alta' ,true ,'2.1', 'cessao do direito de construir nao e sancao, e instrumento urbanistico'),
   ( 69,'B','alta' ,false,'2.10','Resolucao CONFEA 1.025/2009, art. 21, II: cancelamento quando o contrato nao for executado'),
   ( 70,'A','alta' ,false,'2.10','Resolucao CONFEA 1.025/2009, art. 10, I: ART complementar nos casos I e IV'),
   ( 73,'C','alta' ,false,'2.2', 'argamassa cheia: a pasta preenche exatamente os vazios do agregado'),
   ( 76,'A','alta' ,true ,'2.2', 'pergula e caramanchao sao sinonimos'),
   (152,'C','media',false,'2.1', 'habitabilidade = garantir seguranca a usuarios e a populacao indiretamente afetada');

  for rq in select * from _g order by qn loop
    select q.id into v_qid from public.questions q
     where q.user_id=v_user and q.tags ? 'caderno'
       and (q.tags->>'questao_caderno')::int = rq.qn;
    if v_qid is null then raise exception 'questao de caderno % nao encontrada', rq.qn; end if;

    -- 069 e 070 mudam de caderno: 2.2 -> 2.10
    if rq.qn in (69,70) then
      select id into qs_210 from public.question_sets
       where user_id=v_user and metadata->>'tipo'='mesclado_por_unidade'
         and metadata->>'unidade_edital'='2.10';
      update public.questions set question_set_id = qs_210 where id = v_qid;
    end if;

    update public.questions
       set tags = (tags - 'sem_gabarito_publicado')
                  || jsonb_build_object(
                       'gabarito', rq.gab,
                       'unidade', rq.un,
                       'gabarito_fonte', rq.base,
                       'gabarito_confianca', rq.conf,
                       'gabarito_determinado','nao publicado pela banca; determinado por analise em 12/11/2026 (migration 0111)'),
           metadata = coalesce(metadata,'{}'::jsonb) || jsonb_build_object(
                       'gabarito_resolvido_por','migration 0111')
     where id = v_qid;

    -- a tentativa passa a contar
    select s.id into v_sess from public.study_sessions s
     join public.questions q on q.question_set_id = s.question_set_id
     where q.id = v_qid and s.metadata->>'caderno'='FAFIPA'
     order by s.occurred_at limit 1;

    insert into public.question_attempts(user_id, question_id, session_id, attempted_at,
                                         contact_type, is_correct, metadata)
    select v_user, v_qid, s.id, s.occurred_at, 'primeira_tentativa', rq.ok,
           jsonb_build_object('carregado_por','migration 0111',
             'observacao','gabarito determinado por analise, nao publicado pela banca')
      from public.study_sessions s
     where s.user_id = v_user and s.metadata->>'caderno'='FAFIPA'
       and s.metadata->'sem_gabarito' @> to_jsonb(rq.qn)
     limit 1;
    n := n + 1;
  end loop;

  if n <> 8 then raise exception 'esperava tratar 8 questoes, tratei %', n; end if;

  -- recalcula todos os session_results dos cadernos FAFIPA
  update public.session_results sr
     set questions_total = x.t, correct_total = x.a, wrong_total = x.e,
         score = round(100.0*x.a/nullif(x.t,0),2),
         metadata = coalesce(sr.metadata,'{}'::jsonb) || jsonb_build_object(
           'recalculado_por','migration 0111',
           'motivo','entraram as questoes cujo gabarito foi determinado por analise')
    from (select qa.session_id sid, count(*) t, count(*) filter (where qa.is_correct) a,
                 count(*) filter (where not qa.is_correct) e
            from public.question_attempts qa group by qa.session_id) x
   where sr.session_id = x.sid
     and exists (select 1 from public.study_sessions s
                  where s.id = sr.session_id and s.metadata->>'caderno'='FAFIPA');

  raise notice '0111: 8 questoes resolvidas e contabilizadas';
end $$;
