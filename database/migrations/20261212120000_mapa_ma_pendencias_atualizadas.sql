-- Mapa Maranhao: pendencias atualizadas (retificacao 03/2026 lida, TEC FCC 2020-2026 incorporado, duracao ja resolvida)
update exam_map_config set config = jsonb_set(config,'{pend}', $j$[
"<b>Retificação lida</b> (Edital 03, de 11/12/2026): conteúdo do cargo 33 inalterado (só saíram duas notas editoriais soltas nos itens 14 e 15). O pré-requisito passou de Engenharia Civil para Engenharia, com registro profissional equivalente: mais concorrência para as 3 vagas.",
"<b>Ainda sem material de questões:</b> Inglês técnico e Geografia/História do MA (o TEC FCC 2020–2026 tem 1 e 3 questões). Provas FCC de Auditor não verificadas; o nível em Auditoria usa só os cadernos do painel.",
"Estudo de Caso (2 questões, 0 a 10; só os 24 melhores da ampla e 5 de negros são corrigidos): sem material nem treino registrado.",
"Inscrição 14/12 a 29/01/2027, taxa R$ 250, DARE até 01/02. Isenção: 14 a 16/12."
]$j$::jsonb) where exam_id='5cec16fa-6125-488b-83ad-3d4fda27366f';
