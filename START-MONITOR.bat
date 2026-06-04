@echo off
REM ===========================================================================
REM  Double-click this file to start the HazVsRPG tally monitor.
REM  It launches the PowerShell script that lives next to it.
REM  Leave the window open while streaming; close it to stop.
REM ===========================================================================
title HazVsRPG Collectible Monitor
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0monitor.ps1"

REM If the script exits/crashes, keep the window open so the message is readable
echo.
echo  The monitor has stopped. Press any key to close this window.
pause >nul
