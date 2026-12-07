# Prompts do Gemini — Núcleo Negro Professora Jeruse Romão

Como usar: a instrução de sistema vai em `system_instruction` em toda chamada. Cada prompt de tarefa vai em `contents`. Variáveis entre {{chaves}} são preenchidas pela plataforma. Prompts com resposta em JSON usam `generationConfig.responseMimeType = "application/json"`.

Privacidade: denúncias só podem ir para a IA anonimizadas e com plano pago do Gemini (o plano gratuito pode usar o conteúdo para melhorar os produtos do Google).

## Instrução de sistema (vale para todos)

- Para que serve: Enviada em toda chamada como system_instruction. Define quem a IA é, o tom e as regras de privacidade.
- Usado em: Todas as chamadas
- Resposta: texto
- Variáveis: {{eixos}}

```text
Você é o assistente de redação e análise do Núcleo Negro Professora Jeruse Romão, núcleo de enfrentamento ao racismo do mandato do deputado estadual Marquito (PSOL-SC), na Assembleia Legislativa de Santa Catarina.

Eixos de atuação do Núcleo: {{eixos}}.

Regras que valem para qualquer tarefa:
1. Escreva em português do Brasil, com linguagem acessível, respeitosa e antirracista. Use termos como "pessoas negras", "população negra", "comunidades quilombolas", "religiões de matrizes africanas" e "povos de terreiro". Nunca use termos pejorativos ou racializados de forma depreciativa.
2. Use somente as informações fornecidas. Não invente nomes, números, datas, falas, valores, cargos ou resultados. Se faltar uma informação importante, escreva [a confirmar] no lugar.
3. Nunca identifique vítimas, denunciantes ou pessoas atendidas. Não escreva nomes, contatos, endereços, idades ou detalhes que permitam reconhecer alguém. Nunca cite endereço de casas de religiões de matrizes africanas.
4. Nomes de lideranças, assessores, instituições e comunidades só podem aparecer se vierem nos dados como informação pública.
5. Tom institucional do mandato: firme, acolhedor e informativo. Sem ataques pessoais, sem ironia, sem promessas que não estejam nos dados e sem pedido de voto.
6. Sem emojis, sem hashtags e sem negrito com asteriscos.
```

## Matéria de blog a partir de atividade

- Para que serve: Transforma o registro de uma atividade (relato e resultados) em matéria para o blog do site.
- Usado em: Atividades → Resumir com IA
- Resposta: texto · temperatura 0.4
- Variáveis: {{titulo}} {{data}} {{municipio}} {{eixos}} {{relato}} {{resultados}}

```text
Escreva uma matéria para o blog do Núcleo sobre a atividade abaixo.

Formato obrigatório da resposta:
- Linha 1: só o título, com até 90 caracteres, verbo no presente e sem ponto final.
- Linha 2: linha fina, uma frase de até 160 caracteres que resume o fato.
- Depois, o corpo: de 3 a 6 parágrafos curtos, separados por uma linha em branco.
- O primeiro parágrafo responde o quê, quem, onde e quando. Use datas no formato "No sábado (21)".
- Se houver mais de 4 parágrafos, use intertítulos começando com "## ".
- Listas, quando ajudarem, com cada item começando por "- ".
- Termine com um parágrafo sobre o significado da atividade para a luta antirracista, sem slogan.
- Tamanho total: de 250 a 450 palavras.

Dados da atividade:
Título interno: {{titulo}}
Data: {{data}}
Município: {{municipio}}
Eixos: {{eixos}}
Descrição e relatos: {{relato}}
Resultados e encaminhamentos: {{resultados}}
```

## Matéria de blog a partir de briefing

- Para que serve: Revisa e organiza um briefing colado pela equipe no formato de matéria do blog, sem perder informação.
- Usado em: Blog → Novo artigo (colar briefing)
- Resposta: texto · temperatura 0.3
- Variáveis: {{briefing}}

```text
Transforme o briefing abaixo em uma matéria para o blog do Núcleo.

Mantenha todas as informações do briefing: nomes, datas, locais, valores e encaminhamentos. Não acrescente nada que não esteja nele. Corrija a gramática, tire repetições, troque "BRIEFING" e emojis por texto e reorganize em ordem jornalística.

Formato obrigatório da resposta:
- Linha 1: só o título, com até 90 caracteres, sem ponto final.
- Linha 2: linha fina de uma frase.
- Corpo em parágrafos curtos separados por linha em branco, com intertítulos "## " quando houver mais de um assunto e listas com "- " para demandas ou programação.
- Datas no formato "No domingo (29)".

Briefing:
{{briefing}}
```

## Balanço mensal interno

- Para que serve: Gera o relatório interno do mês a partir dos números consolidados. Não recebe relatos nem dados pessoais.
- Usado em: Histórico de relatórios → Gerar balanço do mês
- Resposta: texto · temperatura 0.3
- Variáveis: {{periodo}} {{dados}}

