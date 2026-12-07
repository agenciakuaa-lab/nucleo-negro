-- =====================================================================
-- Núcleo Negro Professora Jeruse Romão · Estrutura do banco (Supabase)
-- Cole tudo no SQL Editor e clique em Run. Pode rodar uma vez só.
-- =====================================================================

create extension if not exists pgcrypto;

-- ---------- Perfis da equipe (ligados ao login do Supabase Auth) ----------
create table public.perfis (
  id uuid primary key references auth.users(id) on delete cascade,
  nome text not null default '',
  email text,
  telefone text,
  perfil text not null default 'Colaborador'
    check (perfil in ('Administrador','Responsável de eixo','Colaborador')),
  recebe_email boolean not null default true,
  ativo boolean not null default true,
  criado_em timestamptz not null default now()
);

-- Todo usuário criado/convidado em Authentication ganha um perfil de Colaborador
create or replace function public.criar_perfil_novo_usuario()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  insert into public.perfis (id, email, nome)
  values (new.id, new.email, coalesce(new.raw_user_meta_data->>'nome', split_part(new.email,'@',1)))
  on conflict (id) do nothing;
  return new;
end $$;

create trigger ao_criar_usuario
after insert on auth.users
for each row execute function public.criar_perfil_novo_usuario();

-- ---------- Funções de permissão ----------
create or replace function public.meu_perfil()
returns text language sql stable security definer set search_path = public as $$
  select perfil from public.perfis where id = auth.uid() and ativo
$$;

create or replace function public.eh_admin()
returns boolean language sql stable security definer set search_path = public as $$
  select coalesce(public.meu_perfil() = 'Administrador', false)
$$;

create or replace function public.eh_equipe()
returns boolean language sql stable security definer set search_path = public as $$
  select public.meu_perfil() is not null
$$;

-- ---------- Eixos e responsáveis ----------
create table public.eixos (
  id text primary key,
  nome text not null,
  cor text not null default '#6a5c54',
  icone text not null default 'circulo',
  descricao text not null default '',
  ordem int not null default 0,
  ativo boolean not null default true
);

create table public.eixo_responsaveis (
  eixo_id text references public.eixos(id) on delete cascade,
  usuario_id uuid references public.perfis(id) on delete cascade,
  ordem int not null default 0,
  primary key (eixo_id, usuario_id)
);

create or replace function public.meus_eixos()
returns setof text language sql stable security definer set search_path = public as $$
  select eixo_id from public.eixo_responsaveis where usuario_id = auth.uid()
$$;

-- Pode ver/editar demandas deste eixo? (admin: tudo; responsável: só os seus)
create or replace function public.pode_eixo(e text)
returns boolean language sql stable security definer set search_path = public as $$
  select public.eh_admin()
      or (public.meu_perfil() = 'Responsável de eixo' and e in (select public.meus_eixos()))
$$;

-- ---------- Agendas e atividades ----------
create table public.agendas (
  id uuid primary key default gen_random_uuid(),
  titulo text not null,
  tipo text not null default 'Reunião',
  data date not null,
  hora time,
  eixo_id text references public.eixos(id) on delete set null default 'geral',
  local text,
  situacao text not null default 'Confirmada' check (situacao in ('Solicitada','Confirmada','Realizada')),
  publica boolean not null default true,
  google_ids jsonb not null default '{}'::jsonb,
  criado_por uuid references public.perfis(id) default auth.uid(),
  criado_em timestamptz not null default now()
);

create table public.atividades (
  id uuid primary key default gen_random_uuid(),
  agenda_id uuid references public.agendas(id) on delete set null,
  titulo text not null,
  data date not null,
  municipio text,
  eixo_id text references public.eixos(id) on delete set null default 'geral',
  relato text,
  resultados text,
  criado_por uuid references public.perfis(id) default auth.uid(),
  criado_em timestamptz not null default now()
);

create table public.atividade_fotos (
  id uuid primary key default gen_random_uuid(),
  atividade_id uuid not null references public.atividades(id) on delete cascade,
  caminho text not null,              -- caminho no bucket fotos-atividades
  criado_em timestamptz not null default now()
);

-- ---------- Denúncias ----------
create sequence public.protocolo_seq;

