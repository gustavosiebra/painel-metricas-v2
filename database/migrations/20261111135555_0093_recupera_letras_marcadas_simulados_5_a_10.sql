-- Exportado em 16/12/2026 de supabase_migrations.schema_migrations (version 20261111135555, name 0093_recupera_letras_marcadas_simulados_5_a_10).
-- O arquivo nao existia no repositorio (auditoria docs/06, D1). Conteudo identico ao aplicado no banco.

-- 0093 — Recupera as letras marcadas dos simulados 5 a 10
--
-- Na 0080 registrei como falha minha nao ter gravado a alternativa marcada, so
-- o numero da questao errada, o que impedia reconstruir o MECANISMO do erro.
-- As letras estao nas mensagens do usuario e foram recuperadas do historico,
-- ja com as correcoes que ele fez no momento do reporte:
--   #6 Q17 corrigida de "a" para B pelo proprio usuario
--   #9 Q17 corrigida de "d" para B e Q35 de "c" para B
--   #10 Q24 removida da lista pela 0081 (gabarito definitivo B — ele acertou)
--   #6 Q30 removida da lista pela 0082 (questao anulada pela banca)
--
-- COBERTURA APOS ESTA MIGRATION: simulados 5 a 12 com letra marcada,
-- 77 de 114 erros. Os simulados 1 a 4 (37 erros) seguem so com o numero da
-- questao; as letras nao existem no historico.

do $$
declare
  v_user uuid := 'b0d56062-0a37-48de-ae34-5aa79be0aa2a';
  dados jsonb := jsonb_build_object(
    '5',  jsonb_build_object('4','D','5','B','22','E','23','D','27','D','28','E','38','E','39','A'),
    '6',  jsonb_build_object('1','E','3','D','14','A','17','B','21','D','23','A','24','C','34','B','37','B','39','A'),
    '7',  jsonb_build_object('5','C','8','E','15','C','17','A','19','A','23','E','24','B','26','E','29','E','36','D','37','E','38','D'),
    '8',  jsonb_build_object('4','B','11','B','15','B','17','C','18','E','22','E','25','E','27','E','31','B','33','A','36','B','38','C'),
    '9',  jsonb_build_object('17','B','18','E','25','C','29','C','30','D','31','D','35','B','40','D'),
    '10', jsonb_build_object('8','A','14','D','20','A','28','D','37','E','39','D','40','E'));
  k text;
begin
  for k in select jsonb_object_keys(dados) loop
    update public.study_sessions
       set metadata = metadata || jsonb_build_object(
             'marcadas', dados->k,
             'marcadas_origem','recuperadas do historico da conversa em 11/11/2026 (migration 0093), com as correcoes feitas pelo usuario no momento do reporte')
     where user_id=v_user and study_type='simulado'
       and notes like ('Simulado FAFIPA no '||k||' %');
  end loop;
  raise notice 'letras recuperadas para os simulados 5 a 10';
end $$;
