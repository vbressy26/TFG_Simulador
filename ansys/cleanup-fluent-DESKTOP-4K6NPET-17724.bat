echo off
set LOCALHOST=%COMPUTERNAME%
set KILL_CMD="C:\PROGRA~1\ANSYSI~1\ANSYSS~1\v261\fluent/ntbin/win64/winkill.exe"

start "tell.exe" /B "C:\PROGRA~1\ANSYSI~1\ANSYSS~1\v261\fluent\ntbin\win64\tell.exe" DESKTOP-4K6NPET 62879 CLEANUP_EXITING
timeout /t 1
"C:\PROGRA~1\ANSYSI~1\ANSYSS~1\v261\fluent\ntbin\win64\kill.exe" tell.exe
if /i "%LOCALHOST%"=="DESKTOP-4K6NPET" (%KILL_CMD% 19440) 
if /i "%LOCALHOST%"=="DESKTOP-4K6NPET" (%KILL_CMD% 2636) 
if /i "%LOCALHOST%"=="DESKTOP-4K6NPET" (%KILL_CMD% 18132) 
if /i "%LOCALHOST%"=="DESKTOP-4K6NPET" (%KILL_CMD% 14876) 
if /i "%LOCALHOST%"=="DESKTOP-4K6NPET" (%KILL_CMD% 17724) 
if /i "%LOCALHOST%"=="DESKTOP-4K6NPET" (%KILL_CMD% 20356)
del "C:\Proyectos\TFG_Simulador\ansys\cleanup-fluent-DESKTOP-4K6NPET-17724.bat"
