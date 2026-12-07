-- 009 · Endereço amigável dos artigos (até 5 palavras-chave do título).
-- O painel preenche o slug sozinho na primeira vez que a administração entra.
alter table public.artigos add column if not exists slug text;
create unique index if not exists artigos_slug_idx on public.artigos(slug) where slug is not null;
