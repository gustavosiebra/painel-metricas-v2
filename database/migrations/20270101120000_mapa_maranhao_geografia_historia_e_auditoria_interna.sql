-- Mapa de Estudo do Maranhão (SEAD/STC 2027): liga ao painel linhas que estavam sem vínculo com disciplina.
-- Só altera exam_map_config (linha do Maranhão); nenhuma sessão, caderno ou tópico é tocado.
--
-- 1) "Geografia e História do Maranhão (geral)" não tinha `discs`, então nunca mostrava dado (sempre "sem dado").
--    Separada em duas linhas: Geografia do Maranhão (3 q) e História do Maranhão (2 q). Total continua 5 q.
--    A divisão 3/2 é estimativa: o edital não divide; proporção 146 geografia x 91 história nas 237 questões do TEC (todas as bancas).
-- 2) Disciplina "Auditoria Interna" (11 sessões, 50 questões, banca FCC) não estava em nenhuma linha de prio nem de ded.
--    Incluída na linha de Auditoria governamental e controle (que cita NBC TI no texto) e em "Acertos por disciplina" (grupo Auditoria e Controle).

update public.exam_map_config c
set config = jsonb_set(
               jsonb_set(
                 jsonb_set(
                   c.config,
                   '{prio,rows}',
                   (select jsonb_agg(x.e order by t.o, x.k)
                    from jsonb_array_elements(c.config->'prio'->'rows') with ordinality t(r, o),
                    lateral (
                      select 1 k, case when r->>'nome' like 'Auditoria governamental e controle%'
                                       then jsonb_set(r, '{discs}', (r->'discs') || '"Auditoria Interna"'::jsonb)
                                       else r end e
                      where r->>'nome' <> 'Geografia e História do Maranhão (geral)'
                      union all
                      select 1, '{"q":3,"mult":0.1111,"nome":"Geografia do Maranhão (geral)","discs":["Geografia do Maranhão"],"fonte":"FCC"}'::jsonb
                      where r->>'nome' = 'Geografia e História do Maranhão (geral)'
                      union all
                      select 2, '{"q":2,"mult":0.1111,"nome":"História do Maranhão (geral)","discs":["História do Maranhão"],"fonte":"FCC"}'::jsonb
                      where r->>'nome' = 'Geografia e História do Maranhão (geral)'
                    ) x),
                   false),
                 '{ded,rows}',
                 (select jsonb_agg(x.e order by t.o, x.k)
                  from jsonb_array_elements(c.config->'ded'->'rows') with ordinality t(r, o),
                  lateral (
                    select 1 k, r e
                    where r->>'edital' <> 'Geografia e História do Maranhão'
                    union all
                    select 1, '{"tag":"g","disc":"Geografia do Maranhão","bloco":"GERAIS","edital":"Geografia do Maranhão"}'::jsonb
                    where r->>'edital' = 'Geografia e História do Maranhão'
                    union all
                    select 2, '{"tag":"g","disc":"História do Maranhão","bloco":"GERAIS","edital":"História do Maranhão"}'::jsonb
                    where r->>'edital' = 'Geografia e História do Maranhão'
                    union all
                    select 2, '{"tag":"e","disc":"Auditoria Interna","bloco":"ESPECÍFICOS","grupo":"Auditoria e Controle","edital":"Auditoria, controle e fiscalização"}'::jsonb
                    where r->>'disc' = 'Controle Externo'
                  ) x),
                 false),
               '{prio,nota}',
               to_jsonb(replace(c.config->'prio'->>'nota',
                 'Geografia e História do MA 5',
                 'Geografia do MA 3 e História do MA 2 (divisão 3/2 minha, pela proporção 146 geografia x 91 história nas 237 questões do TEC de todas as bancas; o edital não divide)')),
               false)
where c.exam_id = '5cec16fa-6125-488b-83ad-3d4fda27366f';
