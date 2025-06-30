@echo off

cls
:srcds
echo (%time%) srcds started.
start /wait srcds.exe -game garrysmod -console +map gm_flatgrass +maxplayers 32 +gamemode sandbox -port 27015 +sv_lan 0
echo (%time%) WARNING: srcds closed or crashed, restarting.
goto srcds