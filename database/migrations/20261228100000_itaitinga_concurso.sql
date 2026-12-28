-- Itaitinga/CE (IDIB), Engenheiro Civil: banca, concurso e disciplinas. Fonte: Edital 01/2026 de 24/12/2026
-- (Dropbox\Concursos\2027\2027-03_IDIB_Itaitinga-CE-Eng-Civil\01_edital). Idempotente; so acrescenta linhas novas.
do $$
declare
  u uuid := 'b0d56062-0a37-48de-ae34-5aa79be0aa2a';
  b_idib uuid; e_id uuid;
begin
  select id into b_idib from exam_boards where user_id=u and name='IDIB';
  if b_idib is null then insert into exam_boards(user_id,name) values (u,'IDIB') returning id into b_idib; end if;

  select id into e_id from exams where user_id=u and name='Prefeitura de Itaitinga 2027';
  if e_id is null then
    insert into exams(user_id,board_id,name,year,role,area,exam_date,status,registration_date,fee_amount,metadata) values
    (u,b_idib,'Prefeitura de Itaitinga 2027',2027,'Engenheiro Civil','Engenharia Civil','2027-03-21','ativo',null,145,
     $json${"banca": "IDIB", "edital": "Edital 01/2026 (24/12/2026)", "vagas": "1 ampla + 0 PcD + 1 cadastro reserva (Engenheiro Civil); edital total 251 imediatas + 173 CR", "remuneracao": "R$ 8.614,68 / 40h", "estrutura": "60 objetivas: LP 20 + Municipio 5 + RLM 5 (peso 1) + Especificos 30 (peso 2) = 90 pontos; titulos classificatorios max 6 (Dout 3, Mest 2, Esp 1)", "corte": "minimo 50% em cada disciplina e 50% do total (45 de 90); eliminatoria e classificatoria", "horario": "tarde 14h as 18h (4h), 21/03/2027", "inscricoes": "24/12/2026 a 25/01/2027", "pagamento_ate": "2027-01-25", "inscrito": false, "resultado_final": "2027-06-03", "fonte": "2027-03_IDIB_Itaitinga-CE-Eng-Civil/FICHA.md"}$json$::jsonb)
    returning id into e_id;
  end if;

  insert into exam_disciplines(user_id, exam_id, discipline_id, weight)
  select u, e_id, d.id, v.w::weight_level
  from (values ('Língua Portuguesa','baixo'),('Raciocínio Lógico','baixo'),('Matemática','baixo'),
               ('Edificações','alto'),('PNFL','alto'),('Obras Hídricas','alto'),('Direito Administrativo','alto'),('Ética no Serviço Público','baixo')) as v(n,w)
  join disciplines d on d.name = v.n
  where not exists (select 1 from exam_disciplines x where x.exam_id=e_id and x.discipline_id=d.id);
end $$;
