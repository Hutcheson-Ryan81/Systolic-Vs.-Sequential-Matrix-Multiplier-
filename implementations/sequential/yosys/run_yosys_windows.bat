@echo off
cd /d "%~dp0.."
echo Running Yosys synthesis for sequential_matrix4_fpga...
yosys -l yosys\synthesis.log -s yosys\run_yosys.ys
if errorlevel 1 (
  echo.
  echo ERROR: Yosys failed. Send the last 40 lines of synthesis.log.
  pause
  exit /b 1
)
echo.
echo Yosys finished. Check the actual check / stat lines in synthesis.log.
pause
