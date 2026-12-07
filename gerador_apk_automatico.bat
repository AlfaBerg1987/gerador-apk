@echo off
setlocal enabledelayedexpansion
title [SISTEMA] CONSTRUTOR DE APK v2.5 // DETECCAO INTELIGENTE
color 0A

:: Maximiza a janela do terminal automaticamente e aguarda estabilizar
powershell -Command "$wshell = New-Object -ComObject wscript.shell; $wshell.SendKeys('%% x')" >nul 2>&1
powershell -Command "Start-Sleep -Milliseconds 400"

:: Detecta a versao exata do Windows
for /f "usebackq delims=" %%V in (`powershell -Command "(Get-CimInstance Win32_OperatingSystem).Caption -replace 'Microsoft ', ''"`) do set WIN_VER=%%V

:: ==================================================
:: CONFIGURACOES FIXAS (PREENCHA UMA UNICA VEZ AQUI)
:: ==================================================
set AUTOR_NOME=
set AUTOR_EMAIL=
set AUTOR_SITE=
set PREFIXO_ID=
:: ==================================================

cls
echo.
echo     ___    ____  __ __    __  ______   __ __ __________ 
echo    /   ^|  / __ \/ //_/   /  ^|/  /   ^| / //_// ____/ __ \
echo   / /^| ^| / /_/ / ,^<     / /^|_/ / /^| ^|/ ,^<  / __/ / /_/ /
echo  / ___ ^|/ ____/ /^| ^|   / /  / / ___ / /^| ^|/ /___/ _, _/ 
echo /_/  ^|_/_/   /_/ ^|_^|  /_/  /_/_/  ^|_/_/ ^|_/_____/_/ ^|_^|  
echo.
echo  [ESTADO: CONECTADO]  [AMBIENTE: CORDOVA ANDROID]  [DATA: %DATE%]
echo  [SESSAO: %USERNAME%@%COMPUTERNAME%]  [SISTEMA: %WIN_VER%]
echo ============================================================================
echo.

:: ==================================================
:: DETECCAO AUTOMATICA DA PASTA DOS ARQUIVOS
:: ==================================================
set PASTA_ORIGEM=
if exist "index.html" (
    set PASTA_ORIGEM=..
    echo [LOCALIZACAO] Arquivos detectados na PASTA ATUAL.
) else if exist "meus_arquivos\index.html" (
    set PASTA_ORIGEM=..\meus_arquivos
    echo [LOCALIZACAO] Arquivos detectados na subpasta "meus_arquivos".
) else (
    color 0C
    echo [ALERTA CRITICO] Arquivo "index.html" nao encontrado!
    echo [ACAO NECESSARIA] Coloque este BAT junto com o "index.html" ou ao lado da pasta "meus_arquivos".
    echo [VERIFICACAO] Verifique se a pasta 'meus_arquivos existe e o index.html'
    echo.
    pause
    exit
)
echo ----------------------------------------------------------------------------
echo.

:: ==================================================
:: VERIFICACAO DE ASSINATURA DO AUTOR
:: ==================================================
set MODO_PADRAO=0
if "%AUTOR_NOME%"=="" set MODO_PADRAO=1
if "%AUTOR_EMAIL%"=="" set MODO_PADRAO=1
if "%AUTOR_SITE%"=="" set MODO_PADRAO=1
if "%PREFIXO_ID%"=="" set MODO_PADRAO=1

if "%MODO_PADRAO%"=="1" (
    color 0E
    echo [ALERTA DE SISTEMA] Configuracoes em MODO PADRAO ou incompletas!
    echo [ACAO REQUERIDA] Preencha todos os campos obrigatorios abaixo:
    echo.

    :PEDE_NOME
    set /p AUTOR_NOME=">> Digite o Nome do Criador/Empresa: "
    if "!AUTOR_NOME!"=="" goto PEDE_NOME

    :PEDE_EMAIL
    set /p AUTOR_EMAIL=">> Digite o seu E-mail: "
    if "!AUTOR_EMAIL!"=="" goto PEDE_EMAIL

    set /p AUTOR_SITE=">> Digite seu Site (Ex: https://www.seusite.com ou Enter para pular): "
    if "!AUTOR_SITE!"=="" set AUTOR_SITE=https://apache.org


    :PEDE_PREFIXO
    set /p PREFIXO_ID=">> Digite o Prefixo do Pacote (ex: com.seunome): "
    if "!PREFIXO_ID!"=="" goto PEDE_PREFIXO

    echo.
    set /p SALVAR_DADOS=">> Deseja salvar esses dados no BAT para proximas compilacoes futuras? (Y/N): "
    
    if /i "!SALVAR_DADOS!"=="Y" (
        powershell -Command "$c = Get-Content '%~f0'; $c = $c -replace '^set AUTOR_NOME=.*', ('set AUTOR_NOME=' + $env:AUTOR_NOME); $c = $c -replace '^set AUTOR_EMAIL=.*', ('set AUTOR_EMAIL=' + $env:AUTOR_EMAIL); $c = $c -replace '^set AUTOR_SITE=.*', ('set AUTOR_SITE=' + $env:AUTOR_SITE); $c = $c -replace '^set PREFIXO_ID=.*', ('set PREFIXO_ID=' + $env:PREFIXO_ID); Set-Content -Path '%~f0' -Value $c -Encoding Default"
        echo [OK] Dados gravados permanentemente no arquivo BAT!
    ) else (
        echo [OK] Dados registrados apenas para esta sessao!
    )

    color 0A
    echo ----------------------------------------------------------------------------
) else (
    echo [ASSINATURA VERIFICADA] Dados assinados por: !AUTOR_NOME! ^(!AUTOR_EMAIL!^)
    echo [STATUS] Continuando protocolo...
    echo ----------------------------------------------------------------------------
)
echo.

