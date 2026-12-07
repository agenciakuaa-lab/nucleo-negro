-- Prompts da IA visíveis só para administradores
drop policy if exists "equipe lê prompts" on public.prompts;
