-- Exportado em 16/12/2026 de supabase_migrations.schema_migrations (version 20261110012158, name 0090_ressalva_q20_simulado_11_curva_s).
-- O arquivo nao existia no repositorio (auditoria docs/06, D1). Conteudo identico ao aplicado no banco.

-- 0090 — Q20 do simulado 11 (Curva S): gabarito da banca tecnicamente errado
--
-- O usuario pediu conferencia do gabarito. Conferido: a banca diz E, e e o
-- gabarito DEFINITIVO, ja pos-recursos (SESA PR, PROVA 2, questao 52 — a mesma
-- versao que bateu 16/16 com o material na migration 0082). Nao ha divergencia
-- de extracao: o valor esta certo.
--
-- O PROBLEMA E O MERITO DA ALTERNATIVA.
--
-- Convencao da Curva S: eixo X = tempo, eixo Y = percentual acumulado de
-- avanco. Se o realizado esta abaixo do planejado num instante t, e preciso
-- MAIS tempo para atingir o mesmo percentual, logo a curva realizada fica a
-- DIREITA da planejada.
--   deslocamento a DIREITA  -> projeto ATRASADO
--   deslocamento a ESQUERDA -> projeto ADIANTADO
--
-- A alternativa E afirma o inverso: "se o deslocamento for para a esquerda,
-- significa projeto atrasado e, se for para a direita, significa projeto
-- adiantado". Esta invertida.
--
-- As outras quatro tambem estao erradas:
--   A) analise horizontal mede qualidade tecnica — nao, mede prazo
--   B) esquerda = equipe ociosa — nao, esquerda = adiantado
--   C) desvio obriga a descartar a linha de base — nao obriga
--   D) deslocamento horizontal indica orcamento — orcamento e o eixo vertical
-- Ou seja: cinco alternativas erradas. A E e a unica que trata de prazo no eixo
-- certo, so que com os sentidos trocados. E questao anulavel que a banca manteve.
--
-- ============================================================
-- EFEITO NO REGISTRO
-- ============================================================
-- NOTA: inalterada, 28/40 e 56 pontos. O usuario determinou que erro nao se
-- desconta, e na prova real valeria o gabarito da banca de qualquer forma.
--
-- DIAGNOSTICO: a Q20 NAO entra como erro de conhecimento na unidade 2.8.
-- Ele marcou B. Tanto B quanto E estao erradas, mas marcar B em vez de E
-- mostra que ele tambem nao aceitou a inversao — errou na direcao de quem
-- conhece o conceito, nao de quem o ignora.
--   2.8 no simulado 11 ...... era 1/2, passa a 1/1 para fins de diagnostico
--   2.8 acumulado ........... era 27/33 (81,8%), passa a 27/32 (84,4%)
--
-- TERCEIRO CASO DA SERIE em que o gabarito da banca nao reflete conhecimento:
--   #10 Q24 ... banca mudou o gabarito em recurso e ele estava certo (0081)
--   #11 Q09, Q17 e outras 15 ... anuladas pela banca (0082)
--   #11 Q20 ... gabarito definitivo tecnicamente invertido (esta migration)
--
-- LICAO PARA 06/12, registrada: se cair Curva S com o gabarito preliminar
-- invertido, e recurso com fundamento. O argumento e direto — deslocamento
-- horizontal a direita indica atraso porque o mesmo avanco acumulado e atingido
-- mais tarde. Anotar o raciocinio na folha de rascunho, nao so a letra.

do $$
declare v_sess uuid;
begin
  select id into v_sess from public.study_sessions
   where user_id='b0d56062-0a37-48de-ae34-5aa79be0aa2a'
     and study_type='simulado' and notes like 'Simulado FAFIPA no 11 %';
  if v_sess is null then raise exception 'simulado 11 nao encontrado'; end if;
  if (select metadata ? 'q20_gabarito_contestado' from public.study_sessions where id=v_sess) then
    raise notice 'ressalva da Q20 ja registrada'; return;
  end if;

  update public.study_sessions
     set metadata = metadata || jsonb_build_object(
       'q20_gabarito_contestado', jsonb_build_object(
         'origem','SESA PR, PROVA 2, questao 52',
         'gabarito_da_banca','E (definitivo, pos-recursos)',
         'marcou','B',
         'problema','a alternativa E inverte a convencao da Curva S: deslocamento a direita indica ATRASO (mesmo avanco acumulado atingido mais tarde) e a esquerda indica ADIANTAMENTO. A E afirma o contrario.',
         'as_outras','A confunde analise horizontal com qualidade; B diz que esquerda e ociosidade; C manda descartar a linha de base; D troca o eixo horizontal pelo orcamento. Cinco alternativas erradas.',
         'efeito_na_nota','nenhum — 28/40 mantido pela regra de nao descontar',
         'efeito_no_diagnostico','a Q20 sai do computo de conhecimento da unidade 2.8; marcar B em vez de E indica que ele tambem rejeitou a inversao'),
       'por_unidade_edital_diagnostico', jsonb_build_object(
         '2.1','1/1','2.2','3/4','2.3','1/4','2.4','2/3','2.5','0/0','2.6','2/3',
         '2.7','1/4','2.8','1/1','2.9','0/0','2.10','0/0','2.11','3/4',
         'nota','2.8 passa de 1/2 para 1/1: a Q20 foi excluida por gabarito tecnicamente invertido'),
       'acumulado_por_unidade_diagnostico', jsonb_build_object(
         '2.1','19/22','2.2','31/43','2.3','18/29','2.4','23/32','2.5','5/6','2.6','34/47',
         '2.7','7/18','2.8','27/32','2.9','22/32','2.10','13/19','2.11','35/43'),
       'licao_recurso_curva_s','se cair Curva S com gabarito invertido em 06/12, e recurso com fundamento: deslocamento horizontal a direita = atraso. Anotar o raciocinio na folha, nao so a letra.')
   where id = v_sess;

  update public.study_sessions
     set notes = notes || '

=== RESSALVA NA Q20, 09/11 (migration 0090) ===
Gabarito da banca E, definitivo e pos-recursos (SESA PR, PROVA 2, q52) — a extracao esta correta.
Mas a alternativa E INVERTE a convencao da Curva S: deslocamento horizontal a DIREITA indica ATRASO,
porque o mesmo avanco acumulado e atingido mais tarde; a ESQUERDA indica adiantamento. As outras quatro
tambem estao erradas (A troca prazo por qualidade, B chama esquerda de ociosidade, C manda descartar a
linha de base, D troca o eixo horizontal pelo orcamento). Questao anulavel que a banca manteve.
NOTA MANTIDA em 28/40. Para DIAGNOSTICO a Q20 sai da unidade 2.8, que passa de 1/2 para 1/1 neste
simulado e de 27/33 para 27/32 no acumulado. Ele marcou B: errou na direcao de quem conhece o conceito.'
   where id = v_sess;
  raise notice 'ressalva da Q20 registrada';
end $$;
