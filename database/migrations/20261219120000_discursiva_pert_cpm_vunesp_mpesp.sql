-- 19/12/2026: treino de discursiva PERT-CPM (VUNESP 2025, MPE-SP, Engenheiro Civil; arquivo Discursiva-PERT-CPM.pdf do Sensei).
-- Nota 6,2 e estimativa do assistente com o padrao de resposta do Sensei como proxy da mascara (o edital FCC 01/2026 nao divulga mascara; corte: media >= 6,00 nos dois estudos de caso, item 11.6).
-- Duracao NAO informada pelo usuario: gravada 0 (nao estimada). Atualizar quando souber.
with s as (
  insert into study_sessions (user_id, occurred_at, exam_id, discipline_id, question_set_id, study_type, duration_minutes, notes, metadata, board_id, status)
  select 'b0d56062-0a37-48de-ae34-5aa79be0aa2a', timestamptz '2026-12-19 15:00:00+00',
         '5cec16fa-6125-488b-83ad-3d4fda27366f', '0b88ae96-52c2-44e5-aadf-e6bd54d7091f', 'c9ffb93c-efa0-46a7-b229-dfc57cfc3002',
         'discursiva', 0,
         E'DISCURSIVA PERT-CPM (VUNESP 2025, MPE-SP). Nota estimada 6,2 de 10 (faixa 5,5 a 7,0); corte do edital FCC: media >= 6,00 (item 11.6). Duracao nao informada.\n' ||
         E'ACERTOU: 4 caminhos (18, 14, 15, 16), critico A-D-H-K-N = 18 sem; atraso de J nao afeta o prazo (17 < 18).\n' ||
         E'ERROU/FALTOU: (1) definiu so o CPM, sem PERT (3 estimativas) e sem dizer que e ferramenta de planejamento e controle em rede de precedencia; nao separou 2 caracteristicas. ' ||
         E'(2) "caminho de menor folga": o critico tem folga ZERO, fixa o prazo e atraso nele atrasa a obra. ' ||
         E'(3) NAO definiu folga (tempo que a atividade pode atrasar sem atrasar o termino do projeto); nao disse que J tinha 2 sem de folga (18-16). ' ||
         E'(4) conta solta no topo (so numeros, risco do item 11.10-b); rascunho nao vale (11.14); usou nos em vez das letras das atividades.\n' ||
         E'MELHORAR: 1 frase por verbo do enunciado (definir, comentar, calcular, justificar, definir folga); conta dentro da frase com letras (A-D-H-K-N = 3+3+5+4+3 = 18); refazer em 15 min, max 30 linhas.',
         '{"origem":"Sensei - Discursiva PERT-CPM","banca_questao":"VUNESP 2025 MPE-SP","nota_estimada":6.2,"faixa":[5.5,7.0],"duracao_informada":false}'::jsonb,
         '5b1f4eaf-27f2-40a7-b8fc-5c76da38e353', 'ativo'
  where not exists (select 1 from study_sessions where study_type='discursiva' and occurred_at::date='2026-12-19' and question_set_id='c9ffb93c-efa0-46a7-b229-dfc57cfc3002')
  returning id
), r as (
  insert into session_results (user_id, session_id, questions_total, correct_total, wrong_total, new_questions, review_questions, score, score_is_estimate, metadata)
  select 'b0d56062-0a37-48de-ae34-5aa79be0aa2a', s.id, 0, 0, 0, 0, 0, 62, true, '{"escala":"0-100 (6,2 de 10)"}'::jsonb from s
  returning session_id
)
insert into error_records (user_id, session_id, discipline_id, question_set_id, board_id, subtema, resultado, tipo, causa, regra, gatilho, anotacao, status)
select 'b0d56062-0a37-48de-ae34-5aa79be0aa2a', s.id, '0b88ae96-52c2-44e5-aadf-e6bd54d7091f', 'c9ffb93c-efa0-46a7-b229-dfc57cfc3002', '5b1f4eaf-27f2-40a7-b8fc-5c76da38e353', v.subtema, 'errada', v.tipo, v.causa, v.regra, v.gatilho, 'Discursiva PERT-CPM de 19/12/2026 (VUNESP 2025, MPE-SP).', 'aberto'
from s, (values
 ('PERT-CPM: definicao do cronograma', 'T1', 'Definiu so o CPM; faltou o PERT e dizer que e ferramenta de planejamento e controle em rede de precedencia.', 'PERT-CPM = rede de precedencia para planejar e controlar prazo. CPM: duracao determinística. PERT: 3 estimativas (otimista, mais provavel, pessimista). 2 caracteristicas: caminho critico/prazo minimo e folgas/simulacao de atrasos.', 'Se o enunciado diz "PERT-CPM", definir os dois.'),
 ('Caminho critico: conceito', 'T2', 'Escreveu "caminho de menor folga" em vez de folga zero.', 'Caminho critico = sequencia de MAIOR duracao, folga total zero; determina o prazo; atraso nele atrasa a obra.', 'Critico = folga zero.'),
 ('Folga: definicao e uso no item (c)', 'T4', 'Nao definiu folga e nao calculou a folga inicial de J; ignorou o verbo "definir" do enunciado.', 'Folga = tempo que a atividade pode atrasar sem atrasar o termino do projeto. J: caminho C-F-J-M = 16; folga = 18 - 16 = 2 sem; atraso de 1 sem deixa 1 sem de folga e o prazo de 18 sem nao muda.', 'Cada verbo do enunciado (definir, comentar, calcular, justificar) e um item de nota.'),
 ('Forma da resposta discursiva FCC', 'T6', 'Conta solta so com numeros no topo e nos em vez de letras das atividades; rascunho nao e corrigido.', 'Colocar a conta dentro da frase com letras (A-D-H-K-N = 3+3+5+4+3 = 18 semanas). Edital 11.10-b (so numeros = nota zero), 11.13 (max 30 linhas), 11.14 (rascunho nao conta).', 'Texto articulado; conta dentro da frase.')
) as v(subtema, tipo, causa, regra, gatilho);
