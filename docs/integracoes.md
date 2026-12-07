# Integrações e APIs: como cada uma deve se comportar

Este documento é a especificação de comportamento das integrações da plataforma do Núcleo Negro Professora Jeruse Romão. Vale para a versão final, com servidor. O protótipo atual roda só no navegador e simula a maior parte destas chamadas.

## Regras gerais (valem para todas)

1. **Chaves só no servidor.** Toda chave fica em variável de ambiente (Vercel ou Supabase Secrets). O navegador nunca recebe chave nenhuma. Chamadas a serviços externos passam por uma função do servidor (Supabase Edge Function ou Vercel Function).
2. **Nada sensível sai sem necessidade.** Relato de denúncia, nome, contato e endereço de vítimas ou de casas de matriz africana nunca vão para serviços de terceiros, exceto o banco (Supabase) e o envio de e-mail ao próprio denunciante, quando ele deixou contato.
3. **Falha não pode perder dado.** Se um serviço externo cair, o registro principal (denúncia, cadastro, atividade) é salvo no banco mesmo assim. O envio externo vai para uma fila (`fila_envios`) e é tentado de novo.
4. **Novas tentativas.** Até 3 tentativas com espera crescente (1 min, 5 min, 30 min). Depois disso, o item fica como `falhou` e aparece em Integrações e APIs → registro de conexão.
5. **Registro de conexão.** Toda chamada grava em `log_integracoes`: integração, data e hora, operação, sucesso ou erro, código de resposta, quem disparou. Nunca grava o conteúdo enviado nem a chave.
6. **Teste de conexão.** O botão "Testar conexão" faz uma chamada mínima e sem efeito colateral (ler uma configuração, listar um item) e atualiza "Último teste".
7. **Desconectar** apaga a chave do servidor, marca a integração como `Não configurada` e desliga os recursos que dependem dela, com aviso na tela.

Situações possíveis de cada integração: `Não configurada`, `Em teste`, `Ativa`, `Não precisa de chave`, `Desativada`.

---

## Etapa 1: estruturação

### Supabase (banco, login, arquivos)

- **Função:** banco Postgres, login da equipe, armazenamento de fotos e anexos.
- **Variáveis:** `SUPABASE_URL`, `SUPABASE_ANON_KEY` (pode ir ao navegador, protegida por RLS), `SUPABASE_SERVICE_ROLE_KEY` (só servidor).
- **Login:** e-mail e senha com segundo fator (MFA) obrigatório para Administrador e Responsável de eixo. Sessão expira após 8 horas sem uso.
- **Regras de acesso (RLS):**
  - Público (sem login): pode inserir denúncia, participação e cadastro de casa; não pode ler nada disso. Lê só artigos publicados, agendas públicas, eixos e números agregados.
  - Colaborador: lê e cria agendas e atividades; vê denúncias sem nome, contato e endereço.
  - Responsável de eixo: vê e atualiza só denúncias e participações dos seus eixos.
  - Administrador: acesso total.
- **Arquivos:** buckets privados `anexos-denuncias` e `fotos-atividades`, e um bucket público `capas-blog`. Anexos são abertos por link temporário (signed URL de 10 minutos). Remover metadados de localização (EXIF) das fotos no envio.
- **Consulta pública por protocolo:** feita por função do servidor, que devolve só situação e histórico marcado como público.
- **Se falhar:** formulário mostra "Não foi possível enviar agora. Tente de novo em alguns minutos." e mantém o texto preenchido na tela. Nunca mostrar mensagem de erro técnica.

### Chave de criptografia

- **Função:** criptografar no banco os campos sensíveis: relato, nome e contato do denunciante, endereço e contato das casas.
- **Variável:** guardada no Supabase Vault. Gerada uma vez; nunca trocada sem rotina de recriptografia.
- **Comportamento:** a descriptografia acontece só no servidor, para perfis autorizados, e cada leitura de denúncia identificada gera registro de auditoria (quem leu e quando).

### Vercel (hospedagem)

