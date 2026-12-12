-- Padroniza os Mapas de Boa Viagem e Contagem pelo modelo do Maranhao:
-- (1) itens com 'pos' (nivel por item); (2) cards: nivel, horas de estudo, banca no painel, prova, faltam; (3) vinculos de cadernos de Contagem.
do $$
declare ex uuid; c jsonb; s int; g int; i int; it jsonb; t int; ids uuid[] := array['59ddf38d-0ccb-4bd1-8ec3-42d5dfee9327','f0f05c48-d51d-4e05-9b64-6354d767fe7b']::uuid[];
begin
  foreach ex in array ids loop
    select config into c from exam_map_config where exam_id = ex;
    for s in 0 .. jsonb_array_length(c->'secoes') - 1 loop
      for g in 0 .. jsonb_array_length(c->'secoes'->s->'grupos') - 1 loop
        for i in 0 .. jsonb_array_length(c->'secoes'->s->'grupos'->g->'itens') - 1 loop
          it := c->'secoes'->s->'grupos'->g->'itens'->i;
          select position into t from exam_topics where exam_id = ex and name = it->>'a' limit 1;
          if t is not null then
            c := jsonb_set(c, array['secoes', s::text, 'grupos', g::text, 'itens', i::text, 'pos'], to_jsonb(t));
          end if;
        end loop;
      end loop;
    end loop;
    update exam_map_config set config = c where exam_id = ex;
  end loop;

  -- cards (modelo Maranhao): nivel, horas, banca, prova, faltam
  update exam_map_config set config = jsonb_set(jsonb_set(jsonb_set(config,
      '{cards,1}', '{"k":"Horas de estudo","cls":"","live":"horas"}'::jsonb),
      '{cards,2}', '{"d":"banca única; multibanca não entra","k":"CETREDE no painel","cls":"a","live":"banca"}'::jsonb),
      '{cards,3,d}', to_jsonb('08h às 12h · local sai em 14/01 · elimina: P1 (40 q) menos de 20 acertos; P2 (20 q) menos de 10'::text))
   where exam_id = '59ddf38d-0ccb-4bd1-8ec3-42d5dfee9327';
  update exam_map_config set config = jsonb_set(jsonb_set(config,
      '{cards,2}', '{"d":"banca única; multibanca não entra","k":"IBGP no painel","cls":"a","live":"banca"}'::jsonb),
      '{cards,3,d}', to_jsonb('específicas 20 q × 3 pts = 60 de 100 · discursiva 30 pts · títulos até 6,5 · elimina: menos de 60 pontos ou zerar um conteúdo (RL tem só 5 q)'::text))
   where exam_id = 'f0f05c48-d51d-4e05-9b64-6354d767fe7b';
end $$;

