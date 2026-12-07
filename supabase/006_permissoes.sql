-- Corrige "permission denied for table ...": libera o acesso das funções do site às tabelas.
-- A segurança continua nas regras por linha (RLS) já criadas: cada perfil só vê o que pode.

grant usage on schema public to anon, authenticated;

-- Leitura (o RLS decide quais linhas cada um vê)
grant select on all tables in schema public to anon, authenticated;

-- Escrita da equipe logada (o RLS decide o que cada perfil pode alterar)
grant insert, update, delete on all tables in schema public to authenticated;

-- Formulários públicos
grant insert on public.participacoes, public.casas to anon;

-- Sequências e funções usadas pelas regras
grant usage, select on all sequences in schema public to anon, authenticated;
grant execute on all functions in schema public to anon, authenticated;

-- Visões internas nunca para visitantes
revoke all on public.denuncias_colaborador, public.participacoes_colaborador, public.casas_equipe from anon;

-- Vale também para tabelas criadas no futuro
alter default privileges in schema public grant select on tables to anon, authenticated;
alter default privileges in schema public grant insert, update, delete on tables to authenticated;
alter default privileges in schema public grant usage, select on sequences to anon, authenticated;
alter default privileges in schema public grant execute on functions to anon, authenticated;
