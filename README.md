# AWS Wiki Inteligente

Projeto de arquitetura para o Bootcamp Nublify — DIO. Autor: Gabriel Soares.

Transforma atas digitais, imagens digitalizadas e exportações CRM em uma base consultável com fontes. A entrega apresenta uma proposta de arquitetura, com evidências dos arquivos fictícios e um roteiro de testes. O projeto pode ser estudado localmente sem criar recursos AWS.

## Arquitetura
```mermaid
flowchart TD
 A["raw/ — PDF, PNG e CSV"] --> B[S3 privado]
 B --> C[EventBridge / Step Functions]
 C --> D[Lambda: classificar]
 D --> E[PDF: parser Lambda]
 D --> F[PNG: Textract]
 D --> G[CSV: parser Lambda]
 E --> H[S3 derivados e metadados]
 F --> H
 G --> H
 H --> I[Bedrock Knowledge Bases]
 I <--> J[S3 Vectors]
 H --> K[Glue / Athena]
 U[Usuário autenticado] --> L[API Gateway / Lambda]
 L --> I
 L --> K
 I --> M[Bedrock: resposta com fontes]
 K --> M
```

PDF digital não exige OCR; imagem exige reconhecimento e revisão de manuscritos; CSV precisa de parsing e consultas estruturadas. Lambda roteia, Step Functions controla falhas e S3 preserva evidências. Bedrock gera respostas fundamentadas, S3 Vectors oferece recuperação semântica e Athena calcula agregações exatas.

## Documentação
- [Respostas das quatro Quests](resposta.md)
- [Testes e custos](docs/testes-e-custos.md)
- [Exemplo de metadados](docs/metadados.json)

## Como abrir no VS Code

```powershell
git clone https://github.com/gsasr/dio-aws-wiki-inteligente.git
cd dio-aws-wiki-inteligente
code .
```

Abra os três arquivos em [raw/](raw/) e acompanhe as observações em [resposta.md](resposta.md). O script `preparar.ps1` tem uma verificação local opcional que lista o tamanho e o SHA-256 dos três originais.

## Aprendizados
A escolha do extrator depende do formato; RAG não substitui SQL para cálculos; citações precisam preservar página e versão; gratuidade não pode ser presumida. A implantação real é opcional.

## Referências
- [Desafio original DIO](https://github.com/digitalinnovationone/laboratorio-wiki-aws)
- [Textract](https://docs.aws.amazon.com/textract/latest/dg/what-is.html)
- [Bedrock Knowledge Bases](https://docs.aws.amazon.com/bedrock/latest/userguide/knowledge-base.html)
- [S3 Vectors](https://aws.amazon.com/s3/features/vectors/)
