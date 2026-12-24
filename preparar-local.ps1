$ErrorActionPreference = 'Stop'
$mod = Join-Path $PSScriptRoot 'Bin\server\mods\deathmatch'
$config = Join-Path $mod 'desenvolvimento.conf'
$resources = Join-Path $mod 'resources'
if (!(Test-Path "$mod\local.conf") -or !(Test-Path $resources)) {
    throw 'Execute win-install-data.bat com os recursos padrao antes de continuar.'
}
$names = 'emi_spawn', 'emi_world'
foreach ($name in $names) {
    $source = Join-Path $PSScriptRoot "Resources\$name"
    $dest = Join-Path $resources $name
    if (Test-Path -LiteralPath $dest) {
        if ((Get-Item -LiteralPath $dest).Target -notcontains $source) {
            throw "Destino existente aponta para outra pasta: $dest"
        }
    } else {
        New-Item -ItemType Junction -Path $dest -Target $source | Out-Null
    }
}
if (Test-Path $config) {
    Write-Host "Configuracao existente preservada em $config"
    return
}
# Keep the test server local and start only the two project resources.
[xml]$xml = Get-Content "$mod\local.conf" -Raw -Encoding UTF8
$xml.config.servername = 'EMI TEA DOSCRIA Local'
$xml.config.serverip = '127.0.0.1'
$xml.config.serverport = '22010'
$xml.config.httpport = '22011'
$xml.config.ase = '0'
$xml.config.donotbroadcastlan = '1'
foreach ($node in @($xml.SelectNodes('/config/resource'))) {
    [void]$xml.config.RemoveChild($node)
}
foreach ($name in $names) {
    $node = $xml.CreateElement('resource')
    $node.SetAttribute('src', $name)
    $node.SetAttribute('startup', '1')
    $node.SetAttribute('protected', '0')
    [void]$xml.config.AppendChild($node)
}
$xml.Save($config)