create table public.denuncias (
  id uuid primary key default gen_random_uuid(),
  protocolo text unique not null,
  recebida_em timestamptz not null default now(),
  data_ocorrido date,
  tipo text not null,
  eixo_id text references public.eixos(id) on delete set null default 'geral',
  municipio text not null,
  local text,
  relato text not null,
  anexos jsonb not null default '[]'::jsonb,  -- caminhos no bucket anexos-denuncias
  anonimo boolean not null default false,
  nome text,
  contato text,
  consentimento_lgpd boolean not null check (consentimento_lgpd),
  situacao text not null default 'Recebida'
    check (situacao in ('Recebida','Em acompanhamento','Encaminhada','Concluída')),
  encaminhado_para text
);

create table public.denuncia_historico (
  id uuid primary key default gen_random_uuid(),
  denuncia_id uuid not null references public.denuncias(id) on delete cascade,
  data timestamptz not null default now(),
  texto text not null,
  publico boolean not null default true,
  autor uuid references public.perfis(id) default auth.uid()
);

-- ---------- Participação popular ----------
create table public.participacoes (
  id uuid primary key default gen_random_uuid(),
  criado_em timestamptz not null default now(),
  nome text not null,
  contato text not null,
  municipio text not null,
  interesses text[] not null default '{}',
  eixo_id text references public.eixos(id) on delete set null default 'geral',
  mensagem text,
  situacao text not null default 'Novo' check (situacao in ('Novo','Contatado')),
  consentimento boolean not null check (consentimento)
);

-- ---------- Casas de religiões de matriz africana ----------
create table public.casas (
  id uuid primary key default gen_random_uuid(),
  criado_em timestamptz not null default now(),
  nome text not null,
  tradicao text,
  municipio text not null,
  lideranca text not null,
  whatsapp text,
  email text,
  endereco text,
  visibilidade text not null default 'oculto' check (visibilidade in ('oculto','municipio')),
  relato text,
  consentimento boolean not null check (consentimento)
);

-- ---------- Artigos do blog e relatórios ----------
create table public.artigos (
  id uuid primary key default gen_random_uuid(),
  titulo text not null,
  linha_fina text,
  local text,
  data date not null default current_date,
  eixos text[] not null default '{geral}',
  texto text not null default '',
  capa text,                      -- caminho no bucket capas-blog
  legenda_capa text,
  publicado boolean not null default false,
  origem text not null default 'Artigo' check (origem in ('Artigo','Briefing','Atividade','Balanço')),
  fonte text not null default 'Equipe',
  atividade_id uuid references public.atividades(id) on delete set null,
  criado_por uuid references public.perfis(id) default auth.uid(),
  criado_em timestamptz not null default now(),
  atualizado_em timestamptz not null default now()
);

-- ---------- Configurações (sem chaves: chaves ficam em Secrets) ----------
create table public.integracoes (
  id text primary key,
  nome text not null,
  categoria text,
  etapa int,
  uso text,
  situacao text not null default 'Não configurada'
    check (situacao in ('Não configurada','Em teste','Ativa','Não precisa de chave','Desativada')),
  url text,
  documentacao text,
  global boolean not null default false,
  ultimo_teste timestamptz
);

create table public.calendarios (
  id text primary key,
  nome text not null,
  calendar_id text,
  filtro text not null default 'todos',   -- todos | pub | int | id do eixo
  sentido text not null default 'Núcleo → Google'
);

create table public.prompts (
  id text primary key,
  nome text not null,
  uso text,
  onde text,
  variaveis text,
  texto text not null,
  temperatura numeric,
  resposta_json boolean not null default false,
  atualizado_em timestamptz not null default now()
);

-- ---------- Registros técnicos ----------
create table public.log_integracoes (
  id bigserial primary key,
  integracao text not null,
  operacao text not null,
  sucesso boolean not null,
  detalhe text,
  usuario uuid default auth.uid(),
  criado_em timestamptz not null default now()
);

create table public.fila_envios (
  id bigserial primary key,
  integracao text not null,
  payload jsonb not null,
  tentativas int not null default 0,
  situacao text not null default 'pendente' check (situacao in ('pendente','enviado','falhou')),
  proxima_tentativa timestamptz not null default now(),
  criado_em timestamptz not null default now()
);

create table public.emails_enviados (
  id bigserial primary key,
  eixo_id text,
  para text not null,
  assunto text not null,
  criado_em timestamptz not null default now()
);

create table public.auditoria (
  id bigserial primary key,
  usuario uuid default auth.uid(),
  acao text not null,
  tabela text not null,
  registro uuid,
  criado_em timestamptz not null default now()
);

-- =====================================================================
-- Funções públicas (o site chama estas, sem acesso direto às tabelas)
-- =====================================================================

