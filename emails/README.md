# Modelos de e-mail (Resend)

Cada arquivo `.html` é um e-mail pronto, com variáveis entre `{{chaves}}` preenchidas pelo servidor no envio. O assunto está no comentário da primeira linha.

Antes de usar, envie `logo-email.png` para o bucket público `capas-blog` do Supabase (o endereço da imagem já está nos modelos).

| Arquivo | Para | Assunto |
|---|---|---|
| `equipe-nova-denuncia.html` | Para a equipe | Nova denúncia {{protocolo}} · {{tipo}} em {{municipio}} |
| `equipe-denuncia-eixo.html` | Para a equipe | Denúncia {{protocolo}} agora está no eixo {{eixo}} |
| `equipe-participe.html` | Para a equipe | Novo contato em Participe: {{nome_participante}} ({{municipio}}) |
| `equipe-nova-casa.html` | Para a equipe | Nova casa de matriz africana cadastrada em {{municipio}} |
| `equipe-nova-atividade.html` | Para a equipe | Nova atividade registrada: {{titulo}} |
| `denunciante-recebida.html` | Para quem denunciou | Recebemos sua denúncia · protocolo {{protocolo}} |
| `denunciante-atualizacao.html` | Para quem denunciou | Atualização da sua denúncia {{protocolo}} |

**Regras:** e-mails da equipe nunca levam relato, contato ou endereço; só o protocolo e o link do painel. E-mails para quem denunciou só são enviados se a denúncia for identificada e houver e-mail. `{{papel}}` = "administradora/administrador" ou "responsável pelo eixo X".
