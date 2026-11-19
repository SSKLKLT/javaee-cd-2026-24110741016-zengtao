# 部署后验证脚本（Windows PowerShell 版）
# 用法: powershell -ExecutionPolicy Bypass -File .\scripts\healthcheck.ps1 -BaseUrl http://localhost:8080/_3A-1.0-SNAPSHOT
param(
    [string]$BaseUrl = "http://localhost:8080/_3A-1.0-SNAPSHOT"
)

$ErrorActionPreference = "Continue"
$script:fail = $false

function Get-Status([string]$url) {
    $req = [System.Net.HttpWebRequest]::Create($url)
    $req.AllowAutoRedirect = $false
    $req.Timeout = 8000
    try {
        $resp = $req.GetResponse()
        $code = [int]$resp.StatusCode
        $sr = New-Object System.IO.StreamReader($resp.GetResponseStream())
        $body = $sr.ReadToEnd()
        $sr.Close(); $resp.Close()
        return @{ Code = $code; Body = $body }
    } catch [System.Net.WebException] {
        if ($_.Exception.Response) {
            return @{ Code = [int]$_.Exception.Response.StatusCode; Body = "" }
        }
        return @{ Code = 0; Body = "" }
    }
}

function Test-Step([string]$name, [string]$url, [int]$expect) {
    $r = Get-Status $url
    Write-Host ("  [{0}] {1} -> HTTP {2}（期望 {3}）" -f $name, $url, $r.Code, $expect)
    if ($r.Code -ne $expect) {
        Write-Host "        [FAIL]" -ForegroundColor Red
        $script:fail = $true
    }
    return $r
}

Write-Host "== 1. 健康检查" -ForegroundColor Cyan
$h = Test-Step "health" "$BaseUrl/health" 200
Write-Host ("        " + $h.Body)
if ($h.Body -notmatch '"status":"UP"') {
    Write-Host "        [FAIL] 健康检查未返回 UP" -ForegroundColor Red
    $script:fail = $true
}

Write-Host "== 2. 首页" -ForegroundColor Cyan
Test-Step "posts" "$BaseUrl/posts" 200 | Out-Null

Write-Host "== 3. 未登录访问 /admin 应被 AuthFilter 拦截" -ForegroundColor Cyan
Test-Step "admin" "$BaseUrl/admin" 302 | Out-Null

Write-Host "== 4. 静态资源" -ForegroundColor Cyan
Test-Step "css" "$BaseUrl/assets/style.css" 200 | Out-Null

if ($script:fail) {
    Write-Host "[FAIL] 部署验证未通过" -ForegroundColor Red
    exit 1
}
Write-Host "[OK] 部署验证通过" -ForegroundColor Green
exit 0
