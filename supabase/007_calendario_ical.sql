-- 007 · Agendas no Google Agenda (e Outlook, iPhone) por link iCal, sem Google Cloud.
-- Cada um dos 4 calendários ganha um token secreto. O link
--   https://nucleonegrojeruse.com.br/agenda/<token>.ics
-- devolve as agendas conforme o filtro do calendário (todas, públicas, internas ou um eixo).
-- Rode uma vez no SQL Editor do Supabase.

alter table public.calendarios
  add column if not exists token text;

update public.calendarios
   set token = replace(gen_random_uuid()::text || gen_random_uuid()::text, '-', '')
 where token is null;

alter table public.calendarios
  alter column token set default replace(gen_random_uuid()::text || gen_random_uuid()::text, '-', ''),
  alter column token set not null;

create unique index if not exists calendarios_token_idx on public.calendarios(token);

-- Feed: só responde a quem tem o token. Não expõe a tabela de calendários.
create or replace function public.agenda_ical(p_token text)
returns table (
  id uuid, titulo text, tipo text, data date, hora time,
  eixo text, local text, situacao text, publica boolean,
  calendario text, atualizado timestamptz
)
language sql
stable
security definer
set search_path = public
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
   order by a.data, a.hora nulls first
   limit 1000;
$$;

revoke all on function public.agenda_ical(text) from public;
grant execute on function public.agenda_ical(text) to anon, authenticated;
