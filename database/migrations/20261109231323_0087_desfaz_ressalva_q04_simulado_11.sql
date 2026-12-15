-- Exportado em 16/12/2026 de supabase_migrations.schema_migrations (version 20261109231323, name 0087_desfaz_ressalva_q04_simulado_11).
-- O arquivo nao existia no repositorio (auditoria docs/06, D1). Conteudo identico ao aplicado no banco.

-- 0087 — Desfaz a ressalva da Q04 do simulado 11: o erro e dele
--
-- Na 0086 registrei a Q04 como "nao atribuivel", porque o enunciado estava
-- truncado no arquivo em disco. O usuario respondeu: "em relacao a questao 04
-- eu tinha acesso ao enunciado, foi erro meu mesmo."
--
-- Logo, a Q04 e erro de conteudo normal e entra no diagnostico. Unidade
-- 1.1.8 Funcoes sintaticas: classificacao de oracao subordinada substantiva.
-- Ele marcou "predicativa reduzida de infinitivo"; a correta e "subjetiva
-- reduzida de infinitivo".
--
-- SEGUNDA VEZ QUE COMETO ESTE ERRO. Na 0076 fiz exatamente isto com a Q01 do
-- simulado 6 — retratei uma conclusao com base em metadado de arquivo sem
-- esperar a resposta dele — e tive de desfazer na 0077. A licao ja estava
-- escrita na 0077: "o arquivo em disco nao prova o que o candidato usou".
-- Repeti mesmo assim. Regra operacional daqui para frente: quando um defeito
-- de material coincidir com um erro, PERGUNTAR antes de registrar ressalva,
-- nunca registrar e perguntar depois.
--
-- EFEITO NO DIAGNOSTICO: LP volta a 4/5 como medida valida. Em 11 simulados,
-- LP acumula 45/55 = 81,8%. Os erros de LP passam a 10, dos quais 4 sao de
-- funcoes sintaticas (1.1.8) — a maior concentracao do bloco.

do $$
declare v_sess uuid;
begin
  select id into v_sess from public.study_sessions
   where user_id='b0d56062-0a37-48de-ae34-5aa79be0aa2a'
     and study_type='simulado' and notes like 'Simulado FAFIPA no 11 %';
  if v_sess is null then raise exception 'simulado 11 nao encontrado'; end if;

  update public.study_sessions
     set metadata = (metadata - 'q04_nao_atribuivel')
       || jsonb_build_object(
          'q04_confirmada_pelo_usuario','ele informou em 09/11 que tinha acesso ao enunciado completo; o erro e dele. Unidade 1.1.8 Funcoes sintaticas: marcou oracao subordinada substantiva PREDICATIVA reduzida de infinitivo, quando a correta e SUBJETIVA reduzida de infinitivo.',
          'erro_meu_repetido','registrei ressalva de "nao atribuivel" com base no arquivo em disco, sem perguntar. Mesmo erro da 0076 com a Q01 do simulado 6, desfeito pela 0077. Regra: quando defeito de material coincidir com erro, PERGUNTAR antes de registrar.'),
         notes = replace(notes,
'RESSALVA NA Q04 — ERRO NAO ATRIBUIVEL A ELE:',
'RESSALVA NA Q04 — RETIRADA EM 09/11 (migration 0087). O usuario informou que tinha acesso ao enunciado
completo; o erro e dele e entra no diagnostico normalmente (1.1.8 Funcoes sintaticas: marcou subordinada
substantiva PREDICATIVA onde e SUBJETIVA, ambas reduzidas de infinitivo). O texto abaixo fica como
registro do defeito do ARQUIVO, que existia, mas nao afetou a resolucao dele:')
   where id = v_sess;
  raise notice 'ressalva da Q04 retirada';
end $$;
