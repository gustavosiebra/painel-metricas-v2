-- Ajuste dos limites de classificacao Wilson (10/12/2026, pedido do usuario).
-- Antes: consolidado >= 80, atencao >= 60. Wilson com z = 1,2816 (90% unilateral):
-- com 300 questoes, 80 de piso exige ~83% de acerto bruto e 60 exige ~64%; nenhuma
-- disciplina do usuario (56% a 77%) podia ser consolidada.
-- Depois: consolidado >= 70 (~74% bruto com 300 q), atencao >= 55 (~59% bruto).
-- Calibragem sobre a distribuicao do proprio usuario, nao meta de aprovacao: o corte do
-- top 30 de Curitiba em Especificas foi 80,7% (benchmark do painel). "Consolidado" aqui
-- significa nivel de candidato mediano, nao seguranca de aprovacao.
-- Efeito esperado (dados de 10/12): consolidado 3 (Informatica, Legislacao Especifica,
-- Etica), atencao 11, critico 2 (Obras Rodoviarias, Raciocinio Logico).
insert into public.user_parameters (user_id, scope, key, value)
values ('b0d56062-0a37-48de-ae34-5aa79be0aa2a', 'global', 'wilson_thresholds', '{"atencao": 55, "consolidado": 70}'::jsonb)
on conflict (user_id, scope, key) do update set value = excluded.value;