-- Registrar denúncia e devolver o protocolo
create or replace function public.registrar_denuncia(
  p_tipo text, p_municipio text, p_relato text, p_consentimento boolean,
  p_data_ocorrido date default null, p_local text default null,
  p_anonimo boolean default false, p_nome text default null, p_contato text default null,
  p_eixo text default 'geral', p_anexos jsonb default '[]'::jsonb
) returns text language plpgsql security definer set search_path = public as $$
declare v_proto text; v_id uuid;
begin
  if not coalesce(p_consentimento,false) then raise exception 'Consentimento obrigatório'; end if;
  if length(coalesce(p_relato,'')) < 10 then raise exception 'Relato muito curto'; end if;
  v_proto := 'NNJR-' || to_char(now() at time zone 'America/Sao_Paulo','YYYY') || '-' || lpad(nextval('public.protocolo_seq')::text, 4, '0');
  insert into public.denuncias (protocolo, tipo, municipio, relato, consentimento_lgpd, data_ocorrido, local,
                                anonimo, nome, contato, eixo_id, anexos)
  values (v_proto, p_tipo, p_municipio, p_relato, true, p_data_ocorrido, p_local, coalesce(p_anonimo,false),
          case when p_anonimo then null else p_nome end,
          case when p_anonimo then null else p_contato end,
          coalesce((select id from public.eixos where id = p_eixo), 'geral'), coalesce(p_anexos,'[]'::jsonb))
  returning id into v_id;
  insert into public.denuncia_historico (denuncia_id, texto, publico, autor) values (v_id, 'Denúncia recebida', true, null);
  return v_proto;
end $$;

-- Consulta pública por protocolo: só situação e histórico público
create or replace function public.consultar_protocolo(p_protocolo text)
returns jsonb language sql stable security definer set search_path = public as $$
  select jsonb_build_object(
    'protocolo', d.protocolo, 'tipo', d.tipo, 'municipio', d.municipio,
    'recebida_em', d.recebida_em, 'situacao', d.situacao,
    'historico', coalesce((select jsonb_agg(jsonb_build_object('data', h.data, 'texto', h.texto) order by h.data)
                           from public.denuncia_historico h where h.denuncia_id = d.id and h.publico), '[]'::jsonb))
  from public.denuncias d where d.protocolo = upper(trim(p_protocolo))
$$;

-- Números consolidados para o painel de transparência (sem dados pessoais)
create or replace function public.estatisticas_publicas()
returns jsonb language sql stable security definer set search_path = public as $$
  select jsonb_build_object(
    'casos', (select count(*) from public.denuncias),
    'recebidas', (select count(*) from public.denuncias where situacao = 'Recebida'),
    'em_acompanhamento', (select count(*) from public.denuncias where situacao = 'Em acompanhamento'),
    'encaminhadas', (select count(*) from public.denuncias where situacao = 'Encaminhada'),
    'concluidas', (select count(*) from public.denuncias where situacao = 'Concluída'),
    'agendas_realizadas', (select count(*) from public.agendas where situacao = 'Realizada'),
    'por_eixo', (select coalesce(jsonb_object_agg(eixo_id, n), '{}'::jsonb) from (
        select eixo_id, count(*) n from (select eixo_id from public.denuncias union all select eixo_id from public.participacoes) x group by eixo_id) t),
    'por_municipio', (select coalesce(jsonb_object_agg(municipio, n), '{}'::jsonb) from (
        select municipio, count(*) n from (select municipio from public.denuncias union all select municipio from public.atividades) x
        where municipio is not null group by municipio) t),
    'casas_por_municipio', (select coalesce(jsonb_object_agg(municipio, n), '{}'::jsonb) from (
        select municipio, count(*) n from public.casas where visibilidade = 'municipio' group by municipio) t)
  )
$$;

-- =====================================================================
-- Visões para o perfil Colaborador (sem nome, contato e endereço)
-- =====================================================================
create view public.denuncias_colaborador with (security_barrier) as
  select id, protocolo, recebida_em, data_ocorrido, tipo, eixo_id, municipio, local, relato, anexos,
         anonimo, situacao, encaminhado_para
  from public.denuncias where public.meu_perfil() = 'Colaborador';

create view public.participacoes_colaborador with (security_barrier) as
  select id, criado_em, nome, municipio, interesses, eixo_id, mensagem, situacao
  from public.participacoes where public.meu_perfil() = 'Colaborador';

create view public.casas_equipe with (security_barrier) as
  select id, criado_em, nome, tradicao, municipio, lideranca, visibilidade, relato
  from public.casas where public.eh_equipe();

