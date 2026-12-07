-- 008 · Agendas importadas do Google Agenda não voltam para os links iCal (evita duplicar no Google).
create or replace function public.agenda_ical(p_token text)
returns table (
  id uuid, titulo text, tipo text, data date, hora time,
  eixo text, local text, situacao text, publica boolean,
  calendario text, atualizado timestamptz
)
language sql stable security definer set search_path = public
as $$
  select a.id, a.titulo, a.tipo, a.data, a.hora,
         coalesce(e.nome, a.eixo_id), a.local, a.situacao, a.publica,
         c.nome, a.criado_em
    from public.calendarios c
    join public.agendas a
      on c.filtro = 'todos'
      or (c.filtro = 'pub' and a.publica)
      or (c.filtro = 'int' and not a.publica)
      or (c.filtro = a.eixo_id)
    left join public.eixos e on e.id = a.eixo_id
   where length(coalesce(p_token, '')) >= 32
     and c.token = p_token
     and a.data >= current_date - 180
     and not (coalesce(a.google_ids, '{}'::jsonb) ? 'uid')
   order by a.data, a.hora nulls first
   limit 1000;
$$;
