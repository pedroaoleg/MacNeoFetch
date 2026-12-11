param(
    [switch]$Once
)

# Ensure UTF-8 characters (like degree symbol and prompt glyph) display cleanly
try {
    [Console]::OutputEncoding = [System.Text.Encoding]::UTF8
    [Console]::InputEncoding  = [System.Text.Encoding]::UTF8
} catch {}

# Fast Win32 APIs for real uptime & memory (zero slow WMI queries)
if (-not ("MacFetchSysStats" -as [type])) {
    Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;

public class MacFetchSysStats {
    [DllImport("kernel32.dll")]
    public static extern ulong GetTickCount64();

    [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Auto)]
    public class MEMORYSTATUSEX {
        public uint dwLength;
        public uint dwMemoryLoad;
        public ulong ullTotalPhys;
        public ulong ullAvailPhys;
        public ulong ullTotalPageFile;
        public ulong ullAvailPageFile;
        public ulong ullTotalVirtual;
        public ulong ullAvailVirtual;
        public ulong ullAvailExtendedVirtual;
        public MEMORYSTATUSEX() { this.dwLength = (uint)Marshal.SizeOf(typeof(MEMORYSTATUSEX)); }
    }

    [DllImport("kernel32.dll", CharSet = CharSet.Auto, SetLastError = true)]
    public static extern bool GlobalMemoryStatusEx([In, Out] MEMORYSTATUSEX lpBuffer);
}
"@
}

$ConfigPath = Join-Path $PSScriptRoot "Specs.ps1"

# Classic rainbow Apple ASCII logo (17 lines, 32-char column width)
$AppleLogo = @(
    @{ Color = "Green";      Text = "                    ..'         " }
    @{ Color = "Green";      Text = "                 ,xNMM.         " }
    @{ Color = "Green";      Text = "               .OMMMMo          " }
    @{ Color = "Green";      Text = '               lMM"             ' }
    @{ Color = "Green";      Text = "     .;loddo:.  .olloddol;.     " }
    @{ Color = "Green";      Text = "   cKMMMMMMMMMMNWMMMMMMMMMM0:   " }
    @{ Color = "Yellow";     Text = " .KMMMMMMMMMMMMMMMMMMMMMMMWd.   " }
    @{ Color = "Yellow";     Text = " XMMMMMMMMMMMMMMMMMMMMMMMX.     " }
    @{ Color = "Red";        Text = ";MMMMMMMMMMMMMMMMMMMMMMMM:      " }
    @{ Color = "Red";        Text = ":MMMMMMMMMMMMMMMMMMMMMMMM:      " }
    @{ Color = "Red";        Text = ".MMMMMMMMMMMMMMMMMMMMMMMMX.     " }
    @{ Color = "Magenta";    Text = " kMMMMMMMMMMMMMMMMMMMMMMMMWd.   " }
    @{ Color = "Magenta";    Text = " 'XMMMMMMMMMMMMMMMMMMMMMMMMMMk  " }
    @{ Color = "Magenta";    Text = "  'XMMMMMMMMMMMMMMMMMMMMMMMMK.  " }
    @{ Color = "Blue";       Text = "    kMMMMMMMMMMMMMMMMMMMMMMd    " }
    @{ Color = "Blue";       Text = "     ;KMMMMMMMWXXWMMMMMMMk.     " }
    @{ Color = "Blue";       Text = '       "cooc*"    "*coo''"       ' }
)

$LogoColumnWidth = 32
$BlankLogoColumn = " " * $LogoColumnWidth

# Valid PowerShell ConsoleColor names for inline {Color:text} parsing
$ValidColors = @(
    "Black", "DarkBlue", "DarkGreen", "DarkCyan", "DarkRed", "DarkMagenta",
    "DarkYellow", "Gray", "DarkGray", "Blue", "Green", "Cyan", "Red",
    "Magenta", "Yellow", "White"
)

function Get-TerminalWidth {
    try {
        $w = $Host.UI.RawUI.WindowSize.Width
        if ($w -gt 40) { return $w }
    } catch {}
    return $Config.MinWidth
}

function Get-PercentColor {
    param([int]$Percent, [switch]$Invert)
    if ($Invert) {
        if ($Percent -le 20) { return "Red" }
        if ($Percent -le 50) { return "Yellow" }
        return "Green"
    }
    if ($Percent -ge 80) { return "Red" }
    if ($Percent -ge 50) { return "Yellow" }
    return "Green"
}