-- =====================================================================
-- Segurança por linha (RLS)
-- =====================================================================
alter table public.perfis enable row level security;
alter table public.eixos enable row level security;
alter table public.eixo_responsaveis enable row level security;
alter table public.agendas enable row level security;
alter table public.atividades enable row level security;
alter table public.atividade_fotos enable row level security;
alter table public.denuncias enable row level security;
alter table public.denuncia_historico enable row level security;
alter table public.participacoes enable row level security;
alter table public.casas enable row level security;
alter table public.artigos enable row level security;
alter table public.integracoes enable row level security;
alter table public.calendarios enable row level security;
alter table public.prompts enable row level security;
alter table public.log_integracoes enable row level security;
alter table public.fila_envios enable row level security;
alter table public.emails_enviados enable row level security;
alter table public.auditoria enable row level security;

-- Perfis
create policy "equipe vê perfis" on public.perfis for select to authenticated using (public.eh_equipe());
create policy "admin gerencia perfis" on public.perfis for all to authenticated using (public.eh_admin()) with check (public.eh_admin());
create policy "usuário edita o próprio nome e telefone" on public.perfis for update to authenticated
  using (id = auth.uid()) with check (id = auth.uid() and perfil = public.meu_perfil());

-- Eixos (públicos para leitura)
create policy "todos leem eixos" on public.eixos for select to anon, authenticated using (ativo or public.eh_equipe());
create policy "admin gerencia eixos" on public.eixos for all to authenticated using (public.eh_admin()) with check (public.eh_admin());
create policy "todos leem responsáveis" on public.eixo_responsaveis for select to anon, authenticated using (true);
create policy "admin gerencia responsáveis" on public.eixo_responsaveis for all to authenticated using (public.eh_admin()) with check (public.eh_admin());

-- Agendas
create policy "público vê agendas públicas" on public.agendas for select to anon using (publica and situacao <> 'Solicitada');
create policy "equipe vê agendas" on public.agendas for select to authenticated using (public.eh_equipe() or (publica and situacao <> 'Solicitada'));
create policy "equipe cria agendas" on public.agendas for insert to authenticated with check (public.eh_equipe());
create policy "equipe edita agendas" on public.agendas for update to authenticated using (public.eh_equipe()) with check (public.eh_equipe());
create policy "admin exclui agendas" on public.agendas for delete to authenticated using (public.eh_admin());

-- Atividades e fotos (internas)
create policy "equipe vê atividades" on public.atividades for select to authenticated using (public.eh_equipe());
create policy "equipe cria atividades" on public.atividades for insert to authenticated with check (public.eh_equipe());
create policy "equipe edita atividades" on public.atividades for update to authenticated using (public.eh_equipe()) with check (public.eh_equipe());
create policy "admin exclui atividades" on public.atividades for delete to authenticated using (public.eh_admin());
create policy "equipe vê fotos" on public.atividade_fotos for select to authenticated using (public.eh_equipe());
create policy "equipe envia fotos" on public.atividade_fotos for insert to authenticated with check (public.eh_equipe());
create policy "admin exclui fotos" on public.atividade_fotos for delete to authenticated using (public.eh_admin());

-- Denúncias: o público só cria pela função registrar_denuncia; leitura por eixo
create policy "admin e responsável veem denúncias" on public.denuncias for select to authenticated using (public.pode_eixo(eixo_id));
create policy "admin e responsável atualizam denúncias" on public.denuncias for update to authenticated
  using (public.pode_eixo(eixo_id)) with check (public.pode_eixo(eixo_id) or public.eh_admin());
create policy "equipe vê histórico permitido" on public.denuncia_historico for select to authenticated
  using (exists (select 1 from public.denuncias d where d.id = denuncia_id and (public.pode_eixo(d.eixo_id) or public.meu_perfil() = 'Colaborador')));
create policy "equipe registra providência" on public.denuncia_historico for insert to authenticated
  with check (exists (select 1 from public.denuncias d where d.id = denuncia_id and public.pode_eixo(d.eixo_id)));

-- Participação: público envia; equipe lê por eixo
create policy "público envia participação" on public.participacoes for insert to anon, authenticated with check (situacao = 'Novo');
create policy "admin e responsável veem participação" on public.participacoes for select to authenticated using (public.pode_eixo(eixo_id));
create policy "admin e responsável atualizam participação" on public.participacoes for update to authenticated using (public.pode_eixo(eixo_id)) with check (public.pode_eixo(eixo_id));
create policy "admin exclui participação" on public.participacoes for delete to authenticated using (public.eh_admin());

