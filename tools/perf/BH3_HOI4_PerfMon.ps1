<#
.SYNOPSIS
  BH3 / HOI4 性能对比实验系统资源采样器
.DESCRIPTION
  按固定间隔采样 hoi4.exe 的 CPU、内存、线程、句柄、IO、页面错误，以及系统 CPU、每个逻辑 CPU 核心的占用、内存、磁盘，输出 CSV。
  可与 BH3_PerfRecorder mod（logs/game.log 的 BH3_PERF 行）按现实时间对齐，计算每游戏日现实耗时。
.EXAMPLE
  .\BH3_HOI4_PerfMon.ps1 -WaitForProcess -ExitOnProcessExit
.EXAMPLE
  .\BH3_HOI4_PerfMon.ps1 -ProcessName hoi4 -IntervalSeconds 2 -DurationSeconds 600
#>
[CmdletBinding()]
param(
    [string]$ProcessName = 'hoi4',
    [int]$IntervalSeconds = 2,
    [int]$DurationSeconds = 0,
    [string]$OutDir = "$env:USERPROFILE\Documents\Paradox Interactive\Hearts of Iron IV\logs",
    [switch]$WaitForProcess,
    [switch]$ExitOnProcessExit
)

$ErrorActionPreference = 'Continue'
if ($IntervalSeconds -lt 1) { $IntervalSeconds = 1 }

New-Item -ItemType Directory -Force -Path $OutDir | Out-Null
$stamp = Get-Date -Format 'yyyyMMdd_HHmmss'
$csvPath = Join-Path $OutDir ("BH3_perfmon_" + $stamp + ".csv")
$sysPath = Join-Path $OutDir ("BH3_perfmon_" + $stamp + ".system.txt")

# ---------- 系统信息 ----------
$logicalCores = 1
try {
    $os = Get-CimInstance Win32_OperatingSystem
    $cpuInfo = Get-CimInstance Win32_Processor | Select-Object -First 1
    $cs = Get-CimInstance Win32_ComputerSystem
    if ($cpuInfo -and $cpuInfo.NumberOfLogicalProcessors) { $logicalCores = [int]$cpuInfo.NumberOfLogicalProcessors }
    if ($logicalCores -lt 1) { $logicalCores = [Environment]::ProcessorCount }
    $lines = @(
        "timestamp=$stamp",
        "computer=$($cs.Name)",
        "os=$($os.Caption) $($os.Version)",
        "cpu=$($cpuInfo.Name)",
        "cores=$($cpuInfo.NumberOfCores) logical=$($cpuInfo.NumberOfLogicalProcessors)",
        "ram_gb=" + [math]::Round($cs.TotalPhysicalMemory / 1GB, 1),
        "process_name=$ProcessName",
        "interval_seconds=$IntervalSeconds",
        "per_core_cpu=1"
    )
    $lines | Set-Content -Path $sysPath -Encoding UTF8
} catch {
    "system info error: $($_.Exception.Message)" | Set-Content -Path $sysPath -Encoding UTF8
}
if ($logicalCores -lt 1) { $logicalCores = 1 }

$coreCols = @()
for ($i = 0; $i -lt $logicalCores; $i++) { $coreCols += ("core_" + $i + "_pct") }
$emptyCores = @()
for ($i = 0; $i -lt $logicalCores; $i++) { $emptyCores += '' }
$empty14 = @()
for ($i = 0; $i -lt 14; $i++) { $empty14 += '' }

$baseCols = @(
    'timestamp_local','elapsed_s','event','pid',
    'proc_cpu_pct','proc_cpu_total_s','proc_ws_mb','proc_private_mb','proc_threads','proc_handles',
    'proc_io_read_kbps','proc_io_write_kbps','proc_pagefaults_ps',
    'sys_cpu_pct','sys_avail_mb','sys_commit_mb','disk_read_kbps','disk_write_kbps'
)
$header = ($baseCols -join ';') + ';' + ($coreCols -join ';')
Add-Content -Path $csvPath -Value $header -Encoding UTF8

function Format-Num($v, [int]$digits = 2) {
    if ($null -eq $v) { return '' }
    try { return ([math]::Round([double]$v, $digits)).ToString([System.Globalization.CultureInfo]::InvariantCulture) } catch { return '' }
}

function Get-ProcPerf([int]$procId) {
    try {
        return Get-CimInstance Win32_PerfFormattedData_PerfProc_Process -Filter "IDProcess=$procId" -ErrorAction Stop | Select-Object -First 1
    } catch { return $null }
}

function Get-SystemPerf {
    $r = [ordered]@{
        sys_cpu_pct = $null; sys_avail_mb = $null; sys_commit_mb = $null;
        disk_read_kbps = $null; disk_write_kbps = $null; cores = $emptyCores
    }
    try {
        $ps = Get-CimInstance Win32_PerfFormattedData_PerfOS_Processor -ErrorAction Stop
        $coreArr = @()
        for ($i = 0; $i -lt $logicalCores; $i++) { $coreArr += $null }
        foreach ($p in $ps) {
            if ([string]$p.Name -match '^\d+$') {
                $idx = [int]$p.Name
                if ($idx -ge 0 -and $idx -lt $logicalCores) { $coreArr[$idx] = [double]$p.PercentProcessorTime }
            } elseif ([string]$p.Name -eq '_Total') {
                $r.sys_cpu_pct = $p.PercentProcessorTime
            }
        }
        $r.cores = $coreArr
    } catch { }
    try {
        $m = Get-CimInstance Win32_PerfFormattedData_PerfOS_Memory -ErrorAction Stop
        if ($m) { $r.sys_avail_mb = $m.AvailableMBytes; $r.sys_commit_mb = [math]::Round($m.CommittedBytes / 1MB, 1) }
    } catch { }
    try {
        $d = Get-CimInstance Win32_PerfFormattedData_PerfDisk_PhysicalDisk -Filter "Name='_Total'" -ErrorAction Stop
        if ($d) { $r.disk_read_kbps = [math]::Round($d.DiskReadBytesPerSec / 1KB, 1); $r.disk_write_kbps = [math]::Round($d.DiskWriteBytesPerSec / 1KB, 1) }
    } catch { }
    return $r
}

