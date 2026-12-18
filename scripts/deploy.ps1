# GridPulse 360 - staged deployment (Windows PowerShell)
# Usage: powershell -ExecutionPolicy Bypass -File .\scripts\deploy.ps1 [org-alias]
param([string]$Org = "gridpulse")

function Run-Stage($Title, $Manifest, $Required, [string[]]$Extra = @()) {
    Write-Host ""; Write-Host "==== $Title" -ForegroundColor Cyan
    & sf project deploy start --target-org $Org --manifest "manifest/$Manifest" --wait 30 @Extra
    if ($LASTEXITCODE -eq 0) { Write-Host "OK: $Title" -ForegroundColor Green; return }
    if ($Required) { Write-Host "FAILED: $Title. Fix the error above and run the script again." -ForegroundColor Red; exit 1 }
    Write-Host "WARNING: $Title did not deploy. The core app works without it; see docs/TROUBLESHOOTING.md." -ForegroundColor Yellow
}

Run-Stage "Stage 1/5  Data model, SLA metadata, layouts, tabs"        "1-data-model.xml"              $true
Run-Stage "Stage 2/5  Apex, triggers, Lightning web component + tests" "2-code.xml"                    $true @("--test-level", "RunSpecifiedTests", "--tests", "GridPulseTests", "--tests", "GridPulseFlowTests")
Run-Stage "Stage 3/5  Flows, approval, Control Room, app, permissions" "3-automation-and-ui.xml"       $true
Write-Host ""; Write-Host "==== Assigning GridPulse Admin permission set to you" -ForegroundColor Cyan
& sf org assign permset --name GridPulse_Admin --target-org $Org
Run-Stage "Stage 4/5  Roles, matching rule, reports, dashboard"        "4-org-setup-and-analytics.xml" $false
Write-Host "Waiting 60 s for the matching rule to activate..."; Start-Sleep -Seconds 60
Run-Stage "Stage 5/5  Duplicate rule"                                  "5-duplicate-rule.xml"          $false

Write-Host ""
Write-Host "Deployment finished. Next:" -ForegroundColor Green
Write-Host "  1. Setup > Flows: activate the 5 GridPulse flows"
Write-Host "  2. sf apex run --file scripts/apex/load-demo-data.apex    --target-org $Org"
Write-Host "  3. sf apex run --file scripts/apex/create-demo-users.apex --target-org $Org"
Write-Host "  4. sf apex run test --class-names GridPulseTests --class-names GridPulseFlowTests --result-format human --code-coverage --target-org $Org"
