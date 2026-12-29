param([Parameter(Mandatory)][string]$Directory)
$ErrorActionPreference='Stop'
function Read-ExportTable([string]$Name) {
    Import-Csv -LiteralPath (Join-Path $Directory "carteira_investidor10_$Name.csv") -Encoding utf8
}
function ConvertTo-Amount([string]$Value) {
    [decimal]::Parse($Value,[Globalization.CultureInfo]::InvariantCulture)
}
$entries=Read-ExportTable 'movimentacoes'
$all=Read-ExportTable 'completa'
$positions=Read-ExportTable 'posicoes'
$payments=Read-ExportTable 'proventos'
$monthly=Read-ExportTable 'proventos_mensais'
$paid=@($payments|Where-Object status -eq 'Pago')
$ids=($all|Where-Object tipo_registro -eq movimentacao).id_movimentacao
$mismatch=@(Compare-Object $ids $entries.id_movimentacao)
$matches=@($positions|Where-Object {
    $_.moeda_saldo -eq 'BRL' -and $_.saldo -and $_.saldo_brl -and
    [Math]::Abs((ConvertTo-Amount $_.saldo)-(ConvertTo-Amount $_.saldo_brl)) -le [decimal]'0.01'
})
"Movimentos = $($entries.Count), IDs únicos = $(($entries.id_movimentacao|Sort-Object -Unique).Count), diferenças de ID = $($mismatch.Count)"
"Posições = $($positions.Count), BRL coincidente = $($matches.Count), com rentabilidade = $(($positions|Where-Object rentabilidade_percentual).Count)"
"Proventos = $($payments.Count), pagos = $($paid.Count), competências = $($monthly.Count)"
foreach($record in $monthly) {
    $ym='{0}-{1:D2}' -f $record.ano,[int]$record.mes
    $items=@($paid|Where-Object {$_.data_pagamento.StartsWith($ym)})
    if (!$items.Count -or !$record.valor_proventos) {continue}
    [decimal]$sum=0
    foreach($line in $items) {
        if ($line.moeda -ne $record.moeda) {throw 'Moedas incompatíveis'}
        $sum+=ConvertTo-Amount $line.valor_liquido
    }
    $delta=[Math]::Abs($sum-(ConvertTo-Amount $record.valor_proventos))
    $class=if($delta -eq 0){'igual'}elseif($delta -le [decimal]'0.01'){'até 1 centavo'}else{'divergente'}
    "$ym | $($items.Count) | $class"
}