function Get-RealStat {
    param([string]$Kind)
    switch ($Kind.ToLower()) {
        "user"      { return $env:USERNAME }
        "hostname"  { return $env:COMPUTERNAME }
        "lastlogin" {
            $culture = [System.Globalization.CultureInfo]::InvariantCulture
            return (Get-Date).ToString("ddd MMM dd HH:mm:ss", $culture) + " on ttys001"
        }
        "datetime" {
            return (Get-Date).ToString("yyyy-MM-dd HH:mm:ss")
        }
        "uptime" {
            $up = [TimeSpan]::FromMilliseconds([MacFetchSysStats]::GetTickCount64())
            $parts = @()
            if ($up.Days -gt 0)    { $parts += "$($up.Days) day" + $(if ($up.Days -ne 1) { "s" }) }
            if ($up.Hours -gt 0)   { $parts += "$($up.Hours) hour" + $(if ($up.Hours -ne 1) { "s" }) }
            if ($up.Minutes -gt 0 -or $parts.Count -eq 0) {
                $parts += "$($up.Minutes) min" + $(if ($up.Minutes -ne 1) { "s" })
            }
            return ($parts -join ", ")
        }
        "memory" {
            $mem = New-Object MacFetchSysStats+MEMORYSTATUSEX
            [void][MacFetchSysStats]::GlobalMemoryStatusEx($mem)
            $total = [math]::Round($mem.ullTotalPhys / 1GB, 2)
            $used  = [math]::Round(($mem.ullTotalPhys - $mem.ullAvailPhys) / 1GB, 2)
            $pct   = [int]$mem.dwMemoryLoad
            $c     = Get-PercentColor -Percent $pct
            return "$used GiB / $total GiB {$c`:($pct%)}"
        }
        "disk" {
            $driveLetter = ($env:SystemDrive -replace ':', '')
            if ([string]::IsNullOrEmpty($driveLetter)) { $driveLetter = "C" }
            $drv   = [System.IO.DriveInfo]::new($driveLetter)
            $total = [math]::Round($drv.TotalSize / 1GB, 1)
            $used  = [math]::Round(($drv.TotalSize - $drv.TotalFreeSpace) / 1GB, 1)
            $pct   = [int][math]::Round((($drv.TotalSize - $drv.TotalFreeSpace) / $drv.TotalSize) * 100)
            $c     = Get-PercentColor -Percent $pct
            return "$used GiB / $total GiB {$c`:($pct%)}"
        }
        "cpu" {
            $name = (Get-ItemProperty "HKLM:\HARDWARE\DESCRIPTION\System\CentralProcessor\0" -ErrorAction SilentlyContinue).ProcessorNameString
            if ($name) {
                $name = ($name -replace '\(R\)|\(TM\)|CPU', '' -replace '\s+', ' ').Trim()
                if ($name.Length -gt 34) { $name = $name.Substring(0, 34).Trim() }
                return "$name ($([Environment]::ProcessorCount))"
            }
            return "$([Environment]::ProcessorCount) cores"
        }
        "processes" {
            return "$((Get-Process).Count)"
        }
        "display" {
            try {
                Add-Type -AssemblyName System.Windows.Forms -ErrorAction Stop
                $b = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds
                return "$($b.Width)x$($b.Height)"
            } catch {
                return "Unknown"
            }
        }
        "battery" {
            try {
                Add-Type -AssemblyName System.Windows.Forms -ErrorAction Stop
                $ps = [System.Windows.Forms.SystemInformation]::PowerStatus
                if ($ps.BatteryChargeStatus -band [System.Windows.Forms.BatteryChargeStatus]::NoSystemBattery) {
                    return "No battery [AC]"
                }
                $pct = [int][math]::Round($ps.BatteryLifePercent * 100)
                $c   = Get-PercentColor -Percent $pct -Invert
                $ac  = if ($ps.PowerLineStatus -eq "Online") { "AC connected" } else { "Discharging" }
                return "{$c`:$pct%} [$ac]"
            } catch {
                return "Unknown"
            }
        }
        "localip" {
            try {
                $ip = [System.Net.Dns]::GetHostAddresses($env:COMPUTERNAME) |
                    Where-Object { $_.AddressFamily -eq 'InterNetwork' -and -not $_.ToString().StartsWith("127.") } |
                    Select-Object -First 1
                if ($ip) { return $ip.IPAddressToString }
            } catch {}
            return "Offline"
        }
        "locale" {
            return [System.Globalization.CultureInfo]::CurrentCulture.Name
        }
        default { return $Kind }
    }
}

function Guess-AutoKindFromKey {
    param([string]$Key)
    $k = $Key.ToLower()
    if ($k -match 'uptime')               { return "uptime" }
    if ($k -match 'memory|ram')           { return "memory" }
    if ($k -match 'disk|storage')         { return "disk" }
    if ($k -match 'cpu|processor|chip')   { return "cpu" }
    if ($k -match 'display|monitor|res')  { return "display" }
    if ($k -match 'process')              { return "processes" }
    if ($k -match 'battery')              { return "battery" }
    if ($k -match 'ip')                   { return "localip" }
    if ($k -match 'locale|lang')          { return "locale" }
    if ($k -match 'date|time')            { return "datetime" }
    return "datetime"
}

