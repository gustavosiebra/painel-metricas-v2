-- Exportado em 16/12/2026 de supabase_migrations.schema_migrations (version 20261111234930, name 0108_caderno_de_erros_cobre_todas_as_fontes).
-- O arquivo nao existia no repositorio (auditoria docs/06, D1). Conteudo identico ao aplicado no banco.

-- 0108 — O caderno de erros do painel passa a cobrir TODAS as fontes
--
-- AUTORIZADO pelo usuario em 11/11/2026 ("atualiza tb caderno de erros").
--
-- DEFEITO: a v_erros_simulados, criada na migration 0096, filtra
-- "where q.tags ? 'simulado'". Quando os cadernos entraram (migrations 0102,
-- 0104, 0106 e 0107), os erros deles ficaram DE FORA. Estado antes:
--   v_erros_simulados ... 114  (so simulado)
--   erros de caderno .....  17  (invisiveis no painel)
--   total real ........... 131
-- O arquivo Mapa_de_Estudo.html ja mostrava os 131 porque le a base crua; o
-- painel e que estava defasado. Duas visoes do mesmo dado discordando — o
-- problema que o usuario mandou eliminar.
--
-- O QUE MUDA:
--   v_caderno_de_erros  NOVA. Todos os erros, de qualquer fonte, com a coluna
--                       origem ('simulado' ou 'caderno') e as marcacoes de
--                       procedencia (gabarito_fonte, vale_para_curitiba).
--   v_erros_simulados   RECRIADA como filtro fino sobre a nova, so com
--                       origem='simulado'. Mantem o contrato: os mesmos 114.
--   v_erros_sem_ficha   RECRIADA sobre a nova, entao a lista de trabalho
--                       passa a incluir os erros de caderno.
--
-- As duas precisaram de DROP porque create or replace nao muda a ordem nem o
-- nome das colunas de uma view existente.
-- Nenhum consumidor quebra: o front-end nao referencia nenhuma das duas
-- (conferido no repositorio, zero ocorrencias fora das migrations).
--
-- error_records NAO e tocada. Continua sendo o caderno de erros MANUAL do
-- usuario, com causa, regra, gatilho e anotacao escritos a mao. A decisao de
-- nao despejar erro automatico la esta na migration 0096 e segue valendo.
-- v_erros_sem_ficha e a lista do que falta fichar, nao a ficha.
--
-- QUESTOES EXCLUIDAS do caderno de erros, e por que:
--   anuladas pela banca ...... nao sao erro, o ponto e concedido a todos
--   sem gabarito publicado ... nao da para afirmar que errou
--   deixadas em branco ....... nao foram respondidas
-- Nenhuma das tres gera question_attempt, entao saem naturalmente do join.

drop view if exists public.v_erros_sem_ficha;
drop view if exists public.v_erros_simulados;

create view public.v_caderno_de_erros as
select q.user_id,
       case when q.tags ? 'simulado' then 'simulado' else 'caderno' end as origem,
       (q.tags->>'simulado')::int        as simulado,
       (q.tags->>'questao_caderno')::int as questao_caderno,
       coalesce((q.tags->>'questao')::int, (q.tags->>'questao_caderno')::int) as questao,
       q.tags->>'unidade'                as unidade,
       q.tags->>'prova_origem'           as prova_origem,
       q.tags->>'questao_origem'         as questao_na_prova,
       q.tags->>'gabarito'               as gabarito,
       q.tags->>'marcada'                as marcou,
       (q.tags ? 'marcada')              as tem_letra_marcada,
       (q.tags->>'legislacao_de_curitiba')::boolean as vale_para_curitiba,
       q.tags->>'gabarito_fonte'         as gabarito_fonte,
       qa.attempted_at::date             as feito_em,
       q.id                              as question_id,
       qa.session_id
  from public.questions q
  join public.question_attempts qa on qa.question_id = q.id
 where not qa.is_correct
   and q.tags->>'unidade' <> 'ANULADA'
   and coalesce((q.tags->>'anulada')::boolean, false) = false;

comment on view public.v_caderno_de_erros is
'Todos os erros do usuario, de simulado e de caderno, numa visao so. Ficam fora: questoes anuladas pela banca, sem gabarito publicado e deixadas em branco — nenhuma das tres e erro. A coluna vale_para_curitiba separa a legislacao que transfere da que nao transfere. Os simulados 1 a 4 nao tem a letra marcada registrada. Ver migration 0108.';

create view public.v_erros_simulados as
select * from public.v_caderno_de_erros where origem = 'simulado';

comment on view public.v_erros_simulados is
'Recorte da v_caderno_de_erros so com os erros de simulado. Mantida por compatibilidade com o que foi escrito nas migrations 0096 em diante. Ver migration 0108.';

create view public.v_erros_sem_ficha as
select e.* from public.v_caderno_de_erros e
 where not exists (
   select 1 from public.error_records er
    where er.user_id = e.user_id
      and er.session_id = e.session_id
      and er.status = 'aberto'
      and er.anotacao is not null);

comment on view public.v_erros_sem_ficha is
'Lista de trabalho: erros ainda sem analise escrita em error_records, agora de TODAS as fontes. NAO preenche nada — error_records e manual. Ver migrations 0096 e 0108.';

do $$
declare n_tot int; n_sim int; n_cad int;
begin
  select count(*) into n_tot from public.v_caderno_de_erros;
  select count(*) into n_sim from public.v_caderno_de_erros where origem='simulado';
  select count(*) into n_cad from public.v_caderno_de_erros where origem='caderno';
  raise notice '0108: caderno de erros com % registros (% simulado + % caderno)', n_tot, n_sim, n_cad;
  if n_sim <> 114 then raise exception 'os erros de simulado deveriam continuar 114, sao %', n_sim; end if;
  if n_tot <> 131 then raise exception 'o total deveria ser 131, e %', n_tot; end if;
end $$;
