-- Itaitinga/CE (IDIB): itens do edital (Anexo II) em exam_topics. Agrupamento em itens e disciplinas e do painel (inferencia minha);
-- tec_count fica vazio: ainda nao ha prova da IDIB baixada do TEC. Idempotente (apaga e recarrega so este concurso).
do $$
declare
  u uuid := 'b0d56062-0a37-48de-ae34-5aa79be0aa2a';
  e_id uuid;
begin
  select id into e_id from exams where user_id=u and name='Prefeitura de Itaitinga 2027';
  if e_id is null then raise exception 'concurso Itaitinga nao encontrado'; end if;
  delete from exam_topics where exam_id = e_id;
  insert into exam_topics (user_id, exam_id, discipline_id, position, name, grupo, notes)
  select u, e_id, (select d.id from disciplines d where d.name = nullif(split_part(r,'|',1),'') limit 1), ord,
         split_part(r,'|',3), split_part(r,'|',2), split_part(r,'|',2) || ' | Anexo II do Edital 01/2026 | TEC: sem dado'
  from unnest(array[
  'Língua Portuguesa|ITA Língua Portuguesa|Leitura, compreensão e interpretação de textos',
  'Língua Portuguesa|ITA Língua Portuguesa|Estruturação do texto e dos parágrafos; articulação: pronomes, expressões referenciais, nexos, operadores sequenciais',
  'Língua Portuguesa|ITA Língua Portuguesa|Significação contextual de palavras e expressões',
  'Língua Portuguesa|ITA Língua Portuguesa|Equivalência e transformação de estruturas',
  'Língua Portuguesa|ITA Língua Portuguesa|Sintaxe: processos de coordenação e subordinação',
  'Língua Portuguesa|ITA Língua Portuguesa|Emprego de tempos e modos verbais; flexão nominal e verbal',
  'Língua Portuguesa|ITA Língua Portuguesa|Pontuação',
  'Língua Portuguesa|ITA Língua Portuguesa|Estrutura e formação de palavras; funções das classes de palavras',
  'Língua Portuguesa|ITA Língua Portuguesa|Pronomes: emprego, formas de tratamento e colocação',
  'Língua Portuguesa|ITA Língua Portuguesa|Concordância nominal e verbal',
  'Língua Portuguesa|ITA Língua Portuguesa|Regência nominal e verbal',
  'Língua Portuguesa|ITA Língua Portuguesa|Ortografia oficial e acentuação gráfica',
  'Raciocínio Lógico|ITA Raciocínio Lógico Matemático|Estruturas lógicas: proposições simples e compostas, conectivos, tabelas-verdade, equivalências, negação',
  'Raciocínio Lógico|ITA Raciocínio Lógico Matemático|Argumentação lógica: validade de argumentos',
  'Raciocínio Lógico|ITA Raciocínio Lógico Matemático|Sequências e padrões numéricos',
  'Raciocínio Lógico|ITA Raciocínio Lógico Matemático|Relações de ordem e equivalência',
  'Matemática|ITA Raciocínio Lógico Matemático|Problemas com conjuntos',
  'Matemática|ITA Raciocínio Lógico Matemático|Análise combinatória',
  'Matemática|ITA Raciocínio Lógico Matemático|Raciocínio lógico quantitativo: porcentagem, razão e proporção, regra de três, problemas aritméticos',
  'Matemática|ITA Raciocínio Lógico Matemático|Interpretação de gráficos e tabelas',
  'Raciocínio Lógico|ITA Raciocínio Lógico Matemático|Problemas de lógica do cotidiano',
  '|ITA Conhecimentos Gerais do Município|História de Itaitinga; emancipação e fundação da cidade',
  '|ITA Conhecimentos Gerais do Município|Aspectos geográficos e municípios circunvizinhos',
  '|ITA Conhecimentos Gerais do Município|Lei Orgânica do Município',
  '|ITA Conhecimentos Gerais do Município|Estatuto dos Servidores Públicos do Município (Lei Municipal 386/2010)',
  '|ITA Conhecimentos Gerais do Município|Administração Municipal',
  '|ITA Conhecimentos Gerais do Município|Datas significativas e comemorativas do Município',
  '|ITA Conhecimentos Gerais do Município|Fatores econômicos da cidade e demais aspectos gerais',
  'Edificações|ITA Projeto e execução de obras|Locação de obra, sondagens, instalações provisórias, canteiro, depósito e armazenamento de materiais',
  'Edificações|ITA Projeto e execução de obras|Fundações superficiais e profundas; escavações; escoramento',
  'Edificações|ITA Projeto e execução de obras|Elementos estruturais, estruturas especiais, concreto armado, alvenaria estrutural',
  'Edificações|ITA Projeto e execução de obras|Concreto: controle tecnológico; argamassas; formas; armação',
  'Edificações|ITA Projeto e execução de obras|Alvenarias, paredes, esquadrias, revestimentos, coberturas, pisos, impermeabilização',
  'Edificações|ITA Projeto e execução de obras|Equipamentos e ferramentas; segurança e higiene no trabalho',
  'PNFL|ITA Projeto e execução de obras|Engenharia de custos',
  'Edificações|ITA Materiais de construção|Aglomerantes: gesso, cal, cimento portland',
  'Edificações|ITA Materiais de construção|Agregados; argamassa',
  'Edificações|ITA Materiais de construção|Concreto, dosagem e tecnologia do concreto',
  'Edificações|ITA Materiais de construção|Aço, madeira, materiais cerâmicos, vidros, tintas e vernizes',
  'Edificações|ITA Mecânica dos solos|Origem e formação, índices físicos, caracterização, solos arenosos e argilosos',
  'Edificações|ITA Mecânica dos solos|Pressões nos solos; prospecção geotécnica; permeabilidade; compactação',
  'Edificações|ITA Mecânica dos solos|Compressibilidade, adensamento, estimativa de recalques',
  'Edificações|ITA Mecânica dos solos|Resistência ao cisalhamento; empuxos de terra; estruturas de arrimo; estabilidade de taludes',
  'Edificações|ITA Mecânica dos solos|Estabilidade das fundações superficiais e profundas',
  'Edificações|ITA Resistência dos materiais e estruturas|Tensões e deformações, teoria da elasticidade, Lei de Hooke, círculo de Mohr',
  'Edificações|ITA Resistência dos materiais e estruturas|Tração e compressão, flexão simples e composta, torção, cisalhamento, flambagem',
  'Edificações|ITA Resistência dos materiais e estruturas|Análise estrutural: esforços seccionais, apoios e vínculos, diagramas, estruturas isostáticas',
  'Edificações|ITA Resistência dos materiais e estruturas|Dimensionamento do concreto armado: estados limites, aderência, ancoragem e emendas, detalhamento',
  'Edificações|ITA Resistência dos materiais e estruturas|Estruturas de aço e estruturas de madeira',
  'Edificações|ITA Instalações e fluidos|Instalações prediais: elétricas, hidráulicas, esgoto, telefone e especiais',
  'Obras Hídricas|ITA Instalações e fluidos|Mecânica dos fluidos: propriedades, estática, superfícies submersas',
  'Obras Hídricas|ITA Instalações e fluidos|Regimes de escoamento, volume de controle, fluidos não viscosos',
  'Direito Administrativo|ITA Licitações, conduta e relações|Lei 14.133/2021 e alterações, no que se refere a obras e serviços de engenharia',
  '|ITA Licitações, conduta e relações|Relações interpessoais, postura e atendimento ao público, relações humanas no trabalho',
  'Ética no Serviço Público|ITA Licitações, conduta e relações|Código de Ética do Servidor Público (Decreto 1171/1994)'
  ]) with ordinality as t(r, ord);
end $$;
