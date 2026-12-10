echo off
set LOCALHOST=%COMPUTERNAME%
set KILL_CMD="C:\PROGRA~1\ANSYSI~1\ANSYSS~1\v261\fluent/ntbin/win64/winkill.exe"

start "tell.exe" /B "C:\PROGRA~1\ANSYSI~1\ANSYSS~1\v261\fluent\ntbin\win64\tell.exe" DESKTOP-4K6NPET 52084 CLEANUP_EXITING
timeout /t 1
"C:\PROGRA~1\ANSYSI~1\ANSYSS~1\v261\fluent\ntbin\win64\kill.exe" tell.exe
if /i "%LOCALHOST%"=="DESKTOP-4K6NPET" (%KILL_CMD% 15320) 
if /i "%LOCALHOST%"=="DESKTOP-4K6NPET" (%KILL_CMD% 1968) 
if /i "%LOCALHOST%"=="DESKTOP-4K6NPET" (%KILL_CMD% 16768) 
if /i "%LOCALHOST%"=="DESKTOP-4K6NPET" (%KILL_CMD% 8232) 
if /i "%LOCALHOST%"=="DESKTOP-4K6NPET" (%KILL_CMD% 7328) 
if /i "%LOCALHOST%"=="DESKTOP-4K6NPET" (%KILL_CMD% 2996)
del "C:\Proyectos\TFG_Simulador\ansys\cleanup-fluent-DESKTOP-4K6NPET-7328.bat"
