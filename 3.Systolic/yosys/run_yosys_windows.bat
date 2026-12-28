@echo off
cd /d "%~dp0.."
echo Running Yosys synthesis for systolic_accelerator4_fpga...
yosys -l yosys\synthesis.log -s yosys\run_yosys.ys
if errorlevel 1 (
  echo.
  echo ERROR: Yosys failed. Please send the last 40 lines of synthesis.log.
  pause
  exit /b 1
)
echo.
echo Yosys finished. Look for check: 0 problems and review the cell statistics.
pause