insert into exam_topic_question_sets (user_id, topic_id, question_set_id)
select 'b0d56062-0a37-48de-ae34-5aa79be0aa2a', t.id, v.qid
from (values (1,'01a9dea2-8fbf-44a6-a042-7bf34f342adf'::uuid),(1,'acb54a8b-50cd-41ac-9d8c-767a56b08c9f'::uuid),(1,'e94c1e2f-f88f-4681-828e-faacea576875'::uuid),(1,'737359e1-2bff-4499-b17a-7b9c7b78b563'::uuid),(1,'1489758d-f237-468e-8453-e0f1bc2a35f9'::uuid),(1,'ec2f78c2-9c4d-4022-85eb-a8c031e834e4'::uuid),(2,'45925647-aa80-4254-9a65-59d9909c0cb6'::uuid),(2,'2cdfb220-5dd8-407e-b154-395a2131e2a1'::uuid),(2,'2b892428-6c8e-4da9-9934-3b43a2e39c2b'::uuid),(2,'ebe9a080-d1a1-4a4c-84b1-10a6af319a59'::uuid),(2,'ef9fa710-b042-4d62-8082-5bb31aeba909'::uuid),(3,'9a74cf54-ea7a-437d-9bcd-5562e52dc1e2'::uuid),(3,'7cd55a4a-3959-433a-b873-b5fdc6e0e4cd'::uuid),(4,'1dbe5fe0-be9d-42c5-858c-4812ce0904bc'::uuid),(4,'0b0a57b2-02a3-4269-987d-323dbf6ba3e4'::uuid),(4,'e7f4c7e3-6e25-4956-a448-d33904f08f43'::uuid),(4,'cb06b487-02a4-40da-9f43-2bc6ac5e598b'::uuid),(4,'55b7f410-4111-4582-a293-6f7af79c2bfd'::uuid),(4,'41123651-e25b-4705-93b7-f9950a0d4ff7'::uuid),(4,'7c3eea26-cb8d-40ca-9228-bbf325518bd5'::uuid),(4,'e484afe9-240e-4d1f-8b0c-da50f81563b1'::uuid),(4,'35d53c95-56c1-4c6b-a631-88406cca0f2a'::uuid),(4,'a3510b12-a5ff-4d47-a694-5e0244141dc1'::uuid),(4,'33e747c4-2d67-4fa5-85ce-7cecf4c44faa'::uuid),(4,'9eb21257-3252-41f7-9570-3e4a191cb64c'::uuid),(4,'2608fc09-7872-4f8d-a1ee-d262984e997c'::uuid),(4,'b5ef9386-1337-4cac-904e-d852f30ab2c3'::uuid),(5,'770771f0-b850-4641-a119-45c8ecd16bcd'::uuid),(5,'31cfd398-523e-42be-8d61-4fffac36f33a'::uuid),(5,'0ed0c142-12b7-4b89-83c4-8317ff7d47e2'::uuid),(5,'33495449-2305-46e1-bd4a-16ecea51372f'::uuid),(5,'da0c5595-aeb2-4ebf-b68e-79fed2adc9e3'::uuid),(6,'f5d116cb-d4b8-4468-a1b9-6fdfd66210ea'::uuid),(6,'de0172f9-11e0-42f0-add6-0d29f6c501b3'::uuid),(6,'efab5b69-694e-4a00-a357-b0ec64f29904'::uuid),(6,'f7e48a1f-1b4a-4e6c-b232-7884d352e475'::uuid),(6,'b2e440f7-987e-4591-8252-8e871d96c855'::uuid),(7,'85b9e1b6-661b-4c90-90de-2904ccd31c75'::uuid),(8,'a27e5b10-2b50-4f26-b4bf-4236b218429f'::uuid),(8,'2c1f5b15-b8e8-4083-aaf1-acda1b6dafb1'::uuid),(8,'484f1507-e800-40b7-b50d-4b3f555a6339'::uuid),(9,'f57e40ba-a39e-4d3e-90c9-a4019d79d7ae'::uuid),(9,'577576e2-cee0-46ed-bba9-d10a4f216305'::uuid),(11,'397b3dd0-f00c-4cff-adcf-f3b2fd5f1e39'::uuid),(11,'9ca658b1-97e6-4328-b331-88d7f679cd3d'::uuid),(11,'5207ae61-4d78-4d26-ad51-bb24a8d544ce'::uuid),(11,'d35e0b32-aa2f-48e3-9aa5-ff3e7e3ae4b1'::uuid),(11,'a540fb6b-d610-43e7-a694-f064b6a13025'::uuid),(11,'6b22278f-7005-482e-95a5-7f8515323075'::uuid),(11,'55fcecb4-b2b9-475a-9e55-e2ae0f2042c0'::uuid),(11,'599affb0-4322-4e24-84e0-ca966ed569ea'::uuid),(11,'468df7ae-7de0-4155-bc8a-c2cbb08e3d96'::uuid),(11,'11f5ee73-99b8-4f77-95b9-9598f3ef5108'::uuid),(11,'14eb5c42-4756-417e-93f5-1766601b5464'::uuid),(11,'f3be810b-17f0-4ba1-bfbb-317d41c6f9d6'::uuid),(12,'0eafd55c-36a6-4738-b728-d0274f973465'::uuid),(13,'ff108531-8c3e-43fc-b6cf-68060c55def6'::uuid),(13,'6d2b7533-a367-4e10-9862-dcd3ac13ecb1'::uuid),(13,'c32340e5-5863-4926-a140-48667b779131'::uuid),(13,'6b6df9e4-9997-4942-b38e-f68a5bbffa36'::uuid),(13,'e1d21049-17be-4dce-bf74-7b5789e2b65b'::uuid),(13,'f9d0d0d5-fdd6-4062-aa17-a0229f19c650'::uuid),(14,'9a4a5950-0c09-459a-bb88-4d5b5c2896f3'::uuid),(14,'8754948b-53e7-43f8-840a-4ada30359dd5'::uuid),(14,'42bb00b7-0fee-43a8-9408-1ea7dd69b85f'::uuid),(14,'e1f27214-e1f3-4536-9fe2-f7faa4d061ab'::uuid),(14,'09dd7f1d-5bdc-4f9a-baad-dc445afc1256'::uuid),(16,'69afef72-b7ff-4c37-bdad-0bf845ce4da8'::uuid),(17,'30c3143a-e316-4b8a-b8c9-0b9ea81ab6f8'::uuid),(18,'1aa0e479-475d-4576-8ca4-7ac285cdca29'::uuid),(20,'4b93161c-2d0a-4f36-ab71-81a4c2f3d043'::uuid),(22,'11262832-d8d7-42ea-92f7-d23fa60ed06f'::uuid),(23,'984f1a53-be10-4bed-8ff3-9b19596d3e25'::uuid),(25,'b91e09ac-bab5-417e-b396-8cedc76f3cc0'::uuid),(26,'0fbf1108-fa5c-409b-b0f5-1c14abd08808'::uuid),(26,'160b8546-4d55-4045-b175-028f6812cf2f'::uuid),(27,'ad02b065-bdee-47cf-98b9-d8714a3905f4'::uuid),(28,'7a4e8ae8-8c5c-4fb7-b61d-05be1feafa91'::uuid),(28,'96f31fb6-366e-4853-85f4-a67b25f95f0c'::uuid),(28,'9f643063-5c84-4a6d-8a87-fedc0197d229'::uuid),(34,'b20c2c54-1219-4419-8519-060caec5e8ef'::uuid),(38,'0b49a975-65e9-4568-a80f-270697e25b13'::uuid)) as v(pos, qid)
join exam_topics t on t.exam_id = 'f0f05c48-d51d-4e05-9b64-6354d767fe7b' and t.position = v.pos
where exists (select 1 from question_sets q where q.id = v.qid)
  and not exists (select 1 from exam_topic_question_sets x where x.topic_id = t.id and x.question_set_id = v.qid);
