-- COPIA DE REFERENCIA do que esta registrado em supabase_migrations.schema_migrations (version 20261111145221, name 0094_corrige_dupla_contagem_edital_cobertura).
-- NAO aplicar: o arquivo do repositorio e 0094_corrige_dupla_contagem_edital_cobertura.sql. Ver database/migrations/DIVERGENCIAS.md.

create or replace view public.v_edital_cobertura as
with vinculos as (
  select t.id as topic_id, t.user_id, t.exam_id, t.discipline_id,
         t.name as topico_nome, t."position", t.expected_questions, t.parent_id,
         tqs.question_set_id
    from public.exam_topics t
    left join public.exam_topic_question_sets tqs on tqs.topic_id = t.id
),
compartilhamento as (
  select tqs.question_set_id, t.exam_id, count(distinct tqs.topic_id) as n_topicos
    from public.exam_topic_question_sets tqs
    join public.exam_topics t on t.id = tqs.topic_id
   group by tqs.question_set_id, t.exam_id
),
resultados as (
  select v.topic_id,
         count(distinct v.question_set_id)                                as cadernos_vinculados,
         sum(coalesce(sr.questions_total,0))                              as questoes,
         sum(coalesce(sr.correct_total,0))                                as acertos,
         sum(coalesce(sr.questions_total,0)::numeric
             / greatest(coalesce(c.n_topicos,1),1))                       as questoes_rateadas,
         sum(coalesce(sr.correct_total,0)::numeric
             / greatest(coalesce(c.n_topicos,1),1))                       as acertos_rateados,
         max(coalesce(c.n_topicos,1))                                     as topicos_compartilhando,
         max((ss.occurred_at at time zone 'America/Fortaleza')::date)     as ultimo_estudo
    from vinculos v
    left join compartilhamento c
           on c.question_set_id = v.question_set_id and c.exam_id = v.exam_id
    left join public.study_sessions ss
           on ss.question_set_id = v.question_set_id
          and ss.user_id = v.user_id
          and ss.status = 'ativo'::record_status
          and ss.study_type = any (array['questao'::study_type,'simulado'::study_type,
                                         'prova_oficial'::study_type,'discursiva'::study_type])
    left join public.session_results sr on sr.session_id = ss.id
   group by v.topic_id
)
select t.id as topic_id, t.user_id, t.exam_id, t.discipline_id,
       d.name as disciplina_nome, t.parent_id, t."position",
       t.name as topico_nome, t.expected_questions,
       coalesce(r.cadernos_vinculados,0::bigint) as cadernos_vinculados,
       coalesce(r.questoes,0::bigint)            as questoes,
       coalesce(r.acertos,0::bigint)             as acertos,
       case when coalesce(r.questoes,0::bigint)=0 then null::numeric
            else wilson_lower_bound(r.acertos::integer, r.questoes::integer) end as wilson_pct,
       r.ultimo_estudo,
       case
         when coalesce(r.cadernos_vinculados,0::bigint)=0 then 'sem_caderno'::text
         when coalesce(r.questoes,0::bigint)=0 then 'nao_estudado'::text
         when coalesce(r.questoes,0::bigint)
              < get_user_param(t.user_id,'diagnostico_min_n'::text,to_jsonb(30))::text::integer
              then 'preliminar'::text
         when wilson_lower_bound(r.acertos::integer, r.questoes::integer)
              >= ((get_user_param(t.user_id,'wilson_thresholds'::text,
                   '{"atencao": 60, "consolidado": 80}'::jsonb) ->> 'consolidado')::numeric)
              then 'consolidado'::text
         when wilson_lower_bound(r.acertos::integer, r.questoes::integer)
              >= ((get_user_param(t.user_id,'wilson_thresholds'::text,
                   '{"atencao": 60, "consolidado": 80}'::jsonb) ->> 'atencao')::numeric)
              then 'atencao'::text
         else 'critico'::text
       end as situacao,
       round(coalesce(r.questoes_rateadas,0),1)        as questoes_rateadas,
       round(coalesce(r.acertos_rateados,0),1)         as acertos_rateados,
       coalesce(r.topicos_compartilhando,1)            as topicos_compartilhando,
       (coalesce(r.topicos_compartilhando,1) <= 1)     as cobertura_confiavel
  from public.exam_topics t
  join public.disciplines d on d.id = t.discipline_id
  left join resultados r on r.topic_id = t.id;

comment on view public.v_edital_cobertura is
'Cobertura do edital por topico. ATENCAO: a coluna "questoes" credita o caderno inteiro a cada topico vinculado; quando topicos_compartilhando > 1 ela esta inflada e cobertura_confiavel = false. Use questoes_rateadas/acertos_rateados para somar (rateio igual entre topicos, estimativa). Ver migration 0094.';
