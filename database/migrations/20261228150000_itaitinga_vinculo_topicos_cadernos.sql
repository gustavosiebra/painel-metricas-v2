-- Itaitinga/CE 2027 (IDIB): vincula cadernos do painel (com sessoes do usuario) aos topicos do edital,
-- para o Mapa calcular "Meu acerto" por item. Mapa aprovado pelo usuario em 2026-12-28.
-- Criterio: nome do caderno + disciplina; so cadernos com sessao registrada. Varios vinculos sao inferencia
-- (ver CHANGELOG). Excluidos: Topicos Mesclados, Diagnostico frio, NBR 9050/acessibilidade, Iluminacao Publica,
-- legislacao de Curitiba. Idempotente (nao duplica vinculo).
with mapa(pos, disc, pat) as (values
 (1,'Língua Portuguesa','Interpretação de Textos (Compreensão)%'),
 (1,'Língua Portuguesa','Outras Questões de Português e Questões Mescladas%'),
 (2,'Língua Portuguesa','Coerência. Coesão%'),
 (3,'Língua Portuguesa','Denotação e Conotação'),
 (3,'Língua Portuguesa','Sinônimos e Antônimos'),
 (3,'Língua Portuguesa','Conjunto de Palavras%'),
 (3,'Língua Portuguesa','Figuras de Linguagem'),
 (4,'Língua Portuguesa','Reescrita de Frases%'),
 (6,'Língua Portuguesa','Correlação Verbal'),
 (6,'Língua Portuguesa','Questões Variadas de Verbo'),
 (7,'Língua Portuguesa','Pontuação%'),
 (8,'Língua Portuguesa','Questões Variadas de Classe de Palavras'),
 (9,'Língua Portuguesa','Pronomes Relativos'),
 (9,'Língua Portuguesa','Função Sintática dos Pronomes Pessoais Átonos'),
 (10,'Língua Portuguesa','Concordância%'),
 (11,'Língua Portuguesa','Regência Nominal e Verbal%'),
 (11,'Língua Portuguesa','Crase'),
 (12,'Língua Portuguesa','Acentuação'),
 (12,'Língua Portuguesa','Ortografia%'),
 (12,'Língua Portuguesa','Fatos da Língua Portuguesa%'),
 (13,'Raciocínio Lógico','Argumentos - Métodos%'),
 (14,'Raciocínio Lógico','Argumentos - Métodos%'),
 (18,'Raciocínio Lógico','Análise Combinatória%'),
 (19,'Matemática','Expressões Aritméticas'),
 (19,'Matemática','Frações e Dízimas%'),
 (19,'Matemática','Divisibilidade%'),
 (19,'Matemática','Números Naturais: Introdução%'),
 (21,'Raciocínio Lógico','Associação de Informações'),
 (29,'Edificações','Sondagens de Solos'),
 (30,'Edificações','Fundações'),
 (31,'Edificações','Estruturas de Concreto'),
 (31,'Edificações','Estruturas de Concreto Armado'),
 (31,'Edificações','Estruturas de Concreto Protendido'),
 (32,'Edificações','Propriedades do Concreto Fresco%'),
 (32,'Edificações','Propriedades do Concreto Endurecido%'),
 (33,'Edificações','Cobertura'),
 (33,'Edificações','Impermeabilização'),
 (33,'Edificações','Pinturas'),
 (33,'Edificações','Pisos'),
 (33,'Edificações','Revestimentos%'),
 (34,'Edificações','NR-18%'),
 (34,'Edificações','NR-35%'),
 (35,'PNFL','Análise Orçamentária'),
 (35,'PNFL','BDI e Encargos%'),
 (35,'PNFL','Composições de Custos%'),
 (36,'Edificações','Cimento'),
 (36,'Edificações','Gesso'),
 (37,'Edificações','Agregados'),
 (38,'Edificações','Propriedades do Concreto Fresco%'),
 (38,'Edificações','Propriedades do Concreto Endurecido%'),
 (38,'Edificações','Aditivos'),
 (39,'Edificações','Vidros'),
 (39,'Edificações','Especificação de Materiais para Edificações'),
 (40,'Obras Rodoviárias','Origem e Natureza dos Solos'),
 (40,'Obras Rodoviárias','Classificação dos Solos'),
 (41,'Edificações','Sondagens de Solos'),
 (41,'Obras Rodoviárias','Mecânica de Solos'),
 (45,'Edificações','Resistência dos Materiais'),
 (45,'Edificações','Análise de Tensões e Deformações%'),
 (46,'Edificações','Resistência dos Materiais'),
 (48,'Edificações','Estruturas de Concreto Armado'),
 (48,'Edificações','Ações para Cálculo de Estruturas%'),
 (50,'Edificações','Instalações Elétricas'),
 (50,'Edificações','Instalações Prediais'),
 (50,'Edificações','Instalações Prediais - Esgoto'),
 (51,'Obras Hídricas','Hidráulica'),
 (51,'Obras Hídricas','Condutos Forçados%'),
 (52,'Obras Hídricas','Hidráulica'),
 (52,'Obras Hídricas','Condutos Forçados%'),
 (53,'Direito Administrativo','Alteração dos Contratos e dos Preços%'),
 (53,'Direito Administrativo','Contratação Direta, Inexigibilidade%'),
 (53,'Direito Administrativo','Critérios de Julgamento (arts. 33%'),
 (53,'Direito Administrativo','Disposições Setoriais%'),
 (53,'Direito Administrativo','Fases da Licitação - Julgamento%'),
 (53,'Direito Administrativo','Modalidades de Licitação (arts. 28%'),
 (53,'Direito Administrativo','Princípios (art. 5º%')
),
alvo as (
  select t.id topic_id, m.pos, m.disc, m.pat
  from mapa m
  join exams e on e.name='Prefeitura de Itaitinga 2027'
  join exam_topics t on t.exam_id=e.id and t.position=m.pos
),
casados as (
  select distinct a.topic_id, qs.id qs_id
  from alvo a
  join disciplines d on d.name=a.disc
  join question_sets qs on qs.discipline_id=d.id and qs.name ilike a.pat
       and (qs.user_id='b0d56062-0a37-48de-ae34-5aa79be0aa2a' or qs.user_id is null)
  where exists (select 1 from study_sessions s where s.question_set_id=qs.id and s.user_id='b0d56062-0a37-48de-ae34-5aa79be0aa2a')
    and (a.pos<>53 or qs.name ilike '%14.133%')
)
insert into exam_topic_question_sets (user_id, topic_id, question_set_id)
select 'b0d56062-0a37-48de-ae34-5aa79be0aa2a'::uuid, c.topic_id, c.qs_id from casados c
where not exists (select 1 from exam_topic_question_sets x where x.topic_id=c.topic_id and x.question_set_id=c.qs_id);