function Resolve-DynamicText {
    param([string]$Text, [string]$Mode, [string]$Key = "")
    if ([string]::IsNullOrEmpty($Text)) { return $Text }
    if ($Text -eq "AUTO") {
        $kind = if ($Mode -eq "AutoByKey") { Guess-AutoKindFromKey -Key $Key } else { $Mode }
        return Get-RealStat -Kind $kind
    }
    if ($Text -match '^AUTO:([A-Za-z]+)$') {
        return Get-RealStat -Kind $Matches[1]
    }
    # Replace inline {AUTO:kind} tags anywhere in a string
    return [regex]::Replace($Text, '\{AUTO:([A-Za-z]+)\}', {
        param($m)
        Get-RealStat -Kind $m.Groups[1].Value
    })
}

function Parse-ColoredSegments {
    param([string]$Text, [string]$DefaultColor)
    $segments = @()
    $pattern = '\{([A-Za-z]+):([^}]*)\}'
    $pos = 0
    foreach ($m in [regex]::Matches($Text, $pattern)) {
        if ($m.Index -gt $pos) {
            $segments += @{
                Text  = $Text.Substring($pos, $m.Index - $pos)
                Color = $DefaultColor
            }
        }
        $colorName = $m.Groups[1].Value
        if ($ValidColors -contains $colorName) {
            $segments += @{ Text = $m.Groups[2].Value; Color = $colorName }
        } else {
            $segments += @{ Text = $m.Value; Color = $DefaultColor }
        }
        $pos = $m.Index + $m.Length
    }
    if ($pos -lt $Text.Length) {
        $segments += @{ Text = $Text.Substring($pos); Color = $DefaultColor }
    }
    return $segments
}

function Write-Segments {
    param([array]$Segments)
    $totalLen = 0
    foreach ($seg in $Segments) {
        if ($seg.Text.Length -gt 0) {
            Write-Host -NoNewline $seg.Text -ForegroundColor $seg.Color
            $totalLen += $seg.Text.Length
        }
    }
    return $totalLen
}

function Write-Timing {
    param([int]$CurrentCol, [string]$TimingText, [int]$TermWidth)
    if (-not $Config.ShowTimings -or [string]::IsNullOrEmpty($TimingText)) {
        Write-Host ""
        return
    }
    $pad = $TermWidth - $CurrentCol - $TimingText.Length - 1
    if ($pad -lt 2) {
        # Skip timing on narrow windows so it doesn't wrap onto the next line
        Write-Host ""
        return
    }
    Write-Host -NoNewline (" " * $pad)
    Write-Host $TimingText -ForegroundColor $Config.TimingColor
}

function Load-SpecsConfig {
    . $ConfigPath
    $script:Config       = $Config
    $script:Specs        = $Specs
    $script:ExtraTimings = $ExtraTimings
}

