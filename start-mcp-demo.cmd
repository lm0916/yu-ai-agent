@echo off
setlocal

set "SCRIPT_PATH=D:\newDownload\yu-ai-agent-master\yu-ai-agent-master\start-mcp-demo.ps1"

if not exist "%SCRIPT_PATH%" (
  echo Cannot find %SCRIPT_PATH%
  pause
  exit /b 1
)

powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%SCRIPT_PATH%" %*
pause
