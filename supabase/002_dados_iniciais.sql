-- Dados iniciais · rode depois do 001_estrutura.sql

insert into public.eixos (id,nome,cor,icone,descricao,ordem) values
($q$moradia$q$,$q$Direito à moradia$q$,$q$#c0441f$q$,$q$casa$q$,$q$Defesa de famílias ameaçadas de despejo, ocupações urbanas e acesso à habitação digna para a população negra.$q$,1),
($q$povos$q$,$q$Povos tradicionais$q$,$q$#8a5a1c$q$,$q$folha$q$,$q$Reconhecimento e proteção de povos e comunidades tradicionais, incluindo povos de terreiro, pescadores artesanais e benzedeiras.$q$,2),
($q$quilombos$q$,$q$Comunidades quilombolas$q$,$q$#2f6b3f$q$,$q$tambor$q$,$q$Regularização fundiária, acesso a políticas públicas e fortalecimento das comunidades quilombolas catarinenses.$q$,3),
($q$lgbt$q$,$q$Direitos da população LGBTQIA+$q$,$q$#6b3fa0$q$,$q$coracao$q$,$q$Enfrentamento à LGBTfobia com recorte racial e proteção de pessoas negras LGBTQIA+.$q$,4),
($q$saude$q$,$q$Saúde da população negra$q$,$q$#0e6f7c$q$,$q$saude$q$,$q$Implementação da Política Nacional de Saúde Integral da População Negra nos municípios de Santa Catarina.$q$,5),
($q$geral$q$,$q$Racismo e discriminação (geral)$q$,$q$#6a5c54$q$,$q$circulo$q$,$q$Casos de racismo e discriminação que não se encaixam nos outros eixos.$q$,99)
on conflict (id) do nothing;

-- Capas: envie as fotos para o bucket capas-blog com os nomes r2.jpg, r3.jpg, r4.jpg e r5.jpg (estão na pasta supabase/capas)
insert into public.artigos (titulo,linha_fina,local,data,eixos,texto,capa,legenda_capa,publicado,origem,fonte) values
($q$Quilombo São Sebastião da Várzea celebra o primeiro ano de sua associação$q$,$q$Encontro anual da comunidade, em São Joaquim, reuniu balanço, planejamento e festa. O mandato do deputado Marquito destinou R$ 300 mil em emenda impositiva.$q$,$q$São Joaquim (SC)$q$,'2026-11-29','{quilombos}',$q$No domingo (29), a Associação dos Remanescentes Quilombolas de São Sebastião da Várzea realizou seu Encontro Anual no Salão Comunitário da Várzea, em São Joaquim. A data marcou o primeiro ano de atuação da entidade e contou com a realização da Assembleia Geral Ordinária.

## Um ano de trabalho em avaliação

A comunidade avaliou a trajetória construída, conheceu os projetos, as articulações institucionais, as atividades desenvolvidas e os resultados alcançados ao longo do primeiro ano, e planejou as próximas ações da Associação.

## Parceria com o mandato

O Núcleo Negro Professora Jeruse Romão acompanha diretamente a comunidade nas articulações jurídicas, institucionais e legislativas. No encontro, o mandato do deputado estadual Marquito (PSOL) foi representado pelos assessores Luís BL e Patrícia de Oliveira, que foram até São Joaquim.

A parceria tem sido importante para fortalecer a organização comunitária e construir caminhos para a garantia dos direitos quilombolas. Entre as contribuições estão o acompanhamento das demandas administrativas e jurídicas da comunidade e a destinação de R$ 300 mil em emenda impositiva.

## Cultura e ancestralidade

Ao meio-dia, a programação seguiu com almoço de confraternização e apresentações culturais e artísticas que celebraram a identidade, a ancestralidade e as expressões culturais do território.

Mais do que marcar um ano de organização formal, o encontro reafirmou a força da mobilização coletiva, a resistência quilombola e a importância das parcerias institucionais na luta pela igualdade racial, pelo reconhecimento de direitos e pela construção de políticas públicas para os territórios tradicionais.

Um ano de Associação, uma história de resistência e uma caminhada que segue fortalecendo a comunidade quilombola de São Sebastião da Várzea.$q$,'r2.jpg',$q$Encontro anual da Associação dos Remanescentes Quilombolas de São Sebastião da Várzea, em São Joaquim. Foto: Núcleo Negro Professora Jeruse Romão.$q$,true,'Briefing','Equipe'),
($q$2ª Virada Cultural de Nova Trento ocupa a praça da Prefeitura com cultura negra$q$,$q$Organizado pelo Instituto Ìyá Abiye Abiwere, o evento reuniu jongo, blues, capoeira, hip hop, feira afro e rodas de conversa.$q$,$q$Nova Trento (SC)$q$,'2026-11-22','{povos}',$q$No domingo (22), o Instituto Ìyá Abiye Abiwere, sob a responsabilidade de Mãe Aline, realizou a 2ª Virada Cultural de Nova Trento.

A programação aconteceu na praça em frente à Prefeitura Municipal, um espaço com estrutura privilegiada e um grande coreto. A escolha do local teve um significado importante: ocupar o espaço público e reafirmar que a cultura negra tem lugar e deve estar presente no calendário oficial de atividades culturais da cidade.

## Programação

Com foco na valorização da cultura e da identidade negra, o evento reuniu:

- apresentações de jongo, blues, roda de capoeira e hip hop;
- feira afro e opções de alimentação;
- rodas de conversa;
- espaço para as crianças, com brinquedoteca, pula-pula, piscina de bolinhas e cuidadores, garantindo acolhimento e a participação das famílias durante toda a programação.

## Pertencimento e visibilidade

Mais do que um evento cultural, a 2ª Virada Cultural foi uma manifestação de pertencimento, visibilidade e valorização da população negra. A ocupação da praça em frente à Prefeitura simbolizou a afirmação de que a cultura negra faz parte da história, da identidade e da construção cultural de Nova Trento, e precisa ser reconhecida e incorporada ao calendário oficial do município.$q$,'r3.jpg',$q$Participantes da 2ª Virada Cultural de Nova Trento, na praça em frente à Prefeitura. Foto: Núcleo Negro Professora Jeruse Romão.$q$,true,'Briefing','Equipe'),
($q$Comunidade do Divino, em Rio Rufino, inicia caminho para o reconhecimento quilombola$q$,$q$O Núcleo Negro participou de assembleia explicativa e vai apoiar a organização da assembleia geral da comunidade.$q$,$q$Rio Rufino (SC)$q$,'2026-11-21','{quilombos}',$q$No sábado (21), o Núcleo Negro Professora Jeruse Romão foi acionado para participar de uma assembleia explicativa na Comunidade do Divino, em Rio Rufino. Em pauta, um novo passo que a comunidade decidiu construir coletivamente: o reconhecimento de sua identidade quilombola.

A partir de suas histórias, cantigas, tradições e formas de organização familiar e comunitária, os moradores reconhecem sua ancestralidade e identidade quilombola e buscaram o apoio do mandato para dar início a esse processo.

## As demandas da comunidade

- Articulação com a Fundação Cultural Palmares, vinculada ao Governo Federal.
- Diálogo com o Governo do Estado de Santa Catarina para encaminhar os procedimentos necessários ao reconhecimento da comunidade como quilombola.
- Apoio do gabinete, junto ao advogado Patrick, também quilombola da Comunidade da Várzea, na organização da assembleia geral da comunidade.

## Um encontro com a memória

Fomos recebidos com muito carinho e acolhimento. A comunidade apresentou seu território, compartilhou suas histórias e nos proporcionou um encontro com os moradores mais velhos, guardiões da memória e da trajetória coletiva daquele lugar. Também recebemos o convite para participar das festividades locais.

## Próximos passos

Aceitamos o compromisso de apoiar a assembleia geral. Já realizamos uma reunião preparatória e agora aguardamos o chamado da comunidade para a realização da assembleia.

Mais do que acompanhar um processo de reconhecimento, trata-se de respeitar a história, fortalecer a identidade e caminhar ao lado de uma comunidade que reivindica o direito de contar sua própria história e afirmar sua ancestralidade.$q$,'r4.jpg',$q$Visita do Núcleo Negro à Comunidade do Divino, em Rio Rufino. Foto: Núcleo Negro Professora Jeruse Romão.$q$,true,'Briefing','Equipe'),
($q$Blumenau recebe o 1º Cortejo das Religiões de Matrizes Africanas$q$,$q$No Dia da Consciência Negra, a caminhada reuniu pessoas de várias cidades catarinenses em defesa do respeito e da liberdade religiosa.$q$,$q$Blumenau (SC)$q$,'2026-11-20','{povos}',$q$Na sexta-feira (20), Dia da Consciência Negra, Blumenau recebeu o primeiro Cortejo das Religiões de Matrizes Africanas. Atendendo ao chamado de Mãe Márcia de Iroko, a atividade reuniu dezenas de pessoas de diferentes cidades de Santa Catarina, entre elas Florianópolis e Bombinhas.

## O percurso

A caminhada começou em frente à Prefeitura Municipal e seguiu em direção à Fundação Cultural. Durante todo o percurso, o cortejo foi marcado por cantigas das religiões de matrizes africanas, sambas de terreiro e canções da cultura negra.

## Celebração

Ao final, foi realizado o tradicional banho de pipoca em saudação a Obaluaiê, seguido de uma programação cultural com roda de samba, jongo, carimbó e uma feira que celebrou a gastronomia e a cultura haitiana.

Mais do que uma manifestação cultural e religiosa, o evento foi um importante ato de resistência, ancestralidade, união e valorização das religiões de matrizes africanas, reafirmando a presença e a luta do povo negro por respeito, liberdade religiosa e reconhecimento.$q$,'r5.jpg',$q$1º Cortejo das Religiões de Matrizes Africanas, em Blumenau, no Dia da Consciência Negra. Foto: Núcleo Negro Professora Jeruse Romão.$q$,true,'Briefing','Equipe');

insert into public.prompts (id,nome,uso,onde,variaveis,texto,temperatura,resposta_json) values
($q$sistema$q$,$q$Instrução de sistema (vale para todos)$q$,$q$Enviada em toda chamada como system_instruction. Define quem a IA é, o tom e as regras de privacidade.$q$,$q$Todas as chamadas$q$,$q${{eixos}}$q$,$q$Você é o assistente de redação e análise do Núcleo Negro Professora Jeruse Romão, núcleo de enfrentamento ao racismo do mandato do deputado estadual Marquito (PSOL-SC), na Assembleia Legislativa de Santa Catarina.

Eixos de atuação do Núcleo: {{eixos}}.

Regras que valem para qualquer tarefa:
1. Escreva em português do Brasil, com linguagem acessível, respeitosa e antirracista. Use termos como "pessoas negras", "população negra", "comunidades quilombolas", "religiões de matrizes africanas" e "povos de terreiro". Nunca use termos pejorativos ou racializados de forma depreciativa.
2. Use somente as informações fornecidas. Não invente nomes, números, datas, falas, valores, cargos ou resultados. Se faltar uma informação importante, escreva [a confirmar] no lugar.
3. Nunca identifique vítimas, denunciantes ou pessoas atendidas. Não escreva nomes, contatos, endereços, idades ou detalhes que permitam reconhecer alguém. Nunca cite endereço de casas de religiões de matrizes africanas.
4. Nomes de lideranças, assessores, instituições e comunidades só podem aparecer se vierem nos dados como informação pública.
5. Tom institucional do mandato: firme, acolhedor e informativo. Sem ataques pessoais, sem ironia, sem promessas que não estejam nos dados e sem pedido de voto.
6. Sem emojis, sem hashtags e sem negrito com asteriscos.$q$,null,false),
($q$post_atividade$q$,$q$Matéria de blog a partir de atividade$q$,$q$Transforma o registro de uma atividade (relato e resultados) em matéria para o blog do site.$q$,$q$Atividades → Resumir com IA$q$,$q${{titulo}} {{data}} {{municipio}} {{eixos}} {{relato}} {{resultados}}$q$,$q$Escreva uma matéria para o blog do Núcleo sobre a atividade abaixo.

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
Resultados e encaminhamentos: {{resultados}}$q$,0.4,false),
($q$post_briefing$q$,$q$Matéria de blog a partir de briefing$q$,$q$Revisa e organiza um briefing colado pela equipe no formato de matéria do blog, sem perder informação.$q$,$q$Blog → Novo artigo (colar briefing)$q$,$q${{briefing}}$q$,$q$Transforme o briefing abaixo em uma matéria para o blog do Núcleo.

Mantenha todas as informações do briefing: nomes, datas, locais, valores e encaminhamentos. Não acrescente nada que não esteja nele. Corrija a gramática, tire repetições, troque "BRIEFING" e emojis por texto e reorganize em ordem jornalística.

Formato obrigatório da resposta:
- Linha 1: só o título, com até 90 caracteres, sem ponto final.
- Linha 2: linha fina de uma frase.
- Corpo em parágrafos curtos separados por linha em branco, com intertítulos "## " quando houver mais de um assunto e listas com "- " para demandas ou programação.
- Datas no formato "No domingo (29)".

Briefing:
{{briefing}}$q$,0.3,false),
($q$balanco_mensal$q$,$q$Balanço mensal interno$q$,$q$Gera o relatório interno do mês a partir dos números consolidados. Não recebe relatos nem dados pessoais.$q$,$q$Histórico de relatórios → Gerar balanço do mês$q$,$q${{periodo}} {{dados}}$q$,$q$Escreva o balanço interno do Núcleo referente a {{periodo}}, usando somente os dados consolidados abaixo (em JSON).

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
{{dados}}$q$,0.3,false),
($q$prestacao_contas$q$,$q$Prestação de contas pública$q$,$q$Texto curto para o site ou redes sociais com os números consolidados do período.$q$,$q$Histórico de relatórios / Transparência$q$,$q${{periodo}} {{dados}}$q$,$q$Escreva um texto curto de prestação de contas do Núcleo para o público, referente a {{periodo}}, com base nos números consolidados abaixo.

Formato obrigatório da resposta:
- Linha 1: título com até 80 caracteres.
- Linha 2: linha fina de uma frase.
- Corpo com 2 ou 3 parágrafos, de 120 a 180 palavras no total, citando os números principais.
- Termine convidando a população a denunciar casos de racismo pelo site e lembrando que o canal aceita denúncia sem identificação.
- Os números são agregados: nunca cite casos individuais.

Dados:
{{dados}}$q$,0.4,false),
($q$temas_recorrentes$q$,$q$Temas recorrentes nas demandas$q$,$q$Identifica padrões em resumos anonimizados de demandas. Responde em JSON para alimentar o Observatório.$q$,$q$Observatório (etapa 3)$q$,$q${{demandas}}$q$,$q$Analise a lista de demandas abaixo. Cada item já foi anonimizado e traz tipo, eixo, município, mês e um resumo sem dados pessoais.

Identifique de 3 a 8 temas recorrentes. Agrupe só o que realmente se repete; não force temas.

Responda somente com JSON válido neste formato:
{"temas":[{"tema":"nome curto do tema","eixo":"id do eixo","ocorrencias":0,"municipios":["..."],"descricao":"uma frase explicando o padrão","sugestao":"uma ação possível para o Núcleo"}],"observacoes":"limites da análise em uma frase"}

Demandas:
{{demandas}}$q$,0.1,true),
($q$classificar_demanda$q$,$q$Classificação inicial de demanda$q$,$q$Sugere o eixo e a urgência de uma demanda nova. A decisão final é sempre da equipe. Só usar com plano pago do Gemini e texto anonimizado.$q$,$q$Denúncias e Participação (triagem)$q$,$q${{eixos_ids}} {{tipo}} {{municipio}} {{texto_anonimizado}}$q$,$q$Classifique a demanda abaixo para ajudar a triagem da equipe. O texto já foi anonimizado.

Eixos possíveis (use exatamente um destes ids): {{eixos_ids}}. Use "geral" se nenhum eixo se aplicar.

Responda somente com JSON válido neste formato:
{"eixo":"id","confianca":"alta|media|baixa","urgencia":"alta|media|baixa","risco_imediato":true,"justificativa":"uma frase"}

Considere urgência alta e risco_imediato true quando houver ameaça, violência em curso, criança ou adolescente em risco, ou ameaça de fechamento ou ataque a território tradicional ou terreiro.

Tipo informado: {{tipo}}
Município: {{municipio}}
Relato anonimizado: {{texto_anonimizado}}$q$,0.1,true),
($q$relatorio_anual$q$,$q$Relatório anual do Núcleo$q$,$q$Relatório completo do ano para o mandato, a partir dos números e das matérias publicadas.$q$,$q$Histórico de relatórios (anual)$q$,$q${{ano}} {{dados}} {{materias}}$q$,$q$Escreva o relatório anual do Núcleo Negro Professora Jeruse Romão referente a {{ano}}, para apresentação pelo mandato do deputado estadual Marquito.

Use os números consolidados e os títulos e linhas finas das matérias publicadas abaixo. Não invente resultados.

Formato obrigatório da resposta:
- Linha 1: título "Relatório anual {{ano}}".
- Linha 2: linha fina com o principal resultado do ano.
- Seções começando com "## ": Apresentação; O ano em números; Atuação por eixo (uma subseção por eixo, com as matérias relacionadas); Territórios e comunidades acompanhados; Canal de denúncias; Desafios; Perspectivas para o próximo ano (marque como "Sugestão:").

Números:
{{dados}}

Matérias publicadas:
{{materias}}$q$,0.3,false)
on conflict (id) do nothing;

insert into public.integracoes (id,nome,categoria,etapa,uso,global,situacao) values
($q$cripto$q$,$q$Chave de criptografia$q$,$q$Segurança$q$,1,$q$Protege dados sensíveis no banco.$q$,true,$q$Não configurada$q$),
($q$supabase$q$,$q$Supabase$q$,$q$Banco de dados e login$q$,1,$q$Banco, login da equipe e arquivos.$q$,true,$q$Em teste$q$),
($q$vercel$q$,$q$Vercel$q$,$q$Hospedagem$q$,1,$q$Publicação do site e domínio.$q$,true,$q$Em teste$q$),
($q$gemini$q$,$q$Google Gemini$q$,$q$Inteligência artificial$q$,1,$q$Matérias e balanços. Só conteúdo público.$q$,false,$q$Não configurada$q$),
($q$resend$q$,$q$Resend$q$,$q$E-mail$q$,2,$q$Protocolo e avisos à equipe.$q$,false,$q$Não configurada$q$),
($q$turnstile$q$,$q$Cloudflare Turnstile$q$,$q$Segurança$q$,2,$q$Antispam nos formulários públicos.$q$,false,$q$Não configurada$q$),
($q$whatsapp$q$,$q$WhatsApp Cloud API$q$,$q$Mensagens$q$,2,$q$Avisos pelo WhatsApp.$q$,false,$q$Não configurada$q$),
($q$ibge$q$,$q$API de localidades do IBGE$q$,$q$Dados públicos$q$,2,$q$Municípios de SC.$q$,false,$q$Não precisa de chave$q$),
($q$osm$q$,$q$OpenStreetMap / Leaflet$q$,$q$Mapas$q$,2,$q$Mapa por município.$q$,false,$q$Não precisa de chave$q$),
($q$gcal$q$,$q$Google Calendar API$q$,$q$Agenda$q$,3,$q$Credencial dos 4 calendários.$q$,false,$q$Não configurada$q$),
($q$plausible$q$,$q$Plausible$q$,$q$Métricas do site$q$,3,$q$Visitas sem rastrear pessoas.$q$,false,$q$Não configurada$q$),
($q$sentry$q$,$q$Sentry$q$,$q$Monitoramento$q$,3,$q$Alertas de erro.$q$,false,$q$Não configurada$q$),
($q$n8n$q$,$q$n8n$q$,$q$Automação$q$,3,$q$Relatórios agendados e integrações.$q$,false,$q$Não configurada$q$)
on conflict (id) do nothing;

insert into public.calendarios (id,nome) values ('cal1','Calendário 1'),('cal2','Calendário 2'),('cal3','Calendário 3'),('cal4','Calendário 4') on conflict (id) do nothing;
