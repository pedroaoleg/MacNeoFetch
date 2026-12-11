# ==============================================================================
#  MacNeofetch - Easy Specs & Appearance Config
# ==============================================================================
# Edit anything below, save this file, and press Enter in the terminal to reload!
#
# HOW TO EDIT:
#   - Change any text inside quotes "..."
#   - Comment out (#) or delete a line in $Specs to hide it
#   - Copy a line in $Specs to add a new custom spec
#   - Use "AUTO" on any Value (or User / Hostname / LastLogin) for REAL live
#     Windows stats! Or use inline tags like "{AUTO:uptime}", "{AUTO:memory}",
#     "{AUTO:disk}", "{AUTO:cpu}", "{AUTO:display}", "{AUTO:battery}",
#     "{AUTO:processes}", "{AUTO:localip}", "{AUTO:locale}", "{AUTO:datetime}".
#   - Highlight part of a value with {Color:text}, for example:
#       "5.81 GiB / 8.00 GiB {Yellow:(73%)}"
#     Supported colors:
#       Green, Yellow, Red, Cyan, Blue, Magenta, White, Gray, DarkGray,
#       DarkGreen, DarkYellow, DarkRed, DarkCyan, DarkBlue, DarkMagenta
# ==============================================================================

$Config = @{
    # Terminal window title
    WindowTitle     = "~"

    # Top "Last login" line ("" = hidden, "AUTO" = current time)
    LastLogin       = ""

    # Header: user@hostname (set either to "AUTO" for your Windows name)
    User            = "bingsports"
    Hostname        = "iMac-Pro"

    # Right-hand millisecond timings column ($true = show, $false = hide)
    # Tip: Keep $false on narrow (80-col) windows so lines don't wrap
    ShowTimings     = $false
    # Fallback terminal width used for right-aligning timings
    MinWidth        = 80

    # Bottom 8x2 color palette blocks ($true = show, $false = hide)
    ShowColorBlocks = $true

    # Bottom prompt appearance (set PromptPath = "" to skip the prompt line)
    PromptPath      = "~"
    PromptExtra     = "via ⬢ v22.9.0"              # e.g. "via ⬢ v22.9.0" or "" to hide
    PromptSymbol    = "❯"                          # Change to ">" if your font doesn't support it

    # Theme colors
    UserColor       = "Green"
    AtColor         = "White"
    HostColor       = "Green"
    SeparatorColor  = "Gray"
    KeyColor        = "Yellow"
    ValueColor      = "Gray"
    TimingColor     = "DarkGray"
}

# ==============================================================================
#  SYSTEM SPECS LIST
# ==============================================================================
# Tips:
#   - Set Value = "AUTO" to automatically read your real Windows stat for that row.
#   - Set Value = "" on any row if you want a blank spacer row.
#   - Time is optional (used only when ShowTimings = $true).
# ==============================================================================

$Specs = @(
    @{ Key = "OS";            Value = "macOS Tahoe 26.7.2 x86_64";                            Time = "0.022ms" }
    @{ Key = "Host";          Value = "iMac Pro (2017)";                                        Time = "0.254ms" }
    @{ Key = "Serial";        Value = "C02V90X8HX87";                                           Time = "0.081ms" }
    @{ Key = "Kernel";        Value = "Darwin 25.0.0";                                          Time = "0.007ms" }
    @{ Key = "Uptime";        Value = "AUTO";                                                   Time = "0.015ms" }
    @{ Key = "Packages";      Value = "140 (brew), 1 (brew-cask)";                              Time = "0.279ms" }
    @{ Key = "Shell";         Value = "zsh 5.9";                                                Time = "7.142ms" }
    @{ Key = "Display";       Value = "Studio Display (5120x2880) [External]";                  Time = "144.937ms" }
    @{ Key = "Terminal";      Value = "iTerm 3.5beta2";                                         Time = "2.531ms" }
    @{ Key = "CPU";           Value = "3.5 GHz Intel Core Processor";                           Time = "1.330ms" }
    @{ Key = "GPU";           Value = "AMD Radeon RX 6800 XT 16GB";                             Time = "15.098ms" }
    @{ Key = "Memory";        Value = "AUTO";                                                   Time = "0.034ms" } # or "32 GB 3200 MHz DDR4"
    @{ Key = "Disk (/)";      Value = "AUTO";                                                   Time = "0.298ms" } # or "Macintosh HD"
    @{ Key = "Locale";        Value = "en_US.UTF-8";                                            Time = "0.005ms" }

    # Optional extra specs (remove the '#' on any line to show it):
    # @{ Key = "Bios (UEFI)";   Value = "478.0.0.0.0";                                          Time = "0.081ms" }
    # @{ Key = "Processes";     Value = "AUTO";                                                 Time = "0.131ms" }
    # @{ Key = "Swap";          Value = "45.50 MiB / 1.00 GiB {Green:(4%)}";                    Time = "0.015ms" }
    # @{ Key = "Media";         Value = "Yu-Peng Chen - Daughter of the Sea (Playing)";         Time = "111.985ms" }
    # @{ Key = "Local IP";      Value = "AUTO";                                                 Time = "0.213ms" }
    # @{ Key = "Vulkan";        Value = "1.2.290 - MoltenVK [1.2.10]";                          Time = "7.611ms" }
    # @{ Key = "OpenGL";        Value = "4.1 INTEL-18.8.4";                                     Time = "21.508ms" }
    # @{ Key = "Sound";         Value = "Built-in Output {Green:(56%)}";                        Time = "200.239ms" }
    # @{ Key = "Date & Time";   Value = "AUTO";                                                 Time = "0.023ms" }
)

# Timings for the header, separator, blank break, and color blocks
$ExtraTimings = @{
    Header      = "0.020ms"
    Separator   = "0.414ms"
    BreakLine   = "0.007ms"
    ColorBlocks = "0.021ms"
}
