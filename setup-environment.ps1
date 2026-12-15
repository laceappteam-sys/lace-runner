# Lace runner - sets repository secrets/variables and Environment "production" secrets. Values are prompted
# (SecureString) and piped to `gh secret set` via stdin: never echoed, never stored. Press Enter to skip an item.
# Names are documented in docs/MANUAL_STEPS.md.
param([string]$Owner = 'laceappteam-sys', [string]$Repo = 'lace-runner')
$ErrorActionPreference = 'Stop'
$full = "$Owner/$Repo"
function Set-Sec([string]$name, [string]$envName) {
  $s = Read-Host "$name$(if ($envName) { " (env $envName)" })" -AsSecureString
  $b = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($s)
  try {
    $v = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($b)
    if (-not $v) { Write-Host "  skipped $name"; return }
    $a = @('secret', 'set', $name, '--repo', $full)
    if ($envName) { $a += @('--env', $envName) }
    $v | & gh @a
  } finally { [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($b) }
}
function Set-Var([string]$name, [string]$hint) {
  $v = Read-Host "$name ($hint)"
  if ($v) { gh variable set $name --repo $full --body $v }
}
Write-Host '--- repo secrets (read-only source access) ---'
Set-Sec 'SOURCE_REPO_TOKEN' ''          # fine-grained PAT: Contents read on the source repo
Write-Host '--- Environment production (write access, owner approval) ---'
Set-Sec 'REPO_WRITE_TOKEN' 'production'     # fine-grained PAT: Contents + Pull requests write on the source repo
Set-Sec 'SUPABASE_ACCESS_TOKEN' 'production'
Set-Sec 'VITE_SUPABASE_URL' 'production'
Set-Sec 'VITE_SUPABASE_ANON_KEY' 'production'
Set-Sec 'IOS_DISTRIBUTION_CERTIFICATE_BASE64' 'production'
Set-Sec 'IOS_CERTIFICATE_PASSWORD' 'production'
Set-Sec 'IOS_PROVISIONING_PROFILE_BASE64' 'production'
Set-Sec 'IOS_TEAM_ID' 'production'
Set-Sec 'APP_STORE_CONNECT_API_KEY' 'production'
Set-Sec 'APP_STORE_CONNECT_KEY_ID' 'production'
Set-Sec 'APP_STORE_CONNECT_ISSUER_ID' 'production'
Write-Host '--- variables (not secret) ---'
Set-Var 'SUPABASE_PROJECT_REF' '20-char Lace project ref'
Set-Var 'APP_BASE_URL' 'https://<lace-app host>, no trailing slash'
Write-Host 'Done. Verify with the "Check tokens" workflow.' -ForegroundColor Green