- **Função:** publicar o site e o painel, domínio e SSL.
- **Comportamento:** cada envio ao GitHub gera uma versão de pré-visualização protegida por senha; a versão de produção só é atualizada a partir da branch `main`.
- **Variáveis de ambiente:** todas as chaves deste documento que forem usadas por Vercel Functions.

### Google Gemini (IA)

- **Função:** redigir matérias e balanços a partir dos dados. Os prompts estão em `docs/prompts-gemini.md`.
- **Variáveis:** `GEMINI_API_KEY`, `GEMINI_MODEL`.
- **Chamada:** feita pelo servidor, com `system_instruction` (instrução de sistema) e o prompt da tarefa em `contents`. Prompts com resposta em JSON usam `responseMimeType: application/json` e a resposta é validada antes de usar.
- **O que pode ser enviado:** atividades, matérias e números agregados. **Nunca** relato de denúncia no plano gratuito, porque nesse plano o Google pode usar o conteúdo para melhorar seus produtos. Classificação de denúncias só com plano pago e texto anonimizado.
- **Resultado:** sempre salvo como rascunho no Histórico de relatórios ou no Blog. Nada gerado por IA é publicado sem uma pessoa da equipe revisar e clicar em publicar.
- **Se falhar ou passar do limite de uso:** gerar o texto por regras (modelo fixo com os dados) e avisar "Resumo gerado sem IA". Não tentar de novo automaticamente para não consumir a cota.

---

## Etapa 2: lançamento público

### Resend (e-mail)

- **Função:** e-mails transacionais.
- **Variáveis:** `RESEND_API_KEY`, `EMAIL_REMETENTE` (domínio próprio verificado, com SPF, DKIM e DMARC).
- **Quando envia:**
  - Denúncia nova: para administradores e responsáveis do eixo. **O e-mail não traz o relato**, só protocolo, tipo, município e link para o painel.
  - Denúncia identificada: confirmação ao denunciante com o protocolo, se ele deixou e-mail.
  - Novo contato em Participe: para administradores e responsáveis do eixo.
  - Nova casa cadastrada: para administradores e responsáveis de Povos tradicionais, com todos os dados do formulário (nome, tradição, liderança, WhatsApp, e-mail, município, endereço, visibilidade e relato), marcado como confidencial.
  - Mudança de situação marcada como pública: aviso ao denunciante, se deixou e-mail.
- **Destinatários:** usuários com "Receber e-mails" ligado e e-mail cadastrado. Administradores recebem tudo; responsáveis, só os seus eixos.
- **Se falhar:** vai para a fila de envios e segue as regras gerais de nova tentativa.

### Cloudflare Turnstile (antispam)

- **Função:** bloquear robôs nos formulários públicos sem identificar quem denuncia.
- **Variáveis:** `TURNSTILE_SITE_KEY` (navegador), `TURNSTILE_SECRET_KEY` (servidor).
- **Comportamento:** o servidor valida o token antes de salvar. Token inválido: não salva e pede para tentar de novo.
- **Se o serviço estiver fora do ar:** aceitar o envio e marcar como `verificação pendente` para revisão manual. Uma denúncia não pode ser perdida por causa do antispam.

### WhatsApp Cloud API

- **Função:** avisos à equipe e, numa fase futura, receber denúncias por WhatsApp.
- **Variáveis:** `WHATSAPP_TOKEN`, `WHATSAPP_PHONE_ID`, `WHATSAPP_VERIFY_TOKEN` (webhook).
- **Comportamento:** só mensagens com modelos aprovados pela Meta para iniciar conversa. Mensagens nunca trazem o relato da denúncia.
- **Recebimento (futuro):** mensagem recebida vira denúncia com protocolo, e a resposta automática informa o número e os telefones de emergência.

### API de localidades do IBGE

- **Função:** lista oficial dos municípios de Santa Catarina para formulários, filtros e mapa.
- **Sem chave.** Endereço: `https://servicodados.ibge.gov.br/api/v1/localidades/estados/42/municipios`.
- **Comportamento:** baixar uma vez por mês e guardar no banco. O site nunca depende da API em tempo real.
- **Se falhar:** continuar usando a última lista salva.

### OpenStreetMap / Leaflet (mapa)

