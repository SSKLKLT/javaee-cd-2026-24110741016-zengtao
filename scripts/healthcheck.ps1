# 部署后验证脚本（Windows PowerShell 版）
# 用法：powershell -ExecutionPolicy Bypass -File .\scripts\healthcheck.ps1 [-BaseUrl http://localhost:8080/_3A-1.0-SNAPSHOT]
param(
    [string]$BaseUrl = "http://localhost:8080/_3A-1.0-SNAPSHOT"
)

$ErrorActionPreference = "Continue"
$fail = $false

function Test-Url($url, $expect) {
    try {
        $r = Invoke-WebRequest -Uri $url -TimeoutSec 8 -UseBasicParsing -MaximumRedirection 0
        $code = [int]$r.StatusCode
        $content = $r.Content
    } catch {
        $resp = $_.Exception.Response
        if ($resp) { $code = [int]$resp.StatusCode; $content = "" }
        else { $code = 0; $content = "" }
    }
    Write-Host ("  {0} -> HTTP {1}" -f $url, $code)
    if ($expect -and $code -ne $expect) {
        Write-Host ("  [FAIL] 期望 HTTP {0}" -f $expect) -ForegroundColor Red
        return $null
    }
    return $content
}

Write-Host "== 1. 健康检查" -ForegroundColor Cyan
$json = Test-Url "$BaseUrl/health" 200
Write-Host "  $json"
if (-not $json -or $json -notmatch '"status":"UP"') {
    Write-Host "  [FAIL] 健康检查未返回 UP" -ForegroundColor Red
    $fail = $true
}

Write-Host "== 2. 首页 /posts" -ForegroundColor Cyan
Test-Url "$BaseUrl/posts" 200 | Out-Null

Write-Host "== 3. 未登录访问 /admin 应被 AuthFilter 拦截（302）" -ForegroundColor Cyan
Test-Url "$BaseUrl/admin" 302 | Out-Null

Write-Host "== 4. 静态资源" -ForegroundColor Cyan
Test-Url "$BaseUrl/assets/style.css" 200 | Out-Null

if ($fail) {
    Write-Host "[FAIL] 部署验证未通过" -ForegroundColor Red
    exit 1
}
Write-Host "[OK] 部署验证通过" -ForegroundColor Green
exit 0