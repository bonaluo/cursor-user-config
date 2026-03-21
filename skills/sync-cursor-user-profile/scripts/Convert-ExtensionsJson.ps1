<#
.SYNOPSIS
  将 Cursor/VS Code 的 extensions.json 转为仅含 identifier.id 的精简数组 JSON。

.DESCRIPTION
  读取源文件（完整扩展列表 JSON 数组），输出为
  [{"identifier":{"id":"publisher.extension"}}, ...]
  默认写入脚本目录上两级下的 extensions\extensions-list.json（即 skills\extensions\extensions-list.json）。

.PARAMETER Path
  必填。待转换的 extensions.json 文件路径。

.PARAMETER OutputPath
  可选。输出文件路径；默认为本脚本所在目录解析 ..\..\..\extensions\extensions-list.json。
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true, Position = 0)]
    [ValidateNotNullOrEmpty()]
    [string] $Path,

    [Parameter(Mandatory = $false)]
    [string] $OutputPath
)

$ErrorActionPreference = 'Stop'

$resolvedInput = [System.IO.Path]::GetFullPath($Path)
if (-not (Test-Path -LiteralPath $resolvedInput -PathType Leaf)) {
    throw "输入文件不存在: $resolvedInput"
}

if (-not $OutputPath) {
    $OutputPath = Join-Path $PSScriptRoot '..\..\..\extensions\extensions-list.json'
}
$resolvedOutput = [System.IO.Path]::GetFullPath($OutputPath)
$outDir = [System.IO.Path]::GetDirectoryName($resolvedOutput)
if (-not (Test-Path -LiteralPath $outDir -PathType Container)) {
    New-Item -ItemType Directory -Path $outDir -Force | Out-Null
}

$raw = Get-Content -LiteralPath $resolvedInput -Raw -Encoding UTF8
$data = $raw | ConvertFrom-Json

if ($null -eq $data) {
    $items = @()
} elseif ($data -is [System.Array]) {
    $items = $data
} else {
    $items = @($data)
}

$result = [System.Collections.Generic.List[object]]::new()
foreach ($entry in $items) {
    $id = $null
    if ($null -ne $entry.PSObject.Properties['identifier']) {
        $id = $entry.identifier.id
    }
    if ([string]::IsNullOrWhiteSpace($id)) {
        continue
    }
    $result.Add([PSCustomObject]@{
            identifier = [PSCustomObject]@{ id = $id }
        }) | Out-Null
}

$json = if ($result.Count -eq 0) {
    '[]'
} else {
    ConvertTo-Json -InputObject @($result.ToArray()) -Compress -Depth 5
}

[System.IO.File]::WriteAllText($resolvedOutput, $json, [System.Text.UTF8Encoding]::new($false))

Write-Host "已写入: $resolvedOutput （共 $($result.Count) 条）"
