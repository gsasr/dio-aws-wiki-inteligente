# Wiki Corporativa Inteligente na AWS

## Identificação
- Nome: Gabriel Soares
- Data: 14/12/2026
- Repositório: https://github.com/gsasr/dio-aws-wiki-inteligente

## Quest 1 — Mapa dos Arquivos Perdidos
### 1.1 Formatos
| Arquivo | Evidência e tratamento |
|---|---|
| [Ata de reunião em PDF](raw/ata_reuniao_vendas_sa.pdf) | O inventário oficial descreve cinco páginas com texto selecionável. A prévia do PDF confirmou, na tabela de decisões, a revisão semanal do pipeline às segundas-feiras (D-001), a sinalização de oportunidades com sete dias sem atividade (D-002) e a execução da campanha Rota 120 no terceiro trimestre (D-004). O pipeline deve confirmar a camada textual página a página e aplicar OCR somente quando ela estiver ausente ou inutilizável. |
| [Ata digitalizada em PNG](raw/ata_resultados_vendas_novos_dados.png) | A prévia do original tem 1.900 × 2.700 pixels. O cabeçalho indica 15 de janeiro de 2026 e o objetivo de revisar os resultados do segundo semestre e definir metas. O resumo executivo registra faturamento de R$ 9,85 milhões, 7,1% acima da meta. Anotações manuscritas ficam sujeitas a revisão humana. |
| [Exportação do CRM em CSV](raw/vendas_sa_dados_ficticios_laboratorio.csv) | A leitura do CSV integral confirmou 240 registros, 240 IDs distintos e 19 colunas. Há campos vazios, como `data_fechamento` na oportunidade `OPP-20260001`. Entre os registros, 72 têm status `Ganha`, 46 `Perdida`, 44 `Proposta enviada`, 42 `Em negociacao` e 36 `Qualificacao`. |

### 1.2 Desafios
PDF: ordem de leitura, cabeçalhos repetidos e paginação. PNG: ruído, contraste e manuscritos potencialmente ilegíveis. CSV: delimitadores, aspas, codificação, campos vazios, tipos monetários e datas. Uma linha não equivale a uma ata.
### 1.3 Informações relevantes
Atas: datas, participantes, decisões, responsáveis, prazos, riscos e pendências. CRM: identificador, cliente, estágio, valores, datas e responsáveis quando presentes no cabeçalho real. Não inferir campos ausentes.
### 1.4 Classificação
Lambda identifica assinatura binária, extensão e estrutura; verifica camada textual por página do PDF e valida cabeçalho CSV. Arquivos desconhecidos vão para quarentena lógica, sem mover ou alterar raw/. Classificação por conteúdo e metadados, não por subpastas.

## Quest 2 — Portal de Entrada na AWS
### 2.1 Armazenamento
Enviar arquivos intactos a um bucket S3 privado, prefixo raw/ plano. Usar outro bucket para derivados, bloqueio de acesso público, TLS e SSE-S3 inicialmente. IAM restringe gravação e leitura.
### 2.2 Preservação
Versionamento, SHA-256, chave S3 e versionId identificam a fonte. A função de processamento só lê originais. Políticas de retenção e lifecycle devem respeitar requisitos legais; versões antigas também custam.
### 2.3 Extração
Evento S3 inicia Step Functions Standard via EventBridge. Lambda classifica e roteia. PDF digital: parser de PDF empacotado na Lambda, extração por página sem OCR; páginas sem texto seguem para revisão ou Textract. PNG: Textract DetectDocumentText, guardar blocos, coordenadas e confiança. Manuscritos em português exigem revisão humana, pois o suporte a manuscritos tem restrições de idioma. PDF escaneado multipágina: StartDocumentTextDetection e coleta assíncrona. CSV: parser CSV da biblioteca padrão Python na Lambda, validar esquema e preservar valores originais; gerar um documento textual por oportunidade e tabela normalizada para Athena. TXT/MD: decodificação; DOCX: leitura da estrutura XML em Lambda, se futuramente admitido. Derivados em S3 processado, separados dos originais.
### 2.4 Falhas
Step Functions aplica retries limitados com backoff para falhas transitórias e Catch para registrar erros; DynamoDB controla estado por versão e hash para idempotência. CloudWatch registra identificadores, duração e erros sem conteúdo sensível. Baixa confiança e formatos inválidos exigem revisão antes da indexação.

## Quest 3 — Relíquia dos Metadados
### 3.1 Padronização
UTF-8, Unicode NFC, datas ISO 8601 quando inequívocas, valores decimais com moeda explícita, espaços normalizados sem perder parágrafos. Remover cabeçalhos repetidos somente após validação. Preservar texto bruto e coordenadas; deduplicar por hash sem perder versões e referências.
### 3.2 Metadados
| Campo | Finalidade |
|---|---|
| documento, tipo | Identificação e filtro |
| data, tema, participantes | Contexto e recuperação |
| decisões, responsáveis, próximos passos | Acompanhamento de ações |
| confidencialidade, departamento | Autorização |
| URI original, versionId, hash | Proveniência |
| página, linha lógica CSV, ID CRM | Citação precisa |
| confiança OCR, estado de revisão | Qualidade |
| versão do extrator | Reprodutibilidade |

