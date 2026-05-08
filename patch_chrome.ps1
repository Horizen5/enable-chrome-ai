$chromeUserPath = "$env:LOCALAPPDATA\Google\Chrome\User Data"
$localStatePath = Join-Path $chromeUserPath "Local State"
$lastVersionPath = Join-Path $chromeUserPath "Last Version"

$lastVersion = Get-Content $lastVersionPath -Raw
Write-Host "Chrome Version: $lastVersion"

$localStateJson = Get-Content $localStatePath -Raw -Encoding UTF8
$localState = $localStateJson | ConvertFrom-Json

$modified = $false

function Set-GlicEligible {
    param($obj)
    $localModified = $false
    if ($obj -is [System.Management.Automation.PSCustomObject]) {
        foreach ($prop in $obj.PSObject.Properties) {
            if ($prop.Name -eq "is_glic_eligible" -and $prop.Value -ne $true) {
                $obj.$($prop.Name) = $true
                $localModified = $true
                Write-Host "Patched is_glic_eligible"
            } elseif ($prop.Value -is [System.Management.Automation.PSCustomObject] -or $prop.Value -is [array]) {
                if (Set-GlicEligible $prop.Value) {
                    $localModified = $true
                }
            }
        }
    } elseif ($obj -is [array]) {
        foreach ($item in $obj) {
            if ($item -is [System.Management.Automation.PSCustomObject] -or $item -is [array]) {
                if (Set-GlicEligible $item) {
                    $localModified = $true
                }
            }
        }
    }
    return $localModified
}

if (Set-GlicEligible $localState) {
    $modified = $true
}

if ($localState.variations_country -ne "us") {
    $localState | Add-Member -MemberType NoteProperty -Name "variations_country" -Value "us" -Force
    $modified = $true
    Write-Host "Patched variations_country"
}

if ($localState.PSObject.Properties['variations_permanent_consistency_country']) {
    $vpcc = $localState.variations_permanent_consistency_country
    if ($vpcc -is [array] -and $vpcc.Count -ge 2) {
        if ($vpcc[0] -ne $lastVersion -or $vpcc[1] -ne "us") {
            $localState.variations_permanent_consistency_country[0] = $lastVersion
            $localState.variations_permanent_consistency_country[1] = "us"
            $modified = $true
            Write-Host "Patched variations_permanent_consistency_country"
        }
    }
}

if ($modified) {
    $localState | ConvertTo-Json -Depth 100 | Set-Content $localStatePath -Encoding UTF8 -NoNewline
    Write-Host "Succeeded in patching Local State"
} else {
    Write-Host "No need to patch Local State"
}

Write-Host "Restarting Chrome..."
Start-Process "chrome.exe"