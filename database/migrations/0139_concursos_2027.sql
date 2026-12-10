-- 0139: cadastra os 4 concursos de 2027 (fonte: editais em Dropbox\Concursos\2027\*\01_edital, FICHA.md de cada pasta)
do $$
declare
  u uuid := 'b0d56062-0a37-48de-ae34-5aa79be0aa2a';
  b_cetrede uuid; b_ibgp uuid; b_fgv uuid; b_fcc uuid;
begin
  select id into b_cetrede from exam_boards where user_id=u and name='CETREDE';
  if b_cetrede is null then insert into exam_boards(user_id,name) values (u,'CETREDE') returning id into b_cetrede; end if;
  select id into b_ibgp from exam_boards where user_id=u and name='IBGP';
  if b_ibgp is null then insert into exam_boards(user_id,name) values (u,'IBGP') returning id into b_ibgp; end if;
  select id into b_fgv from exam_boards where name='FGV' and user_id=u limit 1;
  if b_fgv is null then select id into b_fgv from exam_boards where name='FGV' limit 1; end if;
  select id into b_fcc from exam_boards where name='FCC' and user_id=u limit 1;
  if b_fcc is null then select id into b_fcc from exam_boards where name='FCC' limit 1; end if;

  if not exists (select 1 from exams where user_id=u and name='Prefeitura de Boa Viagem 2027') then
    insert into exams(user_id,board_id,name,year,role,area,exam_date,status,registration_date,fee_amount,metadata) values
    (u,b_cetrede,'Prefeitura de Boa Viagem 2027',2027,'Engenheiro Civil','Engenharia Civil','2027-01-10','ativo','2026-11-23',125,
     jsonb_build_object('banca','CETREDE','edital','Edital 001/2026 (atualizado 06/11/2026)','vagas','4 ampla + CR 8 (2x vagas), sem PcD, sem cota','remuneracao','R$ 2.849,42 / 40h',
       'estrutura','P1 40 gerais (LP, Mat, Atualidades) + P2 20 especificas; elimina <50 em P1 ou P2; NFPO=(NP1+3*NP2)/4','titulos','max 12 (Dout 6, Mest 4, Esp 2)',
       'inscricoes','06/11 a 07/12/2026','pagamento_ate','2026-12-08','pagamento_confirmado',false,
       'alerta','data da prova 10/01 no cronograma; edital cita tambem 07/01 - confirmar no edital de convocacao',
       'fonte','2027-01_CETREDE_Boa-Viagem-CE/FICHA.md'));
  end if;

  if not exists (select 1 from exams where user_id=u and name='Prefeitura de Contagem 2027') then
    insert into exams(user_id,board_id,name,year,role,area,exam_date,status,registration_date,fee_amount,metadata) values
    (u,b_ibgp,'Prefeitura de Contagem 2027',2027,'Engenheiro Civil (cod. 516)','Engenharia Civil','2027-01-24','ativo',null,100,
     jsonb_build_object('banca','IBGP','edital','Edital 01/2026 Retif. 3 (17/11/2026)','vagas','18 = 7 ampla, 2 PcD, 5 negras, 2 indigenas, 2 quilombolas','concorre_cota','pessoa negra',
       'remuneracao','R$ 10.886,91 + auxilio-alimentacao / 40h','estrutura','45 objetivas (LP10 p2, RLM5 p2, Mun10 p1, Esp20 p3)=100 + discursiva 30 + titulos 6,5',
       'corte','objetiva >=60% sem zerar conteudo; discursiva >=60%','pagamento','pago','horario','14h45-18h45, portoes 13h30-14h30','inscricoes_ate','2026-12-03',
       'fonte','2027-01_IBGP_Contagem-MG/FICHA.md'));
  end if;

  if not exists (select 1 from exams where user_id=u and name='SP Águas 2027') then
    insert into exams(user_id,board_id,name,year,role,area,exam_date,status,registration_date,fee_amount,metadata) values
    (u,b_fgv,'SP Águas 2027',2027,'Especialista em Regulação e Fiscalização de RH I','Gestão de Recursos Hídricos','2027-01-31','ativo','2026-11-18',110,
     jsonb_build_object('banca','FGV','edital','Edital 01/2026 (10/11/2026)','vagas','77 = 73 ampla + 4 PcD (190 total no edital)','remuneracao','R$ 12.070,00 / 40h CLT',
       'estrutura','70 objetivas (20 gerais + 50 especificas; min 8 e 20) conv. 0-50 + discursiva 2 questoes 0-40 (min 10 cada) + titulos 0-10',
       'discursiva_corrigida','308 melhores da enfase','ppi','pontuacao diferenciada (PD), sem cota','isencao','aguardando resultado (04/12 prelim; 17/12 definitivo)',
       'pagamento_ate','2026-12-18','resultado_final','2027-07-16','fonte','2027-01_FGV_SP-Aguas/FICHA.md'));
  end if;

  if not exists (select 1 from exams where user_id=u and name='Maranhão SEAD/STC 2027') then
    insert into exams(user_id,board_id,name,year,role,area,exam_date,status,registration_date,fee_amount,metadata) values
    (u,b_fcc,'Maranhão SEAD/STC 2027',2027,'Auditor – Engenharia (cod. 33)','Engenharia Civil','2027-04-04','ativo',null,250,
     jsonb_build_object('banca','FCC','edital','Edital 01/2026 (17/11/2026)','vagas','2 ampla + 0 PcD + 1 negros = 3','remuneracao','R$ 14.950,78 / 30h',
       'estrutura','80 objetivas (30 gerais p1 + 50 especificas p2) media>=6 sem zerar disciplina + estudo de caso 2 questoes (media>=6) + titulos max 2,30',
       'discursiva_corrigida','24 ampla + 5 negros','inscricoes','14/12/2026 a 29/01/2027','pagamento_ate','2027-02-01','inscrito',false,
       'resultado_final','2027-11-03','fonte','2027-04_FCC_Maranhao-SEAD-Auditor-Engenharia/FICHA.md'));
  end if;
end $$;
