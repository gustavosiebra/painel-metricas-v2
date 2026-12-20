-- 20/12/2026: cadernos de Informatica FCC (4 PDFs do TEC, 676 questoes) incluidos na disciplina Informatica e ligados aos topicos de Informatica do Maranhao SEAD/STC.
-- Filtro TEC: banca FCC, materia Informatica, anos 2017-2026, sem anuladas e sem desatualizadas. Um caderno por ficha (C1-01 a C4-02) mais 1 de triagem (L-01, sem vinculo).
-- Mapeamento caderno -> topico e do assistente (inferencia). Um topico novo (Hardware) porque nenhum topico existente cobre o item hardware/dispositivos do Anexo V.
insert into question_sets (discipline_id, name, source, status, learning_level, metadata)
select d.id, v.name, 'TEC Concursos - Cadernos Maranhão FCC Informática', 'ativo', 'novo',
       jsonb_build_object('tec_fcc_questoes', v.n, 'ficha', v.ficha, 'numeros_no_caderno', v.rng, 'filtro_tec', 'FCC; Informática; 2017-2026; sem anuladas e desatualizadas', 'arquivos', '07_material_apoio/Cadernos-TEC-Basicas')
from (select id from disciplines where name='Informática' and user_id is null limit 1) d,
(values
  ('FCC Maranhão: Windows 10 e 11', 'C1-01', 91, '1-80, 435-445'),
  ('FCC Maranhão: Hardware, armazenamento e equipamentos de rede', 'C1-02', 54, '366-378, 457-476, 555-559, 585-588, 630-632, 641-644, 660-661, 666, 675-676'),
  ('FCC Maranhão: Microsoft Excel (365, 2013 a 2024)', 'C2-01', 80, '127-165, 233-263, 529-535, 655-656, 672'),
  ('FCC Maranhão: Microsoft Word (365, 2013 a 2024)', 'C2-02', 54, '200-232, 337-351, 575-579, 671'),
  ('FCC Maranhão: PowerPoint e pacote Office', 'C2-03', 16, '565-569, 601-608, 663, 673-674'),
  ('FCC Maranhão: Google Workspace (Planilhas, Documentos, Agenda, Meet)', 'C2-04', 24, '379-390, 549-554, 580-584, 670'),
  ('FCC Maranhão: Correio eletrônico (Outlook e Gmail)', 'C3-01', 30, '413-423, 536-542, 570-574, 636-638, 657-658, 667, 669'),
  ('FCC Maranhão: Navegadores (Chrome, Firefox, Edge) e busca avançada', 'C3-02', 52, '293-314, 402-412, 424-434, 522-528, 659'),
  ('FCC Maranhão: Redes, internet, intranet e reuniões virtuais', 'C3-03', 32, '391-401, 560-564, 593-596, 624-629, 633-635, 664-665, 668'),
  ('FCC Maranhão: Computação em nuvem e Google Drive', 'C3-04', 19, '446-456, 507-514'),
  ('FCC Maranhão: Ameaças digitais: malware, phishing e engenharia social', 'C4-01', 49, '81-126, 609-611'),
  ('FCC Maranhão: Procedimentos de segurança, firewall, criptografia e backup', 'C4-02', 31, '352-365, 515-521, 618-623, 639-640, 647-648'),
  ('FCC Maranhão: Triagem: versões antigas e fora do edital', 'L-01', 144, '166-199, 264-292, 315-336, 477-506, 543-548, 589-592, 597-600, 612-617, 645-646, 649-654, 662')
) as v(name, ficha, n, rng)
where not exists (select 1 from question_sets q where q.discipline_id=d.id and q.name=v.name);

insert into exam_topics (user_id, exam_id, discipline_id, position, name, grupo, tec_count)
select t.user_id, t.exam_id, t.discipline_id, 54, 'Hardware, armazenamento e equipamentos de rede', 'MA ger. Informática', 54
from exam_topics t
where t.id = 'd1b2377f-08af-4e6a-8ec7-efc74f661539'
  and not exists (select 1 from exam_topics x where x.exam_id=t.exam_id and x.discipline_id=t.discipline_id and x.name='Hardware, armazenamento e equipamentos de rede');

insert into exam_topic_question_sets (user_id, topic_id, question_set_id)
select t.user_id, t.id, s.id
from (values
  ('Windows','C1-01'),
  ('Hardware, armazenamento e equipamentos de rede','C1-02'),
  ('Excel e planilhas (Office e Google Sheets)','C2-01'),
  ('Word e editores','C2-02'),
  ('Word e editores','C2-03'),
  ('Google Workspace, Drive, Gmail','C2-04'),
  ('Google Workspace, Drive, Gmail','C3-01'),
  ('Navegadores e busca','C3-02'),
  ('Nuvem, videoconferência, redes','C3-03'),
  ('Nuvem, videoconferência, redes','C3-04'),
  ('Segurança: malware, senhas, firewall, backup','C4-01'),
  ('Segurança: malware, senhas, firewall, backup','C4-02')
) m(topico, ficha)
join exam_topics t on t.exam_id='5cec16fa-6125-488b-83ad-3d4fda27366f' and t.discipline_id=(select id from disciplines where name='Informática' and user_id is null limit 1) and t.name=m.topico
join question_sets s on s.discipline_id=t.discipline_id and s.metadata->>'ficha'=m.ficha
where not exists (select 1 from exam_topic_question_sets x where x.topic_id=t.id and x.question_set_id=s.id);
