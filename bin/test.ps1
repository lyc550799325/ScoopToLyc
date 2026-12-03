#Requires -Version 5.1
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '6.0.0' }

if (!$env:SCOOP_HOME) { $env:SCOOP_HOME = Resolve-Path (scoop prefix scoop) }

# scoop 的 Import-Bucket-Tests.ps1 在 CI 下依赖 Set-BuildEnvironment 定位仓库，
# 只校验"本次变更的清单"；本仓库 test/ 不在仓库根，易退化成 0 个清单。
# 清单数量少，这里强制全量扫描。
$env:CI = $null

$result = Invoke-Pester "$PSScriptRoot\..\test" -PassThru
$result | Select-Object Result, PassedCount, FailedCount, SkippedCount, TotalCount, @{n = 'Containers'; e = { @($_.Containers).Count }} | Format-List | Out-String | Write-Host
$failed = $result.FailedCount + @($result.Containers | Where-Object { $_.Result -eq 'Failed' }).Count
exit $failed