function Render-Neofetch {
    if (-not (Test-Path -LiteralPath $ConfigPath)) {
        Write-Host "Error: Missing config file at $ConfigPath" -ForegroundColor Red
        return
    }

    # Reload Specs.ps1 every render so edits appear immediately
    Load-SpecsConfig

    if ($Config.WindowTitle) {
        try { $Host.UI.RawUI.WindowTitle = $Config.WindowTitle } catch {}
    }

    Clear-Host
    $termWidth = Get-TerminalWidth

    # 1. Top "Last login" line
    if (-not [string]::IsNullOrWhiteSpace($Config.LastLogin)) {
        $loginText = Resolve-DynamicText -Text $Config.LastLogin -Mode "lastlogin"
        Write-Host "Last login: $loginText" -ForegroundColor Gray
    }

    # 2. Build all right-hand rows (Header, Separator, Specs, Break, Palette Row 1 & 2)
    $rows = @()

    # Header: user@hostname
    $resolvedUser = Resolve-DynamicText -Text $Config.User -Mode "user"
    $resolvedHost = Resolve-DynamicText -Text $Config.Hostname -Mode "hostname"
    $headerText = "$resolvedUser@$resolvedHost"
    $rows += @{
        Type     = "Segments"
        Time     = $ExtraTimings.Header
        Segments = @(
            @{ Text = $resolvedUser; Color = $Config.UserColor }
            @{ Text = "@";           Color = $Config.AtColor }
            @{ Text = $resolvedHost; Color = $Config.HostColor }
        )
    }

    # Separator: ----------------------
    $rows += @{
        Type     = "Segments"
        Time     = $ExtraTimings.Separator
        Segments = @(
            @{ Text = ("-" * $headerText.Length); Color = $Config.SeparatorColor }
        )
    }

    # Specs rows
    foreach ($item in $Specs) {
        $rawVal = Resolve-DynamicText -Text $item.Value -Mode "AutoByKey" -Key $item.Key
        if ([string]::IsNullOrEmpty($item.Key) -and [string]::IsNullOrEmpty($rawVal)) {
            $rows += @{ Type = "Segments"; Time = $item.Time; Segments = @() }
            continue
        }
        $segs = @(@{ Text = "$($item.Key): "; Color = $Config.KeyColor })
        $segs += Parse-ColoredSegments -Text $rawVal -DefaultColor $Config.ValueColor
        $rows += @{
            Type     = "Segments"
            Time     = $item.Time
            Segments = $segs
        }
    }

    # Break + Color blocks
    if ($Config.ShowColorBlocks) {
        $rows += @{ Type = "Segments"; Time = $ExtraTimings.BreakLine; Segments = @() }
        $rows += @{
            Type   = "Palette"
            Time   = ""
            Colors = @("Black", "DarkRed", "DarkGreen", "DarkYellow", "DarkBlue", "DarkMagenta", "DarkCyan", "Gray")
        }
        $rows += @{
            Type   = "Palette"
            Time   = $ExtraTimings.ColorBlocks
            Colors = @("DarkGray", "Red", "Green", "Yellow", "Blue", "Magenta", "Cyan", "White")
        }
    }

    # 3. Render side-by-side: Logo on left, Info rows on right
    $totalLines = [Math]::Max($AppleLogo.Count, $rows.Count)
    for ($i = 0; $i -lt $totalLines; $i++) {
        if ($i -lt $AppleLogo.Count) {
            Write-Host -NoNewline $AppleLogo[$i].Text -ForegroundColor $AppleLogo[$i].Color
        } else {
            Write-Host -NoNewline $BlankLogoColumn
        }

        $col = $LogoColumnWidth
        if ($i -lt $rows.Count) {
            $row = $rows[$i]
            if ($row.Type -eq "Segments") {
                $col += Write-Segments -Segments $row.Segments
            } elseif ($row.Type -eq "Palette") {
                foreach ($bg in $row.Colors) {
                    Write-Host -NoNewline "   " -BackgroundColor $bg
                    $col += 3
                }
            }
            Write-Timing -CurrentCol $col -TimingText $row.Time -TermWidth $termWidth
        } else {
            Write-Host ""
        }
    }

    Write-Host ""
}

function Show-PromptHeader {
    if ([string]::IsNullOrEmpty($Config.PromptPath)) { return }
    Write-Host -NoNewline $Config.PromptPath -ForegroundColor Cyan
    if (-not [string]::IsNullOrWhiteSpace($Config.PromptExtra)) {
        $parts = $Config.PromptExtra -split ' ', 2
        if ($parts.Count -eq 2 -and $parts[0] -eq "via") {
            Write-Host -NoNewline " via " -ForegroundColor Gray
            Write-Host -NoNewline $parts[1] -ForegroundColor Green
        } else {
            Write-Host -NoNewline " $($Config.PromptExtra)" -ForegroundColor Green
        }
    }
    Write-Host ""
}

# Initial render
Render-Neofetch

if ($Once) { return }

# Keep WacOSTerminal open with an interactive macOS-style prompt
while ($true) {
    Show-PromptHeader
    Write-Host -NoNewline "$($Config.PromptSymbol) " -ForegroundColor Green

    $inputCmd = [Console]::ReadLine()
    if ($null -eq $inputCmd) { break }

    $trimmed = $inputCmd.Trim()
    switch -Regex ($trimmed) {
        '^$|^(neofetch|fastfetch|r|reload)$' {
            Render-Neofetch
        }
        '^(edit|config|specs)$' {
            Start-Process notepad.exe -ArgumentList "`"$ConfigPath`""
            Write-Host "Opened Specs.ps1 in Notepad. Press Enter here after saving to reload." -ForegroundColor DarkGray
        }
        '^(clear|cls)$' {
            Clear-Host
        }
        '^(help|\?)$' {
            Write-Host "Commands: [Enter] / fastfetch (reload) | edit (open Specs.ps1) | clear | exit" -ForegroundColor DarkGray
        }
        '^(exit|quit|q)$' {
            break
        }
        default {
            Write-Host "zsh: command not found: $trimmed" -ForegroundColor Red
        }
    }
    if ($trimmed -match '^(exit|quit|q)$') { break }
}
