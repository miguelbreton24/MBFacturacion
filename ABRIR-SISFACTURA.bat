@echo off
title SisFactura Pro - Iniciando...
color 0A

echo.
echo  ╔══════════════════════════════════════╗
echo  ║       SisFactura Pro - Iniciando     ║
echo  ╚══════════════════════════════════════╝
echo.

:: Guardar la carpeta actual
set "APP_DIR=%~dp0"
set "PORT=8765"
set "URL=http://localhost:%PORT%"

:: ─── Verificar si el puerto ya está en uso ───
netstat -ano | findstr ":%PORT% " >nul 2>&1
if %errorlevel%==0 (
    echo  [OK] Servidor ya estaba corriendo...
    goto OPEN_BROWSER
)

:: ─── Intentar con Python 3 ───
python --version >nul 2>&1
if %errorlevel%==0 (
    echo  [OK] Usando Python para el servidor local...
    start "" /B python -m http.server %PORT% --directory "%APP_DIR%"
    goto WAIT_AND_OPEN
)

:: ─── Intentar con Python en ruta alternativa ───
py --version >nul 2>&1
if %errorlevel%==0 (
    echo  [OK] Usando Python (py) para el servidor local...
    start "" /B py -m http.server %PORT% --directory "%APP_DIR%"
    goto WAIT_AND_OPEN
)

:: ─── Intentar con Node.js ───
node --version >nul 2>&1
if %errorlevel%==0 (
    echo  [OK] Usando Node.js para el servidor local...
    start "" /B node -e "const h=require('http'),fs=require('fs'),p=require('path');h.createServer((q,r)=>{let f=p.join('%APP_DIR%'.replace(/\\/g,'/'),q.url==='/'?'index.html':q.url);try{const d=fs.readFileSync(f);const m={'html':'text/html','js':'application/javascript','json':'application/json','png':'image/png','css':'text/css'};r.writeHead(200,{'Content-Type':m[f.split('.').pop()]||'text/plain'});r.end(d)}catch(e){r.writeHead(404);r.end()}}).listen(%PORT%)"
    goto WAIT_AND_OPEN
)

:: ─── Ninguno disponible — Instalar Python ───
echo.
echo  ╔══════════════════════════════════════════════════════╗
echo  ║  NECESITAS INSTALAR PYTHON (gratis, 2 minutos)       ║
echo  ║                                                      ║
echo  ║  1. Abre: https://www.python.org/downloads/          ║
echo  ║  2. Descarga e instala Python (marcar "Add to PATH") ║
echo  ║  3. Vuelve a ejecutar este archivo                   ║
echo  ╚══════════════════════════════════════════════════════╝
echo.
echo  Abriendo pagina de descarga de Python...
start https://www.python.org/downloads/
pause
exit

:WAIT_AND_OPEN
echo  Esperando que el servidor inicie...
timeout /t 2 /nobreak >nul

:OPEN_BROWSER
echo  Abriendo SisFactura Pro...
echo.

:: ─── Intentar abrir en Chrome primero ───
set "CHROME=%ProgramFiles%\Google\Chrome\Application\chrome.exe"
set "CHROME86=%ProgramFiles(x86)%\Google\Chrome\Application\chrome.exe"
set "EDGE=%ProgramFiles(x86)%\Microsoft\Edge\Application\msedge.exe"
set "EDGE2=%ProgramFiles%\Microsoft\Edge\Application\msedge.exe"

if exist "%CHROME%" (
    echo  [OK] Abriendo en Google Chrome...
    start "" "%CHROME%" --app="%URL%" --window-size=1280,800
    goto DONE
)
if exist "%CHROME86%" (
    echo  [OK] Abriendo en Google Chrome...
    start "" "%CHROME86%" --app="%URL%" --window-size=1280,800
    goto DONE
)
if exist "%EDGE2%" (
    echo  [OK] Abriendo en Microsoft Edge...
    start "" "%EDGE2%" --app="%URL%" --window-size=1280,800
    goto DONE
)
if exist "%EDGE%" (
    echo  [OK] Abriendo en Microsoft Edge...
    start "" "%EDGE%" --app="%URL%" --window-size=1280,800
    goto DONE
)

:: Navegador por defecto como último recurso
echo  [OK] Abriendo en navegador por defecto...
start %URL%

:DONE
echo.
echo  ╔══════════════════════════════════════════════════════════╗
echo  ║  SisFactura Pro esta corriendo en: %URL%        ║
echo  ║                                                          ║
echo  ║  PARA INSTALAR COMO APP:                                 ║
echo  ║  Busca el icono (⊞) en la barra del navegador           ║
echo  ║  y haz clic en "Instalar"                                ║
echo  ║                                                          ║
echo  ║  Mantén esta ventana abierta mientras usas la app        ║
echo  ║  Ciérrala cuando termines.                               ║
echo  ╚══════════════════════════════════════════════════════════╝
echo.
pause