- **Função:** mapa público com o número de casas e de atendimentos por município.
- **Sem chave.**
- **Comportamento:** o mapa mostra só o município, nunca ponto exato. Respeitar a política de uso dos servidores de mapa do OpenStreetMap (atribuição visível e sem excesso de requisições).

---

## Etapa 3: inteligência e transparência

### Google Agenda por link iCal (4 calendários)

- **Função:** levar as agendas do painel para o Google Agenda, Outlook ou iPhone, sem Google Cloud e sem chave.
- **Como funciona:** cada calendário (`public.calendarios`) tem um `token` secreto. O link `https://nucleonegrojeruse.com.br/agenda/<token>.ics` é servido por `api/agenda.js` (função da Vercel), que chama a RPC `agenda_ical(token)` do Supabase com a chave pública. A RPC só devolve agendas se o token bater.
- **Configuração por calendário:** nome e quais agendas recebe (todas, só públicas, só internas ou de um eixo). No Google Agenda: Outras agendas → + → Do URL.
- **Comportamento:**
  - Sentido único: painel → calendário. Evento criado no Google não volta para o painel.
  - O Google atualiza links assinados no tempo dele (normalmente algumas horas). A Vercel guarda o arquivo por 10 minutos.
  - Agendas com mais de 180 dias no passado saem do feed. Agenda `Solicitada` aparece como provisória.
  - "Gerar link novo" troca o token: o link antigo para de funcionar na hora.
- **Segurança:** o link funciona como senha. Calendário com filtro "todas" ou "internas" expõe agendas internas a quem tiver o link.
- **Se um dia precisar de tempo real ou dos dois sentidos:** usar a Google Calendar API com federação de identidade (Workload Identity Federation com o OIDC da Vercel), que não usa chave JSON. A organização do Google Cloud bloqueia criação de chaves de conta de serviço (`iam.disableServiceAccountKeyCreation`). Conta de serviço já criada: `nucleo-agenda@project-17edf09b-e6d3-4dfe-988.iam.gserviceaccount.com`.

### Plausible (métricas do site)

- **Função:** contar visitas sem cookies e sem rastrear pessoas.
- **Variável:** domínio do site no Plausible.
- **Comportamento:** pode medir a página de denúncia como página vista, mas nunca enviar conteúdo de formulário nem protocolo. Não usar Google Analytics nem pixel de redes sociais nas páginas de denúncia.

### Sentry (monitoramento de erros)

- **Função:** avisar a equipe técnica de erros no site e no painel.
- **Variável:** `SENTRY_DSN`.
- **Comportamento:** remover do relatório de erro qualquer campo de formulário, e-mail, telefone e texto digitado antes do envio.

### n8n (automações)

- **Função:** tarefas agendadas e integrações entre ferramentas, como balanço mensal automático e lembretes de agenda.
- **Comportamento:** o n8n acessa a plataforma só por funções do servidor com chave própria e permissões mínimas, nunca direto pelo banco com a chave de serviço do Supabase.

---

## Variáveis de ambiente (resumo)

| Variável | Onde fica | Etapa |
|---|---|---|
| `SUPABASE_URL`, `SUPABASE_ANON_KEY` | Vercel | 1 |
| `SUPABASE_SERVICE_ROLE_KEY` | Supabase Secrets / Vercel (só servidor) | 1 |
| Chave de criptografia | Supabase Vault | 1 |
| `GEMINI_API_KEY`, `GEMINI_MODEL` | Supabase Secrets | 1 |
| `RESEND_API_KEY`, `EMAIL_REMETENTE` | Supabase Secrets | 2 |
| `TURNSTILE_SITE_KEY` / `TURNSTILE_SECRET_KEY` | Vercel / Supabase Secrets | 2 |
| `WHATSAPP_TOKEN`, `WHATSAPP_PHONE_ID`, `WHATSAPP_VERIFY_TOKEN` | Supabase Secrets | 2 |
| `GOOGLE_SERVICE_ACCOUNT_JSON` | Supabase Secrets | 3 |
| `SENTRY_DSN` | Vercel | 3 |
