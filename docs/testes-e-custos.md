# Testes e custos
Nenhum teste AWS foi executado. Antes de usar serviços, confira plano, região, créditos e franquias no Billing. Não crie OpenSearch Serverless para este laboratório. Não presuma que Bedrock ou S3 Vectors são gratuitos.

## Testes de aceitação planejados
| Caso | Resultado esperado |
|---|---|
| Perguntar decisão de uma ata | Resposta com página e trecho verificável |
| Perguntar sobre manuscrito ilegível | Indicar incerteza e revisão |
| Contar oportunidades | Athena retorna contagem exata validada contra CSV |
| Perguntar tema ausente | Informar ausência de evidência |
| Usuário sem acesso | Nenhum trecho restrito recuperado |
| Evento repetido | Nenhuma duplicação de versão |

## Referência para validar o CRM

A leitura do CSV integral confirmou 72 oportunidades com status `Ganha` e soma de R$ 8.076.243,00 em `valor_liquido_brl` para esse grupo. Esses são os resultados esperados da consulta Athena depois que a tabela normalizada estiver disponível, com a coluna monetária em `DECIMAL(18,2)`.

```sql
SELECT COUNT(*) AS oportunidades_ganhas,
       SUM(valor_liquido_brl) AS valor_liquido_brl
FROM oportunidades
WHERE status = 'Ganha';
```

## Experimento opcional
Se a conta confirmar franquia ou créditos suficientes, abrir Textract no console, selecionar região compatível e testar somente a imagem fictícia original. Conferir texto impresso e manuscrito manualmente. Registrar print sem dados de conta, data, região e resultado real. Não executar se houver dúvida sobre cobrança. Não há automação de provisionamento neste projeto.

## Modelo de custo mensal
Exemplo de carga: 100 páginas OCR, 1 GB armazenado, 1.000 perguntas. Calcular OCR = páginas x tarifa; S3 = GB-mês x tarifa + operações; embeddings = tokens x tarifa; geração = tokens de entrada e saída x tarifas respectivas; S3 Vectors = armazenamento + ingestão + consultas; Athena = bytes lidos x tarifa; adicionar Lambda, logs e orquestração. Valores dependem de região, modelo e conta. O custo da proposta sem implantação é zero em recursos AWS criados pelo projeto. Não há estimativa monetária validada.

Preços oficiais: https://aws.amazon.com/textract/pricing/ ; https://aws.amazon.com/bedrock/pricing/ ; https://aws.amazon.com/s3/pricing/ ; https://aws.amazon.com/athena/pricing/ . Budgets alerta, mas não garante bloqueio de cobrança.
