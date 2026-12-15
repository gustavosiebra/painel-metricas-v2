-- Exportado em 16/12/2026 de supabase_migrations.schema_migrations (version 20261111185751, name 0103_move_caderno_2_11_para_pnfl).
-- O arquivo nao existia no repositorio (auditoria docs/06, D1). Conteudo identico ao aplicado no banco.

-- 0103 — Move o caderno da unidade 2.11 de Direito Administrativo para PNFL
--
-- AUTORIZADO pelo usuario em 11/11/2026: "14133 pode ficar em PNFL, acho que
-- fica melhor". Respondendo a pergunta que eu deixei no fim da 0101, onde
-- avisei que o mapeamento disciplina -> unidade era ESCOLHA minha e nao dado.
--
-- O QUE MUDA: a unidade 2.11 (Licitacoes e Contratos de Obras e Servicos de
-- Engenharia, Lei Federal 14.133/2021) sai de Direito Administrativo e passa
-- para PNFL, disciplina em que ele ja acumula 28 sessoes. Fica coerente com o
-- lugar onde ele ja estuda a materia; Direito Administrativo e disciplina
-- global com 241 cadernos e so este dele.
--
-- ESCOPO: muda o discipline_id do caderno e das sessoes vinculadas a ele.
-- Nao mexe em questao, tentativa, resultado nem em nenhuma outra unidade.
-- Hoje o caderno de 2.11 ainda nao tem sessao: a sessao de 11/11 cobriu so
-- 2.1, 2.5 e 2.7. O update de sessoes fica no script por seguranca, caso
-- esta migration seja reaplicada depois de o caderno ja ter uso.
--
-- SEGUE EM ABERTO, nao tocado aqui: a unidade 2.5 esta em Obras Hidricas, mas
-- os subitens 2.5.11 e 2.5.12 (estradas de rodagem e vias publicas, obras de
-- infraestrutura urbana) encaixariam melhor em Obras Rodoviarias. O usuario
-- ainda nao se manifestou sobre esse ponto.

do $$
declare
  v_user uuid := 'b0d56062-0a37-48de-ae34-5aa79be0aa2a';
  d_pnfl uuid := '0b88ae96-52c2-44e5-aadf-e6bd54d7091f';  -- PNFL
  d_dad  uuid := 'da477c41-15d7-42e6-977b-03523dee40f8';  -- Direito Administrativo
  v_qs uuid; n_s int;
begin
  select id into v_qs from public.question_sets
   where user_id = v_user
     and metadata->>'tipo' = 'mesclado_por_unidade'
     and metadata->>'unidade_edital' = '2.11';
  if v_qs is null then raise exception 'caderno da unidade 2.11 nao encontrado'; end if;

  update public.question_sets
     set discipline_id = d_pnfl,
         metadata = coalesce(metadata,'{}'::jsonb) || jsonb_build_object(
           'disciplina_alterada_em','2026-11-11',
           'migration','0103',
           'de','Direito Administrativo',
           'para','PNFL',
           'motivo','escolha do usuario: e onde ele ja estuda a materia (28 sessoes)')
   where id = v_qs;

  update public.study_sessions
     set discipline_id = d_pnfl
   where user_id = v_user and question_set_id = v_qs and discipline_id = d_dad;
  get diagnostics n_s = row_count;

  if (select discipline_id from public.question_sets where id = v_qs) <> d_pnfl then
    raise exception 'o caderno de 2.11 nao ficou em PNFL';
  end if;

  raise notice '0103: caderno 2.11 movido para PNFL; % sessoes atualizadas', n_s;
end $$;
