echo off
set LOCALHOST=%COMPUTERNAME%
set KILL_CMD="C:\PROGRA~1\ANSYSI~1\ANSYSS~1\v261\fluent/ntbin/win64/winkill.exe"

start "tell.exe" /B "C:\PROGRA~1\ANSYSI~1\ANSYSS~1\v261\fluent\ntbin\win64\tell.exe" DESKTOP-4K6NPET 60950 CLEANUP_EXITING
timeout /t 1
"C:\PROGRA~1\ANSYSI~1\ANSYSS~1\v261\fluent\ntbin\win64\kill.exe" tell.exe
if /i "%LOCALHOST%"=="DESKTOP-4K6NPET" (%KILL_CMD% 22640) 
if /i "%LOCALHOST%"=="DESKTOP-4K6NPET" (%KILL_CMD% 21856) 
if /i "%LOCALHOST%"=="DESKTOP-4K6NPET" (%KILL_CMD% 20384) 
if /i "%LOCALHOST%"=="DESKTOP-4K6NPET" (%KILL_CMD% 5372) 
if /i "%LOCALHOST%"=="DESKTOP-4K6NPET" (%KILL_CMD% 22900) 
if /i "%LOCALHOST%"=="DESKTOP-4K6NPET" (%KILL_CMD% 14328)
del "C:\Proyectos\TFG_Simulador\ansys\cleanup-fluent-DESKTOP-4K6NPET-22900.bat"
