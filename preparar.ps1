$ErrorActionPreference = 'Stop'
$rawPath = Join-Path $PSScriptRoot 'raw'
$expectedFiles = @(
    'ata_reuniao_vendas_sa.pdf'
    'ata_resultados_vendas_novos_dados.png'
    'vendas_sa_dados_ficticios_laboratorio.csv'
)

foreach ($name in $expectedFiles) {
    $path = Join-Path $rawPath $name
    if (-not (Test-Path -LiteralPath $path -PathType Leaf)) {
        throw "Arquivo original ausente: $path. Clone o repositorio completo."
    }

    $file = Get-Item -LiteralPath $path
    [PSCustomObject]@{
        Arquivo = $file.Name
        Bytes = $file.Length
        SHA256 = (Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash
    }
}
