-- 18/12/2026: disciplina "Auditoria Interna" e 34 cadernos (um por assunto folha da arvore TEC "Auditoria Privada", filtro FCC).
-- Fonte: arvore do TEC colada pelo usuario em 18/12/2026 (total 912 questoes no assunto; as folhas somam 838, as outras 74 estao classificadas so no nivel pai).
-- Mesmo padrao dos cadernos de "Auditoria Governamental": source 'TEC Concursos - Índice de Assuntos', status ativo, learning_level novo, sem exam_id.
insert into disciplines (name, status, metadata)
select 'Auditoria Interna', 'ativo', '{}'::jsonb
where not exists (select 1 from disciplines where name='Auditoria Interna');

insert into question_sets (discipline_id, name, source, status, learning_level, metadata)
select d.id, v.name, 'TEC Concursos - Índice de Assuntos', 'ativo', 'novo', jsonb_build_object('tec_fcc_questoes', v.n, 'tec_caminho', v.caminho)
from (select id from disciplines where name='Auditoria Interna' limit 1) d,
(values
  ('Estrutura Conceitual para Trabalhos de Asseguração', 2, 'Auditoria Privada'),
  ('Objetivos Gerais do Auditor', 33, 'Auditoria Independente > Normas Profissionais do Auditor Independente'),
  ('Princípios Éticos do Auditor', 7, 'Auditoria Independente > Normas Profissionais do Auditor Independente'),
  ('Características Inerentes ao Auditor (Julgamento e Ceticismo)', 18, 'Auditoria Independente > Normas Profissionais do Auditor Independente'),
  ('Controle de Qualidade da Auditoria', 6, 'Auditoria Independente > Normas Profissionais do Auditor Independente'),
  ('Independência (Auditor)', 13, 'Auditoria Independente > Normas Profissionais do Auditor Independente'),
  ('Normas de Execução do Trabalho do Auditor Independente', 17, 'Auditoria Independente > Normas Profissionais do Auditor Independente'),
  ('Planejamento de Auditoria Independente', 23, 'Auditoria Independente'),
  ('Materialidade, Relevância e Risco em Auditoria Independente', 57, 'Auditoria Independente'),
  ('Evidência em Auditoria', 38, 'Auditoria Independente'),
  ('Testes e Procedimentos em Auditoria', 105, 'Auditoria Independente'),
  ('Amostragem em Auditoria', 62, 'Auditoria Independente'),
  ('Contingências e Estimativas Contábeis (Auditoria)', 6, 'Auditoria Independente'),
  ('Fraude e Erro (Auditoria)', 53, 'Auditoria Independente'),
  ('Transações e Eventos Subsequentes (Auditoria)', 14, 'Auditoria Independente'),
  ('Representações Formais/Carta de Responsabilidade', 6, 'Auditoria Independente'),
  ('Continuidade Normal das Atividades da Entidade', 6, 'Auditoria Independente'),
  ('Utilização do Trabalho de Outros Profissionais (Auditoria)', 13, 'Auditoria Independente'),
  ('Documentação de Auditoria/Papéis de Trabalho', 51, 'Auditoria Independente'),
  ('Opinião do Auditor Independente/Relatórios e Pareceres de Auditoria', 64, 'Auditoria Independente'),
  ('Testes em Áreas Específicas das Demonstrações Contábeis', 63, 'Auditoria Independente'),
  ('Normas da CVM', 1, 'Auditoria Independente > Normas Complementares do Processo de Auditoria'),
  ('Normas de Auditoria da ISO', 1, 'Auditoria Independente > Normas Complementares do Processo de Auditoria'),
  ('Outras Normas de Auditoria', 5, 'Auditoria Independente > Normas Complementares do Processo de Auditoria'),
  ('Controle Interno da Entidade Auditada', 25, 'Auditoria Independente'),
  ('Aspectos Gerais da Auditoria Interna', 22, 'Auditoria Interna (Controle Interno)'),
  ('Normas Técnicas do Auditor Interno (NBC TI 01 - ex NBC-T-12)', 64, 'Auditoria Interna (Controle Interno)'),
  ('Normas Profissionais do Auditor Interno (NBC PI 01)', 5, 'Auditoria Interna (Controle Interno)'),
  ('Normas Internacionais de Auditoria Interna (IIA)', 7, 'Auditoria Interna (Controle Interno)'),
  ('Diferenças entre a Auditoria Interna e a Auditoria Independente', 13, 'Auditoria Interna (Controle Interno)'),
  ('Governança Corporativa e no Setor Público', 5, 'Governança Corporativa, Controle e Análise de Risco'),
  ('Lei Sarbanes-Oxley', 1, 'Governança Corporativa, Controle e Análise de Risco'),
  ('Modelos de Controle e de Análise de Risco do COSO', 20, 'Governança Corporativa, Controle e Análise de Risco'),
  ('Perícia Contábil', 12, 'Auditoria Privada')
) as v(name, n, caminho)
where not exists (select 1 from question_sets s where s.discipline_id=d.id and s.name=v.name);
