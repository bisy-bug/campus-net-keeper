@echo off
cd /d "%~dp0"
where python >nul 2>nul
if errorlevel 1 (
  echo.
  echo [错误] 未检测到 Python。请先安装 Python 3：https://www.python.org/downloads/
  echo 安装时务必勾选 "Add python.exe to PATH"，装好后重新双击本文件。
  echo.
  pause
  exit /b 1
)
python "%~dp0keepnet.py" install
if errorlevel 1 (
  echo.
  echo 安装过程出现问题，请把上面的提示截图反馈。
  pause
)
