-- Rode DEPOIS de convidar as pessoas em Authentication → Users → Invite user.
-- Troque os e-mails abaixo pelos e-mails reais e rode.

-- 1) Administração (quem gerencia tudo)
update public.perfis set perfil = 'Administrador', nome = 'Administração do Núcleo'
where email = 'nucleonegrojeruse@gmail.com';

-- 2) Responsáveis de eixo
update public.perfis set perfil = 'Responsável de eixo', nome = 'Luís BL'              where email = 'EMAIL_DO_LUIS';
update public.perfis set perfil = 'Responsável de eixo', nome = 'Patrícia de Oliveira' where email = 'EMAIL_DA_PATRICIA';
update public.perfis set perfil = 'Responsável de eixo', nome = 'Mirê'                 where email = 'EMAIL_DA_MIRE';

-- 3) Quem responde por cada eixo (a ordem define quem aparece primeiro no site)
insert into public.eixo_responsaveis (eixo_id, usuario_id, ordem)
select v.eixo, p.id, v.ordem
from (values
  ('moradia','EMAIL_DA_PATRICIA',1), ('moradia','EMAIL_DO_LUIS',2),
  ('povos','EMAIL_DA_PATRICIA',1),   ('povos','EMAIL_DO_LUIS',2),
  ('quilombos','EMAIL_DO_LUIS',1),   ('quilombos','EMAIL_DA_PATRICIA',2),
  ('lgbt','EMAIL_DA_MIRE',1),        ('lgbt','EMAIL_DO_LUIS',2), ('lgbt','EMAIL_DA_PATRICIA',3),
  ('saude','EMAIL_DA_MIRE',1),       ('saude','EMAIL_DO_LUIS',2), ('saude','EMAIL_DA_PATRICIA',3)
) as v(eixo, email, ordem)
join public.perfis p on p.email = v.email
on conflict do nothing;

-- Conferir
select p.nome, p.email, p.perfil, string_agg(r.eixo_id, ', ' order by r.eixo_id) as eixos
from public.perfis p left join public.eixo_responsaveis r on r.usuario_id = p.id
group by p.nome, p.email, p.perfil order by p.perfil, p.nome;
