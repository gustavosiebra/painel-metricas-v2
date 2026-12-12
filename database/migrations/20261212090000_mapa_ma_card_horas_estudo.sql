-- Mapa Maranhao: card "Pontos cegos" (valor fixo) substituido por "Horas de estudo" (ao vivo, calculado no frontend)
update exam_map_config
   set config = jsonb_set(config,'{cards,1}','{"k":"Horas de estudo","live":"horas","cls":""}'::jsonb)
 where exam_id = '5cec16fa-6125-488b-83ad-3d4fda27366f';
