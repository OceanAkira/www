@echo off
rem ローカルAI対話キャラクター環境チェック（Windows）
rem 前提ソフトの有無と、各サービスのポート応答を確認する。
chcp 65001 >nul
setlocal EnableDelayedExpansion

set FAIL=0

echo == 前提ソフト ==
call :check_cmd Git git
call :check_cmd Node.js node
call :check_cmd Python python
call :check_cmd Ollama ollama
call :check_cmd curl curl

echo.
echo == GPU ==
where nvidia-smi >nul 2>&1
if !errorlevel! equ 0 (
  nvidia-smi --query-gpu=name,memory.total --format=csv,noheader
) else (
  echo nvidia-smi が見つかりません（CPU 実行、または NVIDIA 以外の GPU）
)

echo.
echo == サービス応答 ==
call :check_port Ollama http://127.0.0.1:11434
call :check_port SillyTavern http://127.0.0.1:8000
call :check_port GPT-SoVITS http://127.0.0.1:9880/speakers

echo.
if !FAIL! equ 0 (
  echo すべての確認項目を満たしています。
) else (
  echo [NG] の項目を README のトラブルシューティングで確認してください。
)
pause
exit /b !FAIL!

:check_cmd
where %2 >nul 2>&1
if !errorlevel! equ 0 (
  for /f "delims=" %%v in ('%2 --version 2^>^&1') do (
    echo [OK] %1  %%v
    goto :eof
  )
) else (
  echo [NG] %1  見つかりません
  set FAIL=1
)
goto :eof

:check_port
curl -s -o nul --max-time 3 %2 >nul 2>&1
if !errorlevel! equ 0 (
  echo [OK] %1  %2 に応答あり
) else (
  echo [NG] %1  %2 に応答なし（未起動の可能性）
  set FAIL=1
)
goto :eof
