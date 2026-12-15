-- Exportado em 16/12/2026 de supabase_migrations.schema_migrations (version 20261111191326, name 0105_retrata_disciplina_duplicada_0099_0100).
-- O arquivo nao existia no repositorio (auditoria docs/06, D1). Conteudo identico ao aplicado no banco.

-- 0105 — Retratacao: a disciplina "Legislacao Especifica" NAO estava duplicada
--
-- AUTORIZADO pelo usuario em 11/11/2026 ("2. corrija").
--
-- ============================================================
-- O QUE EU AFIRMEI, E ESTA ERRADO
-- ============================================================
-- Ao levantar a estrutura dos cadernos a pedido dele, reportei TRES
-- duplicacoes. A terceira era falsa:
--
--   "a propria disciplina 'Legislacao Especifica' esta duplicada no banco
--    (uma com 28 cadernos, outra com 1)"
--
-- e, pior, concluí a partir disso que a migration 0098 tinha vinculado tudo
-- a duplicata orfa. Escrevi as duas coisas no cabecalho da 0099 ("ALEM DO
-- PROBLEMA DE PROCESSO, a 0098 tinha dois defeitos tecnicos reais: 1.
-- vinculou tudo a disciplina de id d40732c0..., que e uma DUPLICATA orfa")
-- e repeti na 0100 como "CASO 3".
--
-- ============================================================
-- O QUE E VERDADE
-- ============================================================
-- A disciplina d40732c0-90f6-435d-b716-740b3987c037 pertence a OUTRO USUARIO
-- (4af95f4b-5b85-4ef8-912b-c586ed73482b). Nao e duplicata do usuario, nao e
-- orfa, e nao tem relacao nenhuma com a base dele. Apenas tem o mesmo nome.
--
-- A disciplina dele e, e sempre foi, 9c5b311e-c889-4442-bb0b-1a4a9689cccb.
-- A 0098 usou essa, a correta: o filtro era "where user_id = v_user" e so
-- existe uma linha com o user_id dele.
--
-- PROVA ARITMETICA, conferida em 11/11:
--   9c5b311e tinha 28 cadernos com o caderno da 0098 dentro
--   -1 na reversao da 0099 ........................ 27
--   -2 na unificacao da 0100 (Decreto 383 e 2.397) . 25
--   +1 na criacao do caderno de 2.1 pela 0101 ...... 26
--   contagem atual ................................. 26  OK
--
-- Ou seja: o "defeito tecnico 1" da 0098 nao existiu. O que existiu mesmo
-- foi o defeito 2 (as questoes de 2.5 e 2.7 ficaram sob Legislacao
-- Especifica porque as 31 estavam num caderno unico) e, acima de tudo, o
-- problema de PROCESSO: a 0098 foi aplicada sem autorizacao.
--
-- DANO: apenas documental. A 0100 nao mexeu em disciplina nenhuma (o CASO 3
-- era so comentario) e a guarda que escrevi na 0099 — exigir que nada
-- apontasse para a disciplina antes de apagar — impediu que eu deletasse
-- registro de outro usuario. A guarda salvou; o raciocinio que a precedeu
-- nao prestou.
--
-- ERRO DE METODO, o mesmo de sempre: concluí a partir de uma contagem
-- (1 caderno, 1 sessao) sem conferir a coluna user_id que estava na mesma
-- tabela. Afirmei antes de verificar, e ainda gravei a afirmacao em duas
-- migrations. Soma-se a lista: 0076, 0082, 0084, 0087, 0098.
--
-- ESTA MIGRATION NAO ALTERA DADO ALGUM. Registra a retratacao, porque o
-- historico das migrations e a fonte de rastreabilidade do painel e deixar
-- afirmacao falsa nele contamina exatamente o que o usuario mais preza.

do $$
declare
  v_user uuid := 'b0d56062-0a37-48de-ae34-5aa79be0aa2a';
  v_outra uuid := 'd40732c0-90f6-435d-b716-740b3987c037';
  v_dono uuid; n int;
begin
  select user_id into v_dono from public.disciplines where id = v_outra;

  if v_dono is null then
    raise warning 'a disciplina % nao existe mais; retratacao fica registrada assim mesmo', v_outra;
  elsif v_dono = v_user then
    raise exception 'a disciplina % E do usuario; esta retratacao estaria errada', v_outra;
  else
    raise notice 'confirmado: a disciplina % pertence ao usuario %, nao ao Gustavo', v_outra, v_dono;
  end if;

  select count(*) into n from public.disciplines
   where name = 'Legislação Específica' and user_id = v_user;
  if n <> 1 then
    raise exception 'o usuario deveria ter exatamente 1 disciplina Legislacao Especifica, tem %', n;
  end if;

  update public.exams
     set metadata = coalesce(metadata,'{}'::jsonb) || jsonb_build_object(
       'retratacao_0105', jsonb_build_object(
         'registrada_em','2026-11-11',
         'o_que_foi_afirmado','que a disciplina Legislacao Especifica estava duplicada na base do usuario e que a migration 0098 usou a duplicata orfa',
         'onde','cabecalho da migration 0099 e CASO 3 da migration 0100',
         'o_que_e_verdade','a segunda Legislacao Especifica pertence a outro usuario (4af95f4b-5b85-4ef8-912b-c586ed73482b). Nao e duplicata, nao e orfa. A 0098 usou a disciplina correta 9c5b311e desde o inicio.',
         'dano','apenas documental; nenhum dado foi alterado indevidamente',
         'erro_de_metodo','conclui a partir de uma contagem sem conferir a coluna user_id da mesma tabela, e gravei a afirmacao em duas migrations antes de verificar',
         'duplicacoes_que_eram_reais','Decreto 383 (dois cadernos, ano errado) e Decreto 2.397 (dois cadernos) — ambas resolvidas pela 0100'))
   where user_id = v_user and name = 'Prefeitura de Curitiba 2026';

  raise notice '0105: retratacao registrada';
end $$;