-- Casas: público cadastra; dados completos só para admin
create policy "público cadastra casa" on public.casas for insert to anon, authenticated with check (true);
create policy "admin vê casas completas" on public.casas for select to authenticated using (public.eh_admin());
create policy "admin edita casas" on public.casas for update to authenticated using (public.eh_admin()) with check (public.eh_admin());
create policy "admin exclui casas" on public.casas for delete to authenticated using (public.eh_admin());

-- Artigos: público lê publicados; equipe escreve; admin exclui
create policy "público lê artigos publicados" on public.artigos for select to anon using (publicado);
create policy "equipe lê artigos" on public.artigos for select to authenticated using (publicado or public.eh_equipe());
create policy "equipe cria artigos" on public.artigos for insert to authenticated with check (public.eh_equipe());
create policy "equipe edita artigos" on public.artigos for update to authenticated using (public.eh_equipe()) with check (public.eh_equipe());
create policy "admin exclui artigos" on public.artigos for delete to authenticated using (public.eh_admin());

-- Configurações
create policy "admin gerencia integrações" on public.integracoes for all to authenticated using (public.eh_admin()) with check (public.eh_admin());
create policy "admin gerencia calendários" on public.calendarios for all to authenticated using (public.eh_admin()) with check (public.eh_admin());
create policy "equipe lê prompts" on public.prompts for select to authenticated using (public.eh_equipe());
create policy "admin edita prompts" on public.prompts for all to authenticated using (public.eh_admin()) with check (public.eh_admin());

-- Registros técnicos: só administradores leem
create policy "admin lê log" on public.log_integracoes for select to authenticated using (public.eh_admin());
create policy "admin lê fila" on public.fila_envios for select to authenticated using (public.eh_admin());
create policy "admin lê e-mails" on public.emails_enviados for select to authenticated using (public.eh_admin());
create policy "admin lê auditoria" on public.auditoria for select to authenticated using (public.eh_admin());

-- Permissões das funções e visões
revoke all on function public.registrar_denuncia(text,text,text,boolean,date,text,boolean,text,text,text,jsonb) from public;
grant execute on function public.registrar_denuncia(text,text,text,boolean,date,text,boolean,text,text,text,jsonb) to anon, authenticated;
grant execute on function public.consultar_protocolo(text) to anon, authenticated;
grant execute on function public.estatisticas_publicas() to anon, authenticated;
revoke all on public.denuncias_colaborador, public.participacoes_colaborador, public.casas_equipe from anon;
grant select on public.denuncias_colaborador, public.participacoes_colaborador, public.casas_equipe to authenticated;

-- Atualiza "atualizado_em" dos artigos
create or replace function public.tocar_atualizado() returns trigger language plpgsql as $$
begin new.atualizado_em := now(); return new; end $$;
create trigger artigos_atualizado before update on public.artigos for each row execute function public.tocar_atualizado();

-- =====================================================================
-- Armazenamento de arquivos (Storage)
-- =====================================================================
insert into storage.buckets (id, name, public) values
  ('capas-blog', 'capas-blog', true),
  ('fotos-atividades', 'fotos-atividades', false),
  ('anexos-denuncias', 'anexos-denuncias', false)
on conflict (id) do nothing;

create policy "capas: leitura pública" on storage.objects for select to anon, authenticated using (bucket_id = 'capas-blog');
create policy "capas: equipe envia" on storage.objects for insert to authenticated with check (bucket_id = 'capas-blog' and public.eh_equipe());
create policy "capas: equipe substitui" on storage.objects for update to authenticated using (bucket_id = 'capas-blog' and public.eh_equipe());
create policy "capas: admin apaga" on storage.objects for delete to authenticated using (bucket_id = 'capas-blog' and public.eh_admin());

create policy "fotos: equipe lê" on storage.objects for select to authenticated using (bucket_id = 'fotos-atividades' and public.eh_equipe());
create policy "fotos: equipe envia" on storage.objects for insert to authenticated with check (bucket_id = 'fotos-atividades' and public.eh_equipe());
create policy "fotos: admin apaga" on storage.objects for delete to authenticated using (bucket_id = 'fotos-atividades' and public.eh_admin());

create policy "anexos: público envia" on storage.objects for insert to anon, authenticated with check (bucket_id = 'anexos-denuncias');
create policy "anexos: admin e responsáveis leem" on storage.objects for select to authenticated
  using (bucket_id = 'anexos-denuncias' and public.meu_perfil() in ('Administrador','Responsável de eixo'));
create policy "anexos: admin apaga" on storage.objects for delete to authenticated using (bucket_id = 'anexos-denuncias' and public.eh_admin());
