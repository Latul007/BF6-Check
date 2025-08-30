Write-Host "=== Battlefield 6 Compatibility Check ===" -ForegroundColor Cyan

# --- TPM 2.0 ---
$tpm = Get-WmiObject -Namespace "Root\CIMv2\Security\MicrosoftTpm" -Class Win32_Tpm -ErrorAction SilentlyContinue
if ($tpm -and $tpm.SpecVersion -match "2.0") {
    Write-Host "TPM 2.0: OK" -ForegroundColor Green
} else {
    Write-Host "TPM 2.0: FAIL" -ForegroundColor Red
}

# --- Secure Boot ---
try {
    $secureBoot = Confirm-SecureBootUEFI
    if ($secureBoot -eq $true) {
        Write-Host "Secure Boot: Enabled" -ForegroundColor Green
    } else {
        Write-Host "Secure Boot: Disabled" -ForegroundColor Red
    }
} catch {
    Write-Host "Secure Boot: Not supported" -ForegroundColor Red
}

# --- VBS / HVCI ---
$vbsStatus = $null
$hvciStatus = $null
$noteVBS = ""

# Try via Win32_DeviceGuard (Windows 11)
try {
    $guard = Get-CimInstance -ClassName Win32_DeviceGuard -ErrorAction Stop
    if ($guard.VirtualizationBasedSecurityStatus -eq 2) {
        $vbsStatus = "Enabled"
    } else {
        $vbsStatus = "Disabled"
    }

    if ($guard.SecurityServicesRunning -contains 1) {
        $hvciStatus = "Enabled"
    } else {
        $hvciStatus = "Disabled"
    }
} catch {
    # Fallback Windows 10 via registry
    try { $vbs = (Get-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Control\DeviceGuard").EnableVirtualizationBasedSecurity } catch { $vbs = 0 }
    try { $hvci = (Get-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Control\DeviceGuard\Scenarios\HypervisorEnforcedCodeIntegrity").Enabled } catch { $hvci = 0 }

    if ($vbs -eq 1) { 
        $vbsStatus = "Enabled"
        # Add note for Windows 10
        $noteVBS = "Note: On Windows 10 22H2, VBS may appear Disabled in some scripts even if it is actually active."
    } else { 
        $vbsStatus = "Disabled" 
    }
    if ($hvci -eq 1) { $hvciStatus = "Enabled" } else { $hvciStatus = "Disabled" }
}

Write-Host "VBS: $vbsStatus" -ForegroundColor Cyan
if ($noteVBS) { Write-Host $noteVBS -ForegroundColor Yellow }

Write-Host "HVCI: $hvciStatus" -ForegroundColor Cyan

Write-Host "`n--- Manual / Manuel Verification ---" -ForegroundColor Magenta
Write-Host "1. Press Windows + R, type 'msinfo32', press Enter." -ForegroundColor Magenta
Write-Host "   / Appuyez sur Windows + R, tapez 'msinfo32', puis Entree." -ForegroundColor Magenta
Write-Host "   Check 'Virtualization-based Security' field:" -ForegroundColor Magenta
Write-Host "   / Verifiez le champ 'Securite basee sur la virtualisation' :" -ForegroundColor Magenta
Write-Host "      - If it says 'Running' -> VBS is active." -ForegroundColor Magenta
Write-Host "      / Si indique 'En cours d'utilisation' -> VBS est active." -ForegroundColor Magenta

Write-Host "2. Open Windows Security -> Device Security -> Core Isolation -> Memory Integrity." -ForegroundColor Magenta
Write-Host "   / Ouvrez Securite Windows -> Securite de l'appareil -> Isolation du noyau -> Integrite de la memoire." -ForegroundColor Magenta
Write-Host "      - If Memory Integrity is ON -> HVCI is active." -ForegroundColor Magenta
Write-Host "      / Si l'integrite de la memoire est activee -> HVCI est active." -ForegroundColor Magenta


Write-Host "`n=== Check Complete ==="