function Empty-Row($ts, $elapsed, $event, $pidValue) {
    return @($ts, $elapsed, $event, $pidValue) + $empty14 + $emptyCores
}

$start = Get-Date
$started = $false
$prevCpuTotal = $null
$prevTime = $null
$samples = 0
$waitNotice = $false

try {
    while ($true) {
        $now = Get-Date
        $elapsed = [math]::Round(($now - $start).TotalSeconds, 1)
        if ($DurationSeconds -gt 0 -and $elapsed -ge $DurationSeconds) { break }

        $proc = Get-Process -Name $ProcessName -ErrorAction SilentlyContinue | Select-Object -First 1
        if (-not $proc) {
            if ($WaitForProcess) {
                if (-not $waitNotice) {
                    $row = Empty-Row $now.ToString('o') (Format-Num $elapsed 1) 'WAITING' ''
                    Add-Content -Path $csvPath -Value ($row -join ';') -Encoding UTF8
                    $waitNotice = $true
                }
                Start-Sleep -Seconds ([math]::Max(1, [math]::Min(5, $IntervalSeconds)))
                continue
            } else {
                $row = Empty-Row $now.ToString('o') (Format-Num $elapsed 1) 'NO_PROCESS' ''
                Add-Content -Path $csvPath -Value ($row -join ';') -Encoding UTF8
                break
            }
        }

        if (-not $started) {
            $started = $true
            $row = Empty-Row $now.ToString('o') (Format-Num $elapsed 1) 'START' $proc.Id
            Add-Content -Path $csvPath -Value ($row -join ';') -Encoding UTF8
        }

        $cpuTotal = $null
        try { $cpuTotal = [double]$proc.TotalProcessorTime.TotalSeconds } catch { }
        $cpuPct = $null
        if ($null -ne $cpuTotal -and $null -ne $prevCpuTotal -and $null -ne $prevTime) {
            $dt = ($now - $prevTime).TotalSeconds
            if ($dt -gt 0) {
                $cpuPct = (($cpuTotal - $prevCpuTotal) / $dt / $logicalCores) * 100.0
            }
        }
        $prevCpuTotal = $cpuTotal
        $prevTime = $now

        $pp = Get-ProcPerf -procId $proc.Id
        $sp = Get-SystemPerf

        $ioRead = $null; $ioWrite = $null; $pageFaults = $null
        $wsMb = $null; $privMb = $null; $threads = $null; $handles = $null
        if ($pp) {
            $ioRead = [math]::Round($pp.IOReadBytesPerSec / 1KB, 1)
            $ioWrite = [math]::Round($pp.IOWriteBytesPerSec / 1KB, 1)
            $pageFaults = $pp.PageFaultsPerSec
            $wsMb = [math]::Round($pp.WorkingSet / 1MB, 1)
            $privMb = [math]::Round($pp.PrivateBytes / 1MB, 1)
            $threads = $pp.ThreadCount
            $handles = $pp.HandleCount
        } else {
            try { $wsMb = [math]::Round($proc.WorkingSet64 / 1MB, 1) } catch { }
            try { $privMb = [math]::Round($proc.PrivateMemorySize64 / 1MB, 1) } catch { }
            try { $threads = $proc.Threads.Count } catch { }
            try { $handles = $proc.HandleCount } catch { }
        }

        $coreVals = @()
        for ($i = 0; $i -lt $logicalCores; $i++) {
            $v = $null
            if ($sp.cores -and $i -lt $sp.cores.Count) { $v = $sp.cores[$i] }
            $coreVals += (Format-Num $v 1)
        }

        $row = @(
            $now.ToString('o'),
            (Format-Num $elapsed 1),
            'SAMPLE',
            $proc.Id,
            (Format-Num $cpuPct 2),
            (Format-Num $cpuTotal 2),
            (Format-Num $wsMb 1),
            (Format-Num $privMb 1),
            $threads,
            $handles,
            (Format-Num $ioRead 1),
            (Format-Num $ioWrite 1),
            (Format-Num $pageFaults 0),
            (Format-Num $sp.sys_cpu_pct 1),
            (Format-Num $sp.sys_avail_mb 0),
            (Format-Num $sp.sys_commit_mb 0),
            (Format-Num $sp.disk_read_kbps 1),
            (Format-Num $sp.disk_write_kbps 1)
        ) + $coreVals
        Add-Content -Path $csvPath -Value ($row -join ';') -Encoding UTF8
        $samples++

        $alive = Get-Process -Id $proc.Id -ErrorAction SilentlyContinue
        if ((-not $alive) -and $ExitOnProcessExit) { break }
        $work = ((Get-Date) - $now).TotalSeconds
        $sleep = $IntervalSeconds - $work
        if ($sleep -gt 0) { Start-Sleep -Milliseconds ([int]($sleep * 1000)) }
    }
} finally {
    $end = Get-Date
    $row = Empty-Row $end.ToString('o') (Format-Num ([math]::Round(($end - $start).TotalSeconds, 1)) 1) 'END' ''
    Add-Content -Path $csvPath -Value ($row -join ';') -Encoding UTF8
}

Write-Host ("BH3 perfmon done: samples=" + $samples)
Write-Host ("CSV    : " + $csvPath)
Write-Host ("System : " + $sysPath)
