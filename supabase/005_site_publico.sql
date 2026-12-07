-- Ajustes para ligar o site ao banco · rode no SQL Editor

-- 1) Nomes dos responsáveis por eixo, visíveis no site (só nome, sem e-mail)
create or replace view public.responsaveis_publico as
  select r.eixo_id, p.nome, r.ordem
  from public.eixo_responsaveis r join public.perfis p on p.id = r.usuario_id
  where p.ativo;
grant select on public.responsaveis_publico to anon, authenticated;

-- 2) Dados não secretos de cada integração (URLs, IDs, nomes). Chaves secretas NÃO vão aqui.
alter table public.integracoes add column if not exists dados jsonb not null default '{}'::jsonb;
alter table public.integracoes add column if not exists registro jsonb not null default '[]'::jsonb;

-- 3) Perfil de quem está logado (o próprio usuário sempre consegue ler o seu)
create policy "usuário lê o próprio perfil" on public.perfis for select to authenticated using (id = auth.uid());

-- 4) Equipe pode registrar avisos de e-mail (a fila real de envio fica no servidor)
create policy "equipe registra e-mails" on public.emails_enviados for insert to authenticated with check (public.eh_equipe());
create policy "equipe lê e-mails" on public.emails_enviados for select to authenticated using (public.eh_equipe());
