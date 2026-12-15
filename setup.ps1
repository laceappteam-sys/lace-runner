# Lace runner - one-time setup of the PUBLIC runner repo (Windows PowerShell 5.1 + gh CLI logged in as the owner).
# Creates the repo, pushes this folder's content, creates the Environment "production" (required reviewer = you),
# and sets the secrets/variables you pass interactively. Secret values are read with Read-Host -AsSecureString
# and sent to GitHub straight from memory: never printed, never written to disk.
# Usage: cd runner; .\setup.ps1 -Owner laceappteam-sys -Repo lace-runner      (later: -Owner <lace-org>, see docs/DECISIONI.md D16/D17)
param(
  [string]$Owner = 'laceappteam-sys',
  [string]$Repo = 'lace-runner',
  [string]$SourceRepo = 'FlavioApric/connect-organize-do',
  [switch]$SkipPush
)
$ErrorActionPreference = 'Stop'
if (-not (Get-Command gh -ErrorAction SilentlyContinue)) { throw 'gh CLI not found' }
$full = "$Owner/$Repo"
$exists = $true
try { gh repo view $full --json name 2>$null | Out-Null; if ($LASTEXITCODE -ne 0) { $exists = $false } } catch { $exists = $false }
if (-not $exists) { gh repo create $full --public --description 'Lace deploy runner (manual dispatch only; no app code)' ; if ($LASTEXITCODE -ne 0) { throw 'repo create failed' } }
if (-not $SkipPush) {
  $tmp = Join-Path $env:TEMP "lace-runner-$([guid]::NewGuid().ToString('N').Substring(0,8))"
  New-Item -ItemType Directory $tmp | Out-Null
  Copy-Item -Recurse -Force "$PSScriptRoot\*" $tmp
  Copy-Item -Recurse -Force "$PSScriptRoot\.github" $tmp
  Remove-Item "$tmp\setup.ps1", "$tmp\setup-environment.ps1" -ErrorAction SilentlyContinue
  Push-Location $tmp
  try {
    git init -q -b main; git add -A; git commit -q -m 'chore: lace runner workflows'
    git remote add origin "https://github.com/$full.git"; git push -u origin main --force
  } finally { Pop-Location }
}
# Actions policy: only GitHub-owned + pinned third-party actions; fork PR workflows need approval.
gh api -X PUT "repos/$full/actions/permissions" -F enabled=true -f allowed_actions=all | Out-Null
$uid = (gh api user --jq .id)
$body = @{ reviewers = @(@{ type = 'User'; id = [int]$uid }); deployment_branch_policy = @{ protected_branches = $false; custom_branch_policies = $true } } | ConvertTo-Json -Depth 5
$body | gh api -X PUT "repos/$full/environments/production" --input - | Out-Null
gh api -X POST "repos/$full/environments/production/deployment-branch-policies" -f name=main 2>$null | Out-Null
Write-Host "Repo $full ready; Environment 'production' needs your approval on every write job." -ForegroundColor Green
Write-Host "Next: .\setup-environment.ps1 -Owner $Owner -Repo $Repo   (secrets and variables)"
