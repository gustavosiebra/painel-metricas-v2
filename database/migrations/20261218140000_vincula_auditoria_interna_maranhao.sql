-- 18/12/2026: vincula a disciplina Auditoria Interna ao Maranhao SEAD/STC 2027.
-- 1) exam_disciplines (peso alto, igual a Auditoria Governamental); 2) 24 dos 34 cadernos ligados a UM topico de Auditoria cada (evita rateio e cobertura nao confiavel).
-- Mapeamento caderno -> topico e do assistente (inferencia), a partir dos itens 1 a 15 do Anexo V. Ficam sem vinculo 10 cadernos sem item correspondente:
-- Testes em Areas Especificas das Demonstracoes Contabeis; Contingencias e Estimativas Contabeis; Transacoes e Eventos Subsequentes; Representacoes Formais/Carta de Responsabilidade;
-- Continuidade Normal das Atividades da Entidade; Normas da CVM; Normas de Auditoria da ISO; Outras Normas de Auditoria; Lei Sarbanes-Oxley; Pericia Contabil.
insert into exam_disciplines (user_id, exam_id, discipline_id, weight)
select e.user_id, e.id, d.id, 'alto'
from exams e, disciplines d
where e.id = '5cec16fa-6125-488b-83ad-3d4fda27366f' and d.name = 'Auditoria Interna'
  and not exists (select 1 from exam_disciplines x where x.exam_id = e.id and x.discipline_id = d.id);

insert into exam_topic_question_sets (user_id, topic_id, question_set_id)
select t.user_id, t.id, s.id
from (values
  ('Fundamentos, tipos e princípios da auditoria governamental', 'Objetivos Gerais do Auditor'),
  ('Fundamentos, tipos e princípios da auditoria governamental', 'Aspectos Gerais da Auditoria Interna'),
  ('Fundamentos, tipos e princípios da auditoria governamental', 'Diferenças entre a Auditoria Interna e a Auditoria Independente'),
  ('Fundamentos, tipos e princípios da auditoria governamental', 'Normas Técnicas do Auditor Interno (NBC TI 01 - ex NBC-T-12)'),
  ('Fundamentos, tipos e princípios da auditoria governamental', 'Normas Profissionais do Auditor Interno (NBC PI 01)'),
  ('Fundamentos, tipos e princípios da auditoria governamental', 'Normas Internacionais de Auditoria Interna (IIA)'),
  ('Fundamentos, tipos e princípios da auditoria governamental', 'Normas de Execução do Trabalho do Auditor Independente'),
  ('Fundamentos, tipos e princípios da auditoria governamental', 'Controle de Qualidade da Auditoria'),
  ('Riscos, controles internos, COSO, materialidade', 'Materialidade, Relevância e Risco em Auditoria Independente'),
  ('Riscos, controles internos, COSO, materialidade', 'Controle Interno da Entidade Auditada'),
  ('Riscos, controles internos, COSO, materialidade', 'Modelos de Controle e de Análise de Risco do COSO'),
  ('Riscos, controles internos, COSO, materialidade', 'Governança Corporativa e no Setor Público'),
  ('Planejamento, metodologia, técnicas e procedimentos', 'Planejamento de Auditoria Independente'),
  ('Planejamento, metodologia, técnicas e procedimentos', 'Testes e Procedimentos em Auditoria'),
  ('Planejamento, metodologia, técnicas e procedimentos', 'Amostragem em Auditoria'),
  ('Planejamento, metodologia, técnicas e procedimentos', 'Utilização do Trabalho de Outros Profissionais (Auditoria)'),
  ('Relatórios, certificado, parecer', 'Opinião do Auditor Independente/Relatórios e Pareceres de Auditoria'),
  ('Ética, evidências, achados, fraudes, consultoria e apuração', 'Princípios Éticos do Auditor'),
  ('Ética, evidências, achados, fraudes, consultoria e apuração', 'Independência (Auditor)'),
  ('Ética, evidências, achados, fraudes, consultoria e apuração', 'Características Inerentes ao Auditor (Julgamento e Ceticismo)'),
  ('Ética, evidências, achados, fraudes, consultoria e apuração', 'Evidência em Auditoria'),
  ('Ética, evidências, achados, fraudes, consultoria e apuração', 'Documentação de Auditoria/Papéis de Trabalho'),
  ('Ética, evidências, achados, fraudes, consultoria e apuração', 'Fraude e Erro (Auditoria)'),
  ('Ética, evidências, achados, fraudes, consultoria e apuração', 'Estrutura Conceitual para Trabalhos de Asseguração')
) as v(topico, caderno)
join exam_topics t on t.exam_id = '5cec16fa-6125-488b-83ad-3d4fda27366f' and t.name = v.topico
join disciplines d on d.name = 'Auditoria Interna'
join question_sets s on s.discipline_id = d.id and s.name = v.caderno
where not exists (select 1 from exam_topic_question_sets x where x.topic_id = t.id and x.question_set_id = s.id);