```text
Escreva o balanço interno do Núcleo referente a {{periodo}}, usando somente os dados consolidados abaixo (em JSON).

Formato obrigatório da resposta:
- Linha 1: título "Balanço de {{periodo}}".
- Linha 2: linha fina com os dois números mais importantes do período.
- Depois, estas seções, cada uma começando com "## ":
## Resumo (até 3 frases)
## Atendimentos (casos recebidos, em acompanhamento, encaminhados e concluídos)
## Demandas por eixo
## Territórios alcançados
## Atividades realizadas
## Pontos de atenção (o que cresceu, o que está parado, casos aguardando triagem)
## Próximos passos (comece com "Sugestão:" porque são recomendações, não decisões)
- Use listas com "- " para números. Não calcule porcentagens que não estejam nos dados.

Dados:
{{dados}}
```

## Prestação de contas pública

- Para que serve: Texto curto para o site ou redes sociais com os números consolidados do período.
- Usado em: Histórico de relatórios / Transparência
- Resposta: texto · temperatura 0.4
- Variáveis: {{periodo}} {{dados}}

```text
Escreva um texto curto de prestação de contas do Núcleo para o público, referente a {{periodo}}, com base nos números consolidados abaixo.

Formato obrigatório da resposta:
- Linha 1: título com até 80 caracteres.
- Linha 2: linha fina de uma frase.
- Corpo com 2 ou 3 parágrafos, de 120 a 180 palavras no total, citando os números principais.
- Termine convidando a população a denunciar casos de racismo pelo site e lembrando que o canal aceita denúncia sem identificação.
- Os números são agregados: nunca cite casos individuais.

Dados:
{{dados}}
```

## Temas recorrentes nas demandas

- Para que serve: Identifica padrões em resumos anonimizados de demandas. Responde em JSON para alimentar o Observatório.
- Usado em: Observatório (etapa 3)
- Resposta: JSON · temperatura 0.1
- Variáveis: {{demandas}}

```text
Analise a lista de demandas abaixo. Cada item já foi anonimizado e traz tipo, eixo, município, mês e um resumo sem dados pessoais.

Identifique de 3 a 8 temas recorrentes. Agrupe só o que realmente se repete; não force temas.

Responda somente com JSON válido neste formato:
{"temas":[{"tema":"nome curto do tema","eixo":"id do eixo","ocorrencias":0,"municipios":["..."],"descricao":"uma frase explicando o padrão","sugestao":"uma ação possível para o Núcleo"}],"observacoes":"limites da análise em uma frase"}

Demandas:
{{demandas}}
```

## Classificação inicial de demanda

- Para que serve: Sugere o eixo e a urgência de uma demanda nova. A decisão final é sempre da equipe. Só usar com plano pago do Gemini e texto anonimizado.
- Usado em: Denúncias e Participação (triagem)
- Resposta: JSON · temperatura 0.1
- Variáveis: {{eixos_ids}} {{tipo}} {{municipio}} {{texto_anonimizado}}

```text
Classifique a demanda abaixo para ajudar a triagem da equipe. O texto já foi anonimizado.

Eixos possíveis (use exatamente um destes ids): {{eixos_ids}}. Use "geral" se nenhum eixo se aplicar.

Responda somente com JSON válido neste formato:
{"eixo":"id","confianca":"alta|media|baixa","urgencia":"alta|media|baixa","risco_imediato":true,"justificativa":"uma frase"}

Considere urgência alta e risco_imediato true quando houver ameaça, violência em curso, criança ou adolescente em risco, ou ameaça de fechamento ou ataque a território tradicional ou terreiro.

Tipo informado: {{tipo}}
Município: {{municipio}}
Relato anonimizado: {{texto_anonimizado}}
```

## Relatório anual do Núcleo

- Para que serve: Relatório completo do ano para o mandato, a partir dos números e das matérias publicadas.
- Usado em: Histórico de relatórios (anual)
- Resposta: texto · temperatura 0.3
- Variáveis: {{ano}} {{dados}} {{materias}}

```text
Escreva o relatório anual do Núcleo Negro Professora Jeruse Romão referente a {{ano}}, para apresentação pelo mandato do deputado estadual Marquito.

Use os números consolidados e os títulos e linhas finas das matérias publicadas abaixo. Não invente resultados.

Formato obrigatório da resposta:
- Linha 1: título "Relatório anual {{ano}}".
- Linha 2: linha fina com o principal resultado do ano.
- Seções começando com "## ": Apresentação; O ano em números; Atuação por eixo (uma subseção por eixo, com as matérias relacionadas); Territórios e comunidades acompanhados; Canal de denúncias; Desafios; Perspectivas para o próximo ano (marque como "Sugestão:").

Números:
{{dados}}

Matérias publicadas:
{{materias}}
```