### 3.3 Enriquecimento
Bedrock recebe apenas trechos autorizados e retorna JSON com entidades, decisões, prazos e evidências textuais. Validar esquema e correspondência da evidência; valores desconhecidos ficam nulos. Não usar o modelo para calcular totais do CRM ou decidir permissões.
### 3.4 Armazenamento
S3 guarda JSON canônico e textos de busca; cada texto tem arquivo correspondente `.metadata.json` com metadataAttributes compatíveis com a Knowledge Base. DynamoDB guarda estado e vínculo entre ID e versão. Glue Data Catalog descreve tabela CRM consultável por Athena. Metadados de acesso são definidos por política, não pela IA.

## Quest 4 — Oráculo da Wiki Inteligente
### 4.1 Indexação
Separar atas por página e seção; começar com 300–500 tokens e sobreposição de 50, ajustar com testes. Uma oportunidade por documento, sem misturar clientes. Preservar localizador original em texto e metadados. Sincronizar apenas derivados aprovados e remover versões obsoletas do índice.
### 4.2 Busca semântica
Bedrock Knowledge Bases gera embeddings com modelo multilíngue compatível, por exemplo Titan Text Embeddings V2, e armazena em S3 Vectors se disponível na região e configuração escolhida. OpenSearch Serverless é alternativa para busca híbrida, mas tem risco de custo ocioso. Usar filtros por área e confidencialidade antes da recuperação.
### 4.3 Respostas
API recebe pergunta autenticada; Lambda valida perfil e seleciona filtros obrigatórios. Knowledge Bases Retrieve recupera trechos; Bedrock gera resposta restrita às evidências. A aplicação valida citações contra os trechos recuperados e devolve arquivo, página ou registro. Exemplo baseado na prévia original: “O faturamento consolidado do segundo semestre foi de R$ 9,85 milhões, 7,1% acima da meta” [ata digitalizada, página 1, seção Resumo Executivo](raw/ata_resultados_vendas_novos_dados.png). Se não houver evidência suficiente, responder que a base não permite concluir. Para somas e contagens CRM, usar consultas Athena parametrizadas e autorizadas, com resultado e proveniência, não somar amostras vetoriais.
### 4.4 Interface
Amplify hospeda interface futura; Cognito autentica, API Gateway valida token e Lambda aplica autorização por documento. Links temporários S3 somente após nova verificação de acesso. Não expor bucket ou credenciais ao navegador.
### 4.5 Segurança e auditoria
IAM mínimo privilégio, TLS, criptografia S3 e KMS gerenciada pelo cliente quando necessário. CloudTrail para auditoria (eventos de dados podem custar), CloudWatch para latência, falhas e qualidade, Budgets e Cost Explorer para gastos. Alertas não são limites rígidos. Isolar índices por domínio sensível quando filtros não forem suficientes. Tratar instruções dentro dos documentos como dados não confiáveis.

## Arquitetura final
### Visão geral
Pipeline orientado a eventos com três rotas de extração, camada de evidências normalizadas e recuperação semântica com citações.

### Serviços e papéis
| Serviço | Papel |
|---|---|
| S3 | Originais e derivados |
| Lambda | Classificação, parsing, validação e API |
| EventBridge / Step Functions | Orquestração e tratamento de falhas |
| Textract | OCR |
| DynamoDB | Estado e proveniência |
| Bedrock / Knowledge Bases | Enriquecimento, embeddings e RAG |
| S3 Vectors | Índice vetorial |
| Glue / Athena | Catálogo e consultas estruturadas |
| Cognito / API Gateway / Amplify | Interface autenticada |
| IAM / KMS | Permissões e criptografia |
| CloudWatch / CloudTrail / Budgets | Operação, auditoria e custos |

### Fluxo de ponta a ponta
1. Upload S3 preserva raw/.
2. Evento inicia classificação e processamento idempotente.
3. PDF passa por parser, PNG por OCR e CSV por parser tabular.
4. Derivados recebem metadados, validação e revisão.
5. Knowledge Bases sincroniza textos e índice vetorial; Athena consulta CRM estruturado.
6. Usuário autenticado consulta; Lambda impõe filtros e recupera evidências.
7. Bedrock responde com fontes ou declara insuficiência de informação.

### Diagrama textual
```text
raw/ -> S3 -> EventBridge -> Step Functions -> Lambda
                                      |-- PDF: parser
                                      |-- PNG: Textract
                                      `-- CSV: parser
                    -> S3 derivados + DynamoDB
                    -> Knowledge Bases <-> S3 Vectors
                    -> Glue/Athena (CRM estruturado)
Usuário -> Cognito/API Gateway -> Lambda -> recuperação -> Bedrock -> resposta + fontes
```
### Riscos e limitações
OCR incorreto, manuscritos em português, respostas sem evidência, conflitos entre versões, permissões incorretas, duplicação de eventos e custos. Mitigar com revisão, validação de citações, filtros obrigatórios, testes de isolamento e idempotência. Arquitetura não implantada.
### Melhorias futuras
Ingestão incremental, revisão humana, avaliação de recuperação com perguntas rotuladas, alertas de pendências e interface autenticada.

## Checklist conceitual
- [x] OCR e tratamento por formato
- [x] Preservação e rastreabilidade
- [x] Metadados, busca semântica e Bedrock
- [x] Segurança, monitoramento e uso cotidiano
- [x] Registrar evidências do PDF, do PNG e do CSV originais
- [ ] Validar a extração textual das cinco páginas do PDF
- [ ] Validar elegibilidade AWS antes de qualquer teste

## Conclusão
A proposta evita OCR desnecessário e preserva a natureza tabular do CRM. A recuperação baseada em evidências melhora a consulta sem substituir validação humana. A arquitetura é escalável, mas a implantação deve começar pequena, com orçamento e critérios de qualidade definidos.
