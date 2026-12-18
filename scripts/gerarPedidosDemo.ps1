param(
    [string]$Org = "ChamaAzul"
)

$ErrorActionPreference = "Stop"

$pastaDados = Join-Path $PSScriptRoot "../data"

$consulta = sf data query --query "SELECT Id, Name FROM Account WHERE Name LIKE 'Cliente Demo %' ORDER BY Name" --target-org $Org --json | ConvertFrom-Json

$clientes = @($consulta.result.records)

if ($consulta.status -ne 0 -or $clientes.Count -ne 30) {
    throw "Importe primeiro os 30 clientes demo."
}

$existentes = sf data query --query "SELECT Id FROM Pedido__c WHERE Cliente__r.Name LIKE 'Cliente Demo %' LIMIT 1" --target-org $Org --json | ConvertFrom-Json

if ($existentes.status -ne 0 -or $existentes.result.totalSize -ne 0) {
    throw "Verifique a consulta ou os pedidos demo existentes. Evite duplicidades."
}

$bairros = @{}

Import-Csv (Join-Path $pastaDados "clientes.csv") -Encoding UTF8 | ForEach-Object {
    $bairros[$_.Name] = $_.BillingCity
}

$agua = "$([char]0x00C1)gua 20L"
$cartao = "Cart$([char]0x00E3)o"

$produtos = @("P13", "P20", "P45", $agua)
$precos = @(110, 190, 450, 15)
$pagamentos = @("Pix", "Dinheiro", $cartao, "Fiado")
$statusLista = @("Novo", "Em rota", "Entregue", "Entregue", "Cancelado")

$random = [System.Random]::new(42)
$hoje = (Get-Date).Date

$linhas = @("Cliente__c,Produto__c,Quantidade__c,Preco_Unitario__c,Bairro__c,Forma_Pagamento__c,Pago__c,Status__c,Data_Entrega__c")

for ($i = 0; $i -lt 100; $i++) {

    $cliente = $clientes[$i % 30]
    $indice = $random.Next($produtos.Count)

    $produto = $produtos[$indice]
    $preco = $precos[$indice]
    $quantidade = $random.Next(1, 5)
    $bairro = $bairros[$cliente.Name]

    if (-not $bairro) {
        throw "Bairro nao encontrado para $($cliente.Name)."
    }

    $pagamento = $pagamentos[$random.Next($pagamentos.Count)]
    $status = $statusLista[$random.Next($statusLista.Count)]

    $pago = if ($pagamento -eq "Fiado" -or $status -eq "Cancelado") {
        "false"
    } else {
        "true"
    }

    $data = if ($status -eq "Novo") {
        $hoje.AddDays($random.Next(0, 4)).ToString("yyyy-MM-dd")
    } else {
        $hoje.ToString("yyyy-MM-dd")
    }

    $linhas += "$($cliente.Id),$produto,$quantidade,$preco,$bairro,$pagamento,$pago,$status,$data"
}

$caminho = Join-Path $pastaDados "pedidos.csv"

[System.IO.File]::WriteAllText(
    $caminho,
    ($linhas -join "`n") + "`n",
    [System.Text.UTF8Encoding]::new($false)
)

Write-Host "100 pedidos demo gerados com sucesso!"