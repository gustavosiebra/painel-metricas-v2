-- 19/12/2026: treino de discursiva NBASP 100 / tipos de auditoria (Sensei S01, padrao CEBRASPE, TCE-MG).
-- Nota 6,5 = estimativa do assistente com os quesitos do Sensei como proxy da mascara (FCC nao divulga mascara; corte: media >= 6,00, item 11.6).
-- Duracao informada pelo usuario: 1h09 = 69 min. Imagem: 07_material_apoio/Discursiva/Discursiva - NBASP 100.jpeg
with s as (
  insert into study_sessions (user_id, occurred_at, exam_id, discipline_id, question_set_id, study_type, duration_minutes, notes, metadata, board_id, status)
  select 'b0d56062-0a37-48de-ae34-5aa79be0aa2a', timestamptz '2026-12-19 19:00:00+00',
         '5cec16fa-6125-488b-83ad-3d4fda27366f', '04324d90-d6fc-4af7-9321-efcf131280f7', '904844c5-21e9-498a-a51c-88d8cf7f9701',
         'discursiva', 69,
         E'DISCURSIVA NBASP 100 / TIPOS DE AUDITORIA (Sensei S01, padrao CEBRASPE, TCE/Alfa). 69 min, 25 de 30 linhas. Nota estimada 6,5 de 10 (faixa 6,0 a 7,5); corte FCC: media >= 6,00 (11.6). Estimativa minha, quesitos Sensei como proxy.\n' ||
         E'ACERTOU: (A) 3 tipos corretos (I financeira, II operacional, III conformidade) com conceitos certos (4 E da operacional; leis e normas na conformidade). (B) citou as 3 partes; Executivo como parte responsavel; Legislativo e populacao como usuarios. (C) enquadramento certo: financeira = certificacao, operacional = relatorio direto, conformidade = ambos (ISSAI 100, itens 30 ss). 3 paragrafos, texto articulado, ortografia sem erro.\n' ||
         E'ERROU/FALTOU: (1) PARTES: nao disse QUEM e o auditor (Tribunal de Contas, controle externo); descreveu atributos (independencia, zelo) em vez de identificar; nao nomeou a Secretaria de Saude. ' ||
         E'(2) Escreveu "relatorio de auditoria interna": o caso e auditoria externa/governamental; frase ficou inacabada. ' ||
         E'(3) CERTIFICACAO: "orgao envia a documentacao" e impreciso; a parte responsavel MENSURA o objeto e o auditor conclui sobre essa informacao; no relatorio direto o auditor mensura. ' ||
         E'(4) CONFORMIDADE: "estabelece a fiscalizacao por meio de leis" inverte; verifica o atendimento a criterios (leis, normas). ' ||
         E'(5) ESTRUTURA: sem titulo, sem conclusao e sem encaminhamento; sobraram 5 linhas. ' ||
         E'(6) REDACAO: "Em I," telegrafico; "envolvimento na auditoria do auditor" redundante; letras r/m e a/e ambiguas em "ocorre" e "levantar" na foto.\n' ||
         E'MELHORAR: responder cada parte pela formula "parte -> quem e no caso"; 1 frase de definicao + 1 de enquadramento por item; fechar com 1 frase de conclusao; reler procurando frase sem predicado; usar as 30 linhas.\n' ||
         E'PADRAO NAS 2 DISCURSIVAS (PERT-CPM e esta): (a) omite 1 subitem pedido (folga; quem e o auditor); (b) define com termo impreciso (menor folga; auditoria interna; estabelece); (c) sem fecho/estrutura. Checklist antes de entregar: 1 verbo do enunciado = 1 frase; conferir termo-chave contra a norma; fechar.',
         '{"origem":"Sensei - Discursiva-S01 NBASP 100","padrao_banca":"CEBRASPE","nota_estimada":6.5,"faixa":[6.0,7.5],"duracao_informada":true,"linhas_usadas":25,"linhas_max":30,"quesitos":{"estrutura":{"max":1.0,"est":0.25},"A_tipos":{"max":3.0,"est":2.75},"B_partes":{"max":3.0,"est":1.5},"C_certificacao_relatorio_direto":{"max":3.0,"est":2.75}},"padroes":["omite_subitem","termo_impreciso","sem_fecho"],"imagem":"07_material_apoio/Discursiva/Discursiva - NBASP 100.jpeg"}'::jsonb,
         '3c75d5c7-f6fe-4c10-81e3-1cadc7a85679', 'ativo'
  where not exists (select 1 from study_sessions where study_type='discursiva' and occurred_at::date='2026-12-19' and question_set_id='904844c5-21e9-498a-a51c-88d8cf7f9701')
  returning id
), r as (
  insert into session_results (user_id, session_id, questions_total, correct_total, wrong_total, new_questions, review_questions, score, score_is_estimate, metadata)
  select 'b0d56062-0a37-48de-ae34-5aa79be0aa2a', s.id, 0, 0, 0, 0, 0, 65, true, '{"escala":"0-100 (6,5 de 10)"}'::jsonb from s
  returning session_id
)
insert into error_records (user_id, session_id, discipline_id, question_set_id, board_id, subtema, resultado, tipo, causa, regra, gatilho, anotacao, status)
select 'b0d56062-0a37-48de-ae34-5aa79be0aa2a', s.id, '04324d90-d6fc-4af7-9321-efcf131280f7', '904844c5-21e9-498a-a51c-88d8cf7f9701', '3c75d5c7-f6fe-4c10-81e3-1cadc7a85679', v.subtema, 'errada', v.tipo, v.causa, v.regra, v.gatilho, 'Discursiva NBASP 100 de 19/12/2026 (Sensei S01).', 'aberto'
from s, (values
 ('Tres partes: quem e o auditor', 'T4', 'Descreveu atributos do auditor em vez de identificar quem e (Tribunal de Contas); nao nomeou a Secretaria de Saude; escreveu auditoria interna.', 'NBASP 100/ISSAI 100 item 25: auditor = instituicao de controle externo (Tribunal de Contas); parte responsavel = Executivo/gestores da Secretaria; usuarios previstos = Legislativo e sociedade. Responder "parte -> quem e no caso".', 'Pediu correlacionar com a estrutura do estado: nomear o ente.'),
 ('Auditoria governamental x interna', 'T2', 'Escreveu "relatorio de auditoria interna" em caso de auditoria externa do TCE.', 'Auditoria governamental/externa (TCE, controle externo) difere de auditoria interna (dentro do proprio ente).', 'Ver quem audita: TCE = externa.'),
 ('Certificacao x relatorio direto: quem mensura', 'T2', 'Disse que o orgao envia documentacao; omitiu que a parte responsavel mensura o objeto.', 'ISSAI 100 itens 30 ss: certificacao = parte responsavel mensura, auditor conclui; relatorio direto = auditor mensura. Financeira sempre certificacao; operacional normalmente relatorio direto; conformidade uma, outra ou ambas.', 'Perguntar: quem mensura o objeto?'),
 ('Conceito de auditoria de conformidade', 'T2', 'Escreveu "estabelece a fiscalizacao por meio de leis e normas".', 'Conformidade = verifica se o objeto atende a criterios (leis, normas, regulamentos); a lei e o criterio, nao o meio de fiscalizar.', 'Conformidade = objeto x criterio.'),
 ('Forma: estrutura e fecho da discursiva', 'T6', 'Sem titulo, sem conclusao nem encaminhamento; frase inacabada; 25 de 30 linhas.', 'Edital 11.8 (abordagem parcial penaliza), 11.13 (max 30 linhas). Peca tecnica: titulo, A, B, C, conclusao/encaminhamento.', 'Reservar 3 linhas finais para fechar; reler procurando frase sem predicado.')
) as v(subtema, tipo, causa, regra, gatilho);
