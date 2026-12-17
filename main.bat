@echo off
setlocal EnableDelayedExpansion
chcp 65001 >nul 2>&1
title OPEN CODE
color 0B
set "BIN=%LOCALAPPDATA%\opencode\bin\opencode.exe"

if exist "%BIN%" goto menu
echo.
echo   OpenCode n'est pas installe. Installation automatique...
echo.
powershell -NoProfile -ExecutionPolicy Bypass -Command "$root=$env:LOCALAPPDATA+'\opencode'; $bin=$root+'\bin'; $tmp=$env:TEMP+'\oc_dl'; New-Item -ItemType Directory -Force -Path $bin,$tmp|Out-Null; $a=if($env:PROCESSOR_ARCHITECTURE -eq 'ARM64'){'arm64'}else{'x64'}; Invoke-WebRequest ('https://opencode.ai/update/api/latest/cli/opencode/opencode-windows-'+$a+'.zip') -OutFile ($tmp+'\oc.zip') -UseBasicParsing; Expand-Archive ($tmp+'\oc.zip') -DestinationPath ($tmp+'\x') -Force; Copy-Item (Get-ChildItem ($tmp+'\x') -Recurse -Filter opencode.exe|Select-Object -First 1).FullName ($bin+'\opencode.exe') -Force; $p=[Environment]::GetEnvironmentVariable('Path','User'); if($p -notlike ('*'+$bin+'*')){[Environment]::SetEnvironmentVariable('Path',$p+';'+$bin,'User')}"
if not exist "%BIN%" (
  echo   Echec de l'installation. Verifie ta connexion reseau.
  pause
  exit /b 1
)
set "PATH=%PATH%;%LOCALAPPDATA%\opencode\bin"
echo   Installation OK.
timeout /t 2 >nul

:menu
cls
set "n=0"
if exist "%CD%\.opencode\agents\*.md" for %%f in ("%CD%\.opencode\agents\*.md") do (
  set /a n+=1
  set "A[!n!]=%%~nf"
)
if exist "%USERPROFILE%\.config\opencode\agents\*.md" for %%f in ("%USERPROFILE%\.config\opencode\agents\*.md") do (
  set /a n+=1
  set "A[!n!]=%%~nf"
)
echo.
echo   ==================================================
echo    OPEN CODE - lanceur d'agents
echo   ==================================================
echo    Dossier : %CD%
echo.
echo    [1] Build     agent dev : lit, modifie, execute
echo    [2] Plan      explore et planifie, ne modifie rien
echo    [3] General   recherche et taches multi-etapes
echo    [4] Explore   lecture seule (code et web)
if !n! gtr 0 (
  echo.
  echo    Agents perso detectes :
  for /l %%i in (1,1,!n!) do echo      [c%%i] !A[%%i]!
  echo    [5] Creer un nouvel agent perso
)
echo.
echo    [6] Tache directe (une reponse, sans interface)
echo    [7] Changer de dossier
echo    [8] Se connecter a un fournisseur de modele
echo    [9] Voir la liste complete des agents
echo    [0] Quitter
echo.
set "c="
set /p "c=   Choix : "

if "%c%"=="1" call :launch build
if "%c%"=="2" call :launch plan
if "%c%"=="3" call :launch general
if "%c%"=="4" call :launch explore
if "%c%"=="5" goto nouvel_agent
if "%c%"=="6" goto tache
if "%c%"=="7" goto dossier
if "%c%"=="8" goto connexion
if "%c%"=="9" goto liste
if "%c%"=="0" exit /b 0

set "k=%c:c=%"
if defined A[%k%] call :launch "!A[%k%]!"
goto menu

:launch
cls
echo.
echo   Agent : %~1
echo   Dossier : %CD%
echo.
"%BIN%" --agent %~1 .
if errorlevel 1 (
  echo.
  echo   Option --agent refusee, relance sans agent...
  "%BIN%" .
)
echo.
pause
goto menu

:tache
cls
echo   Dossier : %CD%
set "p="
set /p "p=   Tache a executer : "
if not defined p goto menu
echo.
"%BIN%" run --agent build "%p%"
echo.
pause
goto menu

:dossier
cls
set "d="
set /p "d=   Chemin du dossier : "
if defined d cd /d "%d%" 2>nul
goto menu

:connexion
cls
echo   Choisis ton fournisseur, puis colle ta cle API.
echo.
"%BIN%" auth login
echo.
pause
goto menu

:liste
cls
"%BIN%" debug agents
echo.
pause
goto menu

:nouvel_agent
cls
set "nom="
set /p "nom=   Nom de l'agent (sans espaces) : "
if not defined nom goto menu
if not exist "%CD%\.opencode\agents" mkdir "%CD%\.opencode\agents"
notepad "%CD%\.opencode\agents\%nom%.md"
goto menu