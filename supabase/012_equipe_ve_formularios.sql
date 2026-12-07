-- 012 · Toda a equipe vê todas as agendas e todos os formulários enviados pelo site.
-- Administração e responsáveis de eixo veem tudo, com contatos.
-- Colaborador continua vendo pelas visões sem nome, contato e endereço (já mostram todos os registros).
-- Alterar continua restrito: administração e responsáveis do eixo do registro.

drop policy if exists "admin e responsável veem denúncias" on public.denuncias;
create policy "admin e responsáveis veem denúncias" on public.denuncias for select to authenticated
  using (public.eh_admin() or public.meu_perfil() = 'Responsável de eixo');

drop policy if exists "admin e responsável veem participação" on public.participacoes;
create policy "admin e responsáveis veem participação" on public.participacoes for select to authenticated
  using (public.eh_admin() or public.meu_perfil() = 'Responsável de eixo');

drop policy if exists "equipe vê histórico permitido" on public.denuncia_historico;
create policy "equipe vê histórico" on public.denuncia_historico for select to authenticated
  using (public.eh_equipe());
