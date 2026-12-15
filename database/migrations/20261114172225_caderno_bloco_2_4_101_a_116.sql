-- Exportado em 16/12/2026 de supabase_migrations.schema_migrations (version 20261114172225, name caderno_bloco_2_4_101_a_116).
-- O arquivo nao existia no repositorio (auditoria docs/06, D1). Conteudo identico ao aplicado no banco.

-- 0119 — Bloco 2.4 do caderno (101-116): a sessao existia, as questoes nao
--
-- ERRO MEU. Em 13/11 o usuario registrou ele mesmo, no painel:
--   study_type 'questao', 19 min, conjunto "Topicos Mesclados — 2.4",
--   session_results 16 questoes / 10 acertos / 6 erros,
--   notes "errei: 102-b;103-b;109-d/110-e;113-x;115-c"
--   + correcao_ativa de 20 min na mesma unidade.
--
-- Mas a sessao tinha ZERO question_attempts. v_questoes_por_unidade e o
-- Mapa leem a camada de questoes/tentativas, nao session_results. Por isso a
-- 2.4 aparecia com "caderno —" e eu reportei a unidade como nao medida no
-- caderno, duas vezes, depois de ter listado essas mesmas sessoes na
-- investigacao da 0116 sem ler o que estava escrito nelas.
--
-- Eu venho cobrando dele rastreabilidade e conferi so metade do caminho.
--
-- ESTA MIGRATION cria as 16 questoes 101-116 e suas tentativas, ligadas a
-- sessao que JA EXISTE (3b705bec-7ebd-4725-b152-d644bc6e997c). Nao cria sessao
-- nova e nao altera session_results, que ja estava certo.
--
-- Letras: so tenho as que ele marcou nos 6 erros. Os gabaritos oficiais desses
-- 6 nao estao na folha, entao ficam nulos; a 113 recebe o determinado na 0111
-- (D, peso especifico aparente 0,006/0,008 = 0,75). "113-x" = em branco.
--
-- ALERTA: 109, 110 e 115 NAO SAO GEOLOGIA. Sao estatuto de servidores de
-- Douradina e plano de carreira de Presidente Castelo Branco, parte do
-- vazamento mapeado na 0113, que ele mandou deixar como esta. Marcadas com
-- tags.lei_municipal_alheia. Descontando as tres, a geologia real e 10/13.
do $$
declare
  v_user uuid := 'b0d56062-0a37-48de-ae34-5aa79be0aa2a';
  v_sess uuid := '3b705bec-7ebd-4725-b152-d644bc6e997c';
  v_set  uuid := '785255cd-8e56-4844-acfb-f014e1c265a2';  -- Topicos Mesclados 2.4
  v_q uuid; r record; n_tot int := 0; n_ok int := 0;
begin
  if not exists (select 1 from public.study_sessions where id=v_sess and user_id=v_user) then
    raise exception '0119: sessao de 2.4 de 13/11 nao encontrada';
  end if;
  if exists (select 1 from public.question_attempts where session_id=v_sess) then
    raise exception '0119: a sessao ja tem tentativas';
  end if;

  for r in select * from (values
      (101,null,true ),(102,'B', false),(103,'B', false),(104,null,true ),
      (105,null,true ),(106,null,true ),(107,null,true ),(108,null,true ),
      (109,'D', false),(110,'E', false),(111,null,true ),(112,null,true ),
      (113,null,false),(114,null,true ),(115,'C', false),(116,null,true )
    ) as t(q, marc, ok)
  loop
    select id into v_q from public.questions
     where user_id=v_user and tags ? 'questao_caderno' and (tags->>'questao_caderno')::int=r.q;
    if v_q is null then
      insert into public.questions(user_id, question_set_id, external_id, year, tags)
      values (v_user, v_set, 'FAFIPA-CAD-'||lpad(r.q::text,3,'0'), 2026,
        jsonb_strip_nulls(jsonb_build_object(
          'caderno','FAFIPA','questao_caderno',r.q,'unidade','2.4',
          'prova_origem','CADERNO FAFIPA','marcada', r.marc))
        || case when r.q = 113
             then jsonb_build_object('gabarito','D','gabarito_determinado','D',
                  'gabarito_confianca','alta',
                  'gabarito_fonte','sem gabarito oficial; determinado na 0111: peso especifico aparente = 0,006/0,008 = 0,75',
                  'nota','deixada em branco na folha ("113-x")')
             else '{}'::jsonb end
        || case when r.q in (109,110,115)
             then jsonb_build_object('lei_municipal_alheia',true,
                  'nota','NAO e geologia: estatuto de servidores de Douradina (109,110) / plano de carreira de Presidente Castelo Branco (115). Ver migration 0113')
             else '{}'::jsonb end)
      returning id into v_q;
    end if;

    insert into public.question_attempts(user_id, question_id, session_id, attempted_at,
                                         is_correct, contact_type)
    values (v_user, v_q, v_sess, '2026-11-13 12:00:00-03', r.ok, 'primeira_tentativa');
    n_tot := n_tot + 1;
    if r.ok then n_ok := n_ok + 1; end if;
  end loop;

  if n_tot <> 16 then raise exception '0119: esperava 16, inseri %', n_tot; end if;
  if n_ok  <> 10 then raise exception '0119: esperava 10 acertos, contei %', n_ok; end if;
  raise notice '0119 ok';
end $$;
