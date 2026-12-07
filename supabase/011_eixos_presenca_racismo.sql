-- 011 · Eixo geral passa a se chamar "Presença Núcleo Negro"
--       e "Racismo e discriminação" vira um eixo próprio.
update public.eixos
   set nome = 'Presença Núcleo Negro',
       descricao = 'Agendas, atividades e demandas gerais do Núcleo Negro Professora Jeruse Romão.'
 where id = 'geral';

insert into public.eixos (id, nome, cor, icone, descricao, ordem) values
  ('racismo', 'Racismo e discriminação', '#9c2f1a', 'maos',
   'Casos de racismo, injúria racial e discriminação contra a população negra.', 6)
on conflict (id) do nothing;
