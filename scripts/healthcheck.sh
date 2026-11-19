#!/usr/bin/env bash
# 部署后验证脚本（实验七加固项 2）：健康检查 + 首页 + 关键页面
# 用法：./scripts/healthcheck.sh [BASE_URL]
#   默认 BASE_URL=http://localhost:8080/_3A-1.0-SNAPSHOT
set -u

BASE="${1:-http://localhost:8080/_3A-1.0-SNAPSHOT}"
FAIL=0

echo "== 1. 健康检查 $BASE/health"
body=$(curl -s --max-time 8 "$BASE/health") || true
code=$(curl -s -o /dev/null -w "%{http_code}" --max-time 8 "$BASE/health")
echo "HTTP $code"
echo "$body"
echo "$body" | grep -q '"status":"UP"' || { echo "[FAIL] 健康检查未返回 UP"; FAIL=1; }

echo "== 2. 首页 /posts"
code=$(curl -s -o /dev/null -w "%{http_code}" --max-time 8 "$BASE/posts")
echo "HTTP $code"
[ "$code" = "200" ] || { echo "[FAIL] /posts 不是 200"; FAIL=1; }

echo "== 3. 未登录访问 /admin 应被拦截（302）"
code=$(curl -s -o /dev/null -w "%{http_code}" --max-time 8 "$BASE/admin")
echo "HTTP $code"
[ "$code" = "302" ] || { echo "[WARN] /admin 期望 302，实际 $code"; }

echo "== 4. 静态资源"
code=$(curl -s -o /dev/null -w "%{http_code}" --max-time 8 "$BASE/assets/style.css")
echo "assets/style.css HTTP $code"

if [ "$FAIL" -eq 0 ]; then
  echo "[OK] 部署验证通过"
  exit 0
else
  echo "[FAIL] 部署验证未通过，请查看上方输出与 Tomcat 日志"
  exit 1
fi