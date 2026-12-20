#!/usr/bin/env bash
# ローカルAI対話キャラクター環境チェック（macOS / Linux）
# 前提ソフトの有無と、各サービスのポート応答を確認する。

set -u

OK="[OK]"
NG="[NG]"
fail=0

check_cmd() {
  local name="$1" cmd="$2"
  if command -v "$cmd" >/dev/null 2>&1; then
    printf '%s %-12s %s\n' "$OK" "$name" "$("$cmd" --version 2>&1 | head -n 1)"
  else
    printf '%s %-12s 見つかりません\n' "$NG" "$name"
    fail=1
  fi
}

check_port() {
  local name="$1" url="$2"
  if curl -s -o /dev/null --max-time 3 "$url"; then
    printf '%s %-12s %s に応答あり\n' "$OK" "$name" "$url"
  else
    printf '%s %-12s %s に応答なし（未起動の可能性）\n' "$NG" "$name" "$url"
    fail=1
  fi
}

echo "== 前提ソフト =="
check_cmd "Git" git
check_cmd "Node.js" node
if command -v python3 >/dev/null 2>&1; then
  check_cmd "Python" python3
else
  check_cmd "Python" python
fi
check_cmd "Ollama" ollama
check_cmd "curl" curl

echo
echo "== GPU =="
if command -v nvidia-smi >/dev/null 2>&1; then
  nvidia-smi --query-gpu=name,memory.total --format=csv,noheader
else
  echo "nvidia-smi が見つかりません（CPU 実行、または NVIDIA 以外の GPU）"
fi

echo
echo "== サービス応答 =="
if command -v curl >/dev/null 2>&1; then
  check_port "Ollama" "http://127.0.0.1:11434"
  check_port "SillyTavern" "http://127.0.0.1:8000"
  check_port "GPT-SoVITS" "http://127.0.0.1:9880/speakers"
else
  echo "curl がないためポート確認をスキップしました"
fi

echo
if [ "$fail" -eq 0 ]; then
  echo "すべての確認項目を満たしています。"
else
  echo "[NG] の項目を README のトラブルシューティングで確認してください。"
fi
exit "$fail"
