-- 010 · Transparência só para a equipe: os números de atendimento deixam de ser públicos.
revoke execute on function public.estatisticas_publicas() from anon, public;
grant execute on function public.estatisticas_publicas() to authenticated;