:: Pergunta o nome (obrigatorio) e a descricao (opcional)
:PEDE_APP
set /p NOME_APP=">> DIGITE O NOME DO APLICATIVO (sem espacos): "
if "%NOME_APP%"=="" goto PEDE_APP

set DESC_APP=
set /p DESC_APP=">> DIGITE UMA BREVE DESCRICAO DO APLICATIVO (ou Enter para pular): "
if "%DESC_APP%"=="" set DESC_APP=Aplicativo desenvolvido com Apache Cordova.

:: Gera o ID do pacote em letras minusculas
for /f "usebackq delims=" %%I in (`powershell -Command "'%PREFIXO_ID%.%NOME_APP%'.ToLower()"`) do set ID_APP=%%I

echo.
echo [INICIANDO PROTOCOLO DE COMPILACAO AS %TIME:~0,8%]
echo [ALVO: %NOME_APP% ^| PACOTE: %ID_APP%]
echo ----------------------------------------------------------------------------
timeout /t 1 >nul

echo [1/6] [##..........] Criando estrutura base do projeto...
call cordova create "%NOME_APP%" "%ID_APP%" "%NOME_APP%" >nul

cd "%NOME_APP%"

echo [2/6] [####........] Injetando modulos da plataforma Android...
call cordova platform add android >nul

echo [3/6] [######......] Gravando assinatura e descricao no config.xml...
powershell -Command "[xml]$xml = Get-Content config.xml; $xml.widget.description = '%DESC_APP%'; $xml.widget.author.email = '%AUTOR_EMAIL%'; $xml.widget.author.href = '%AUTOR_SITE%'; $xml.widget.author.'#text' = '%AUTOR_NOME%'; $xml.Save((Resolve-Path config.xml))"

echo [4/6] [########....] Limpando pasta www e transferindo arquivos...
rmdir /s /q www
mkdir www
:: Copia da origem detectada automaticamente, ignorando arquivos BAT, APKs e a propria pasta do projeto
robocopy "%PASTA_ORIGEM%" "www" /E /XF *.bat *.apk /XD "%NOME_APP%" >nul

:: Configura o icone se existir
if exist "www\icon.png" (
    echo [5/6] [##########..] Extraindo icon.png para /res e vinculando XML...
    if not exist "res" mkdir res
    move /Y "www\icon.png" "res\icon.png" >nul
    powershell -Command "[xml]$xml = Get-Content config.xml; $plat = $xml.widget.platform | Where-Object { $_.name -eq 'android' }; if (-not $plat) { $plat = $xml.CreateElement('platform', $xml.widget.NamespaceURI); $plat.SetAttribute('name', 'android'); $xml.widget.AppendChild($plat) | Out-Null }; $icon = $xml.CreateElement('icon', $xml.widget.NamespaceURI); $icon.SetAttribute('src', 'res/icon.png'); $plat.AppendChild($icon) | Out-Null; $xml.Save((Resolve-Path config.xml))"
) else (
    echo [5/6] [##########..] Nenhum icon.png encontrado. Mantendo icone padrao...
)

echo [6/6] [############] Compilando arquivo APK (aguarde a conclusao)...
echo.
call cordova build android

echo.
echo ============================================================================
if exist "platforms\android\app\build\outputs\apk\debug\app-debug.apk" (
    copy /Y "platforms\android\app\build\outputs\apk\debug\app-debug.apk" "..\%NOME_APP%.apk" >nul
    
    :: Calcula o tamanho exato em MB via PowerShell
    for /f "usebackq delims=" %%S in (`powershell -Command "[math]::Round((Get-Item '..\%NOME_APP%.apk').Length / 1MB, 2)"`) do set TAMANHO_MB=%%S

    echo [COMPILACAO CONCLUIDA COM SUCESSO AS %TIME:~0,8%]
    echo [ARQUIVO GERADO] %NOME_APP%.apk
    echo [TAMANHO FINAL]  !TAMANHO_MB! MB
    powershell -Command "[console]::beep(800,200); [console]::beep(1200,300)"
) else (
    color 0C
    echo [FALHA NA COMPILACAO] O processo foi interrompido devido a um erro.
    powershell -Command "[console]::beep(300,500)"
)
echo ============================================================================
echo.
pause
