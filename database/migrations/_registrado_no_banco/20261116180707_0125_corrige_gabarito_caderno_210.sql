-- COPIA DE REFERENCIA do que esta registrado em supabase_migrations.schema_migrations (version 20261116180707, name 0125_corrige_gabarito_caderno_210).
-- NAO aplicar: o arquivo do repositorio e 0125_corrige_gabarito_caderno_210.sql. Ver database/migrations/DIVERGENCIAS.md.

do $$
declare
  v_user uuid := 'b0d56062-0a37-48de-ae34-5aa79be0aa2a';
  n int;
begin
  update public.questions
     set tags = tags || jsonb_build_object('gabarito','B',
           'gabarito_corrigido_por','migration 0125: leitor de gabarito varreu o PDF inteiro e pegou a matriz da q515 (pag 229, 210 -> D); correto B, pag 326 e Decreto 10.947/2022 art 2 V')
   where user_id = v_user and (tags->>'questao_caderno')='210'
     and tags->>'gabarito'='D' and tags->>'marcada'='B';
  get diagnostics n = row_count;
  if n<>1 then raise exception '0125: esperava 1 questao, %', n; end if;

  update public.question_attempts qa set is_correct = true
    from public.questions q
   where q.id=qa.question_id and q.user_id=v_user
     and (q.tags->>'questao_caderno')='210' and qa.is_correct = false;
  get diagnostics n = row_count;
  if n<>1 then raise exception '0125: esperava 1 tentativa, %', n; end if;

  update public.session_results
     set correct_total=47, wrong_total=14, score=77.00
   where id='1b3eb2e6-db95-4fcf-9c84-704c64ee67f5' and correct_total=46 and wrong_total=15;
  get diagnostics n = row_count;
  if n<>1 then raise exception '0125: session_results nao atualizado'; end if;
end $$;
