-- Exportado em 16/12/2026 de supabase_migrations.schema_migrations (version 20261116132201, name sensei_01_turma_e_projecao).
-- O arquivo nao existia no repositorio (auditoria docs/06, D1). Conteudo identico ao aplicado no banco.

-- 0123 — Ranking e comparacao por assunto da turma do Sensei 01, e a projecao
-- probabilistica para 06/12/2026.
--
-- Primeira comparacao por ASSUNTO contra concorrentes do MESMO concurso. O
-- benchmark da 0097 compara com candidatos de prefeituras diferentes; aqui sao
-- 15 pessoas preparando-se para Curitiba 2026 na mesma prova.
do $$
declare v_user uuid := 'b0d56062-0a37-48de-ae34-5aa79be0aa2a';
begin
  delete from public.user_parameters where user_id=v_user
     and key in ('sensei_01_turma','projecao_classificacao_curitiba');

  insert into public.user_parameters(user_id,key,value) values
  (v_user,'sensei_01_turma', jsonb_build_object(
    'coletado_em','2026-11-16',
    'fonte','ranking parcial da plataforma Planeja, simulado aberto ate 16/11/2026 23:59',
    'turma', jsonb_build_object('n',15,'media_acertos',26.3,'media_pontos_curitiba',52.6,
      'observacao','autosselecionada: quem pagou curso preparatorio para Curitiba; provavelmente mais forte que o candidato medio'),
    'usuario', jsonb_build_object('acertos',32,'pontos',64,'posicao',3,'de',15,
      'z_na_turma',0.92,'percentil',80),
    'top', jsonb_build_array(
      jsonb_build_object('pos',1,'acertos',34),jsonb_build_object('pos',2,'acertos',33),
      jsonb_build_object('pos',3,'acertos',32,'quem','usuario'),
      jsonb_build_object('pos',4,'acertos',30),jsonb_build_object('pos',5,'acertos',30)),
    'delta_por_assunto', jsonb_build_array(
      jsonb_build_object('assunto','Eng. de Avaliacoes (NBR 14653-1)','n',1,'voce',100,'turma',33,'delta',67),
      jsonb_build_object('assunto','Lingua Portuguesa','n',5,'voce',100,'turma',64,'delta',36),
      jsonb_build_object('assunto','Informatica','n',5,'voce',100,'turma',69,'delta',31),
      jsonb_build_object('assunto','Estruturas de Concreto','n',2,'voce',50,'turma',23,'delta',27),
      jsonb_build_object('assunto','Mecanica dos Solos','n',3,'voce',100,'turma',76,'delta',24),
      jsonb_build_object('assunto','Instalacoes Prediais','n',5,'voce',80,'turma',59,'delta',21),
      jsonb_build_object('assunto','Saneamento','n',3,'voce',67,'turma',49,'delta',18),
      jsonb_build_object('assunto','Eng. Legal (NBR 13752:2024)','n',1,'voce',100,'turma',87,'delta',13),
      jsonb_build_object('assunto','PNFL / Analise Orcamentaria','n',1,'voce',100,'turma',87,'delta',13),
      jsonb_build_object('assunto','Licitacoes','n',4,'voce',100,'turma',92,'delta',8),
      jsonb_build_object('assunto','Alvenaria','n',1,'voce',100,'turma',93,'delta',7),
      jsonb_build_object('assunto','Revestimentos','n',1,'voce',100,'turma',93,'delta',7),
      jsonb_build_object('assunto','LEGISLACAO MUNICIPAL (Curitiba)','n',5,'voce',60,'turma',69,'delta',-9),
      jsonb_build_object('assunto','Geotecnia e Fundacoes','n',1,'voce',0,'turma',47,'delta',-47),
      jsonb_build_object('assunto','DRENAGEM URBANA','n',2,'voce',0,'turma',47,'delta',-47)),
    'achados', jsonb_build_array(
      'Legislacao Municipal e o UNICO assunto com n>=5 em que a turma vence o usuario. Quarta medicao independente apontando 50-60% na unidade que vale 16% do edital.',
      'Drenagem Urbana 0/2 com a turma em 47%: terceiro sinal sobre 2.5. Minha tese de 12/11 (a FAFIPA quase nao cobra, risco menor) ja estava errada e agora esta errada com os concorrentes acertando.',
      'Em TODOS os outros assuntos o usuario esta acima da turma.',
      'A coluna de TEMPO do ranking nao mede nada: marca o tempo de lancar respostas no Planeja, nao de resolver. O usuario aparece com 4 min tendo feito em 89 min no papel. O criterio de desempate anunciado premia quem digitou rapido.'),
    'limites', jsonb_build_array(
      'n=15','a maioria dos assuntos tem 1 ou 2 questoes: deltas de +/-47 e +67 sao de amostra 1',
      'so sustentam peso: Edificacoes (13q, +15), LP (5q, +36), Informatica (5q, +31) e Legislacao Municipal (5q, -9)'))),

  (v_user,'projecao_classificacao_curitiba', jsonb_build_object(
    'calculado_em','2026-11-16',
    'serie_objetiva', jsonb_build_object('n',13,
      'valores', jsonb_build_array(60,62,62,62,64,58,56,64,56,66,56,66,64),
      'media',61.23,'desvio_padrao',3.70,'mediana',62.00,'pior',56,'melhor',66,
      'nota','13 simulados no modelo PMC Curitiba, escala 80 pontos; inclui o Sensei 01 (64)'),
    'distribuicao_de_referencia','PARANAEDUCACAO 013/2026, 168 candidatos, mesma banca, mesmo cargo, mesma cidade, reescalada para os pesos de Curitiba',
    'probabilidades_objetiva', jsonb_build_array(
      jsonb_build_object('alvo','corte 48','limiar',48.00,'z',-3.58,'p',100.0),
      jsonb_build_object('alvo','30a vaga na objetiva','limiar',58.75,'z',-0.67,'p',74.9),
      jsonb_build_object('alvo','24a vaga AC','limiar',60.50,'z',-0.20,'p',57.8),
      jsonb_build_object('alvo','top 10','limiar',64.25,'z',0.82,'p',20.7),
      jsonb_build_object('alvo','top 5','limiar',66.50,'z',1.42,'p',7.7)),
    'posicao_nos_168', jsonb_build_array(
      jsonb_build_object('cenario','media 61,23','objetiva',22,'com_titulos','2o a 4o'),
      jsonb_build_object('cenario','melhor 66,00','objetiva',6,'com_titulos','1o a 2o'),
      jsonb_build_object('cenario','Sensei 64,00','objetiva',11,'com_titulos','1o a 3o'),
      jsonb_build_object('cenario','pior 56,00','objetiva',46,'com_titulos','11o a 21o'),
      jsonb_build_object('cenario','equivalente TJ-CE 57,90','objetiva',33,'com_titulos','5o a 15o')),
    'conclusao_central','TODOS os 13 resultados, somados aos 10 pontos de titulos, caem DENTRO das 30 vagas na distribuicao do PARANAEDUCACAO. Na objetiva isolada, 75% das vezes. Os titulos e que fazem o trabalho, nao a objetiva.',
    'ressalvas_que_puxam_para_baixo', jsonb_build_array(
      'PARANAEDUCACAO era processo seletivo TEMPORARIO; Curitiba e concurso EFETIVO na capital. O campo sera maior e mais forte, e toda posicao estimada aqui e otimista por um valor desconhecido.',
      'os 13 resultados sao de simulado em casa, autocronometrados, montados a partir do mesmo acervo FAFIPA de onde saiu o caderno: risco de familiaridade com as questoes.',
      'o unico dado de prova real (TJ-CE, 57,90 equivalente) e o pior da serie, e fica ABAIXO da 30a vaga na objetiva.',
      'a dispersao do proprio usuario (dp 3,70; amplitude 56 a 66) move a posicao na objetiva de 6o a 46o. A variancia de um dia para o outro e MAIOR que a distancia ate a linha de corte.'),
    'pergunta_em_aberto','o usuario concorre pela lista PPI? No TJ-CE ele constava na lista de candidatos negros (classificado 50 ali contra 255 na ampla). Curitiba reserva 4 das 30 vagas para PPI. Se ele declarou, tem duas chances e a conta muda materialmente. NAO CONFIRMADO.')
  );
  raise notice '0123 ok';
end $$;
