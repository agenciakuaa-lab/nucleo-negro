# Plataforma Núcleo Negro Professora Jeruse Romão

Plataforma digital do Núcleo Negro Professora Jeruse Romão, do mandato do deputado estadual Marquito (PSOL-SC): site público de notícias, participação e denúncias, e área interna de gestão da equipe.

> **Estado atual: protótipo navegável.** Tudo roda no navegador e os dados ficam no `localStorage` de quem acessa. Os formulários ainda **não enviam dados ao Núcleo**. Não divulgue o link ao público antes de ligar o banco de dados (etapa 1).

## Arquivos

| Arquivo | O que é |
|---|---|
| `index.html` | Site público: home em formato de portal, O Núcleo, eixos, notícias, agenda, denúncia, acompanhamento por protocolo, Participe, cadastro de casas de matriz africana, transparência. O botão "Área da equipe" (`/#equipe`) abre o painel. |
| `equipe.html` | Mesma aplicação abrindo direto na área da equipe. |
| `docs/prompts-gemini.md` | Os 8 prompts usados com a API do Google Gemini. |
| `docs/integracoes.md` | Como cada API deve se comportar: quando é chamada, o que pode enviar, o que fazer se falhar, variáveis de ambiente. |
| `.env.example` | Lista das variáveis de ambiente, sem valores. |
| `vercel.json` | Configuração de publicação na Vercel (sem indexação no Google enquanto é protótipo). |

## Área da equipe

Login de teste: escolha um usuário e use qualquer senha.

- Visão geral, Agendas (pública ou interna), Atividades (carrossel de agendas passadas sem registro), Denúncias (com busca), Participação, Casas de matriz africana
- Histórico de relatórios (resumos e balanços com IA) e Blog: publicar artigos
- Eixos e responsáveis (mais de um responsável por eixo), Usuários e e-mails, Integrações e APIs, Prompts da IA
- Perfis: Administrador (tudo), Responsável de eixo (só os próprios eixos), Colaborador (sem contatos nem endereços)

## Próximas etapas

1. **Estruturação:** Supabase (Postgres, Auth com 2 fatores, Storage, RLS por perfil), criptografia de relatos e endereços, migração dos artigos e fotos.
2. **Lançamento público:** Resend (e-mails), Cloudflare Turnstile (antispam), WhatsApp Cloud API, municípios do IBGE, mapa por município.
3. **Inteligência e transparência:** Gemini pelo servidor (chave em variável de ambiente), Google Agenda por link iCal (4 calendários, sem Google Cloud), Observatório da População Negra em SC, Plausible e Sentry.

## Regras de privacidade

- Relatos de denúncia nunca vão para a IA no plano gratuito do Gemini. Só anonimizados e com plano pago.
- Endereços de casas de religiões de matriz africana só aparecem para administradores e nunca no site.
- Chaves de API ficam nas variáveis de ambiente do servidor (Vercel e Supabase), nunca no código.
