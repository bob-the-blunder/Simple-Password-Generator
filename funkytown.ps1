# Password Generator (Safe for net user / shells)
# Easy: 10 chars, exactly 3 digits, 1-2 safe specials, includes upper+lower
# Hard: 0–19 chars (default 18), safe specials only
# Menu loops so the window stays open.

Set-StrictMode -Version Latest

function Get-RandomChar {
    param([Parameter(Mandatory)][string]$Chars)
    $Chars[(Get-Random -Minimum 0 -Maximum $Chars.Length)]
}

function Shuffle-String {
    param([Parameter(Mandatory)][string]$InputString)
    -join ($InputString.ToCharArray() | Sort-Object { Get-Random })
}

function New-PasswordEasy {
    # Safe sets (avoid confusing chars)
    $upper   = "ABCDEFGHJKLMNPQRSTUVWXYZ"  # removed I/O
    $lower   = "abcdefghjkmnpqrstuvwxyz"   # removed l/o
    $digits  = "23456789"                  # removed 0/1
    $special = "@#$-_+=?*"

    $totalLength  = 10
    $digitCount   = 3
    $specialCount = Get-Random -Minimum 1 -Maximum 3  # 1 or 2
    $letterCount  = $totalLength - $digitCount - $specialCount

    if ($letterCount -lt 2) { throw "Easy rules invalid (not enough room for upper+lower)." }

    $chars = @()

    # Ensure at least one upper + one lower
    $chars += Get-RandomChar -Chars $upper
    $chars += Get-RandomChar -Chars $lower

    # Fill remaining letters
    for ($i = 2; $i -lt $letterCount; $i++) {
        if ((Get-Random -Minimum 0 -Maximum 2) -eq 0) {
            $chars += Get-RandomChar -Chars $upper
        } else {
            $chars += Get-RandomChar -Chars $lower
        }
    }

    # Add exactly 3 digits
    for ($i = 0; $i -lt $digitCount; $i++) {
        $chars += Get-RandomChar -Chars $digits
    }

    # Add 1-2 specials
    for ($i = 0; $i -lt $specialCount; $i++) {
        $chars += Get-RandomChar -Chars $special
    }

    return Shuffle-String -InputString (-join $chars)
}

function New-PasswordHard {
    param([int]$Length = 18)

    # Clamp range between 0 and 19
    if ($Length -lt 0)  { $Length = 0 }
    if ($Length -gt 19) { $Length = 19 }

    if ($Length -eq 0) { return "" }

    $upper   = "ABCDEFGHIJKLMNOPQRSTUVWXYZ"
    $lower   = "abcdefghijklmnopqrstuvwxyz"
    $digits  = "0123456789"
    $special = "@#$-_+=?*"
    $all     = $upper + $lower + $digits + $special

    $chars = @()

    # If length is at least 4, guarantee 1 of each category
    if ($Length -ge 4) {
        $chars += Get-RandomChar -Chars $upper
        $chars += Get-RandomChar -Chars $lower
        $chars += Get-RandomChar -Chars $digits
        $chars += Get-RandomChar -Chars $special
    }

    # Fill remaining
    for ($i = $chars.Count; $i -lt $Length; $i++) {
        $chars += Get-RandomChar -Chars $all
    }

    # Shuffle and return
    return Shuffle-String -InputString (-join $chars)
}

function Try-CopyToClipboard {
    param([Parameter(Mandatory)][string]$Text)
    try { Set-Clipboard -Value $Text; return $true } catch { return $false }
}

function Show-MainMenu {
    Clear-Host
    Write-Host "==============================="
    Write-Host " Password Generator (Safe Set)"
    Write-Host "==============================="
    Write-Host "Safe specials: @ # $ _ - + = ? *"
    Write-Host ""
    Write-Host "1) Easy  (10 chars, 3 digits, 1-2 specials)"
    Write-Host "2) Hard  (0-19 chars, default 18)"
    Write-Host "Q) Quit"
    Write-Host ""
}

function Show-AfterMenu {
    Write-Host ""
    Write-Host "What next?"
    Write-Host "1) Generate Easy"
    Write-Host "2) Generate Hard"
    Write-Host "3) Back to main menu"
    Write-Host "Q) Quit"
    Write-Host ""
}

while ($true) {
    Show-MainMenu
    $choice = (Read-Host "Choose an option").Trim().ToUpperInvariant()

    if ($choice -eq "Q") { break }

    $password = $null
    $lastMode = $null

    switch ($choice) {
        "1" {
            $password = New-PasswordEasy
            $lastMode = "Easy"
        }
        "2" {
            $lenInput = Read-Host "Hard password length (Enter for default 18, range 0-19)"
            if ([string]::IsNullOrWhiteSpace($lenInput)) {
                $password = New-PasswordHard -Length 18
            } else {
                try {
                    $password = New-PasswordHard -Length ([int]$lenInput)
                } catch {
                    Write-Host "Invalid length. Using default 18."
                    $password = New-PasswordHard -Length 18
                }
            }
            $lastMode = "Hard"
        }
        default {
            Write-Host "Invalid selection. Press Enter to try again."
            [void](Read-Host "")
            continue
        }
    }

    Clear-Host
    Write-Host "Generated password ($lastMode):"
    Write-Host ""
    Write-Host "  $password"
    Write-Host ""
    if (Try-CopyToClipboard -Text $password) {
        Write-Host "(Copied to clipboard)"
    } else {
        Write-Host "(Could not copy to clipboard on this system)"
    }

    while ($true) {
        Show-AfterMenu
        $next = (Read-Host "Choose 1 / 2 / 3 / Q").Trim().ToUpperInvariant()

        if ($next -eq "Q") { break 2 } # exit whole script
        if ($next -eq "3") { break }   # back to main menu

        if ($next -eq "1") {
            $password = New-PasswordEasy
            $lastMode = "Easy"
        } elseif ($next -eq "2") {
            $lenInput = Read-Host "Hard password length (Enter for default 18, range 0-19)"
            if ([string]::IsNullOrWhiteSpace($lenInput)) {
                $password = New-PasswordHard -Length 18
            } else {
                try {
                    $password = New-PasswordHard -Length ([int]$lenInput)
                } catch {
                    Write-Host "Invalid length. Using default 18."
                    $password = New-PasswordHard -Length 18
                }
            }
            $lastMode = "Hard"
        } else {
            Write-Host "Invalid selection. Try again."
            continue
        }

        Clear-Host
        Write-Host "Generated password ($lastMode):"
        Write-Host ""
        Write-Host "  $password"
        Write-Host ""
        if (Try-CopyToClipboard -Text $password) {
            Write-Host "(Copied to clipboard)"
        } else {
            Write-Host "(Could not copy to clipboard on this system)"
        }
    }
}

Write-Host ""
Write-Host "Goodbye. Press Enter to close."
[void](Read-Host "")