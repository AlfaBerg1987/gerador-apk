@echo off
setlocal enabledelayedexpansion
title [SISTEMA] VERIFICADOR E CONFIGURADOR DE VARIAVEIS // JAVA ^& ANDROID
color 0A

:: Verifica se o script esta rodando como Administrador
net session >nul 2>&1
if %errorLevel% neq 0 (
    color 0C
    echo [ERRO DE PERMISSAO] Este script precisa ser executado como ADMINISTRADOR!
    echo Clique com o botao direito no arquivo e escolha "Executar como administrador".
    echo.
    pause
    exit
)

cls
echo ============================================================================
echo        VERIFICADOR E CONFIGURADOR DE AMBIENTE (JAVA ^& ANDROID)
echo ============================================================================
echo.

:: ============================================================================
:: 1. DIAGNOSTICO PREVIO DO SISTEMA
:: ============================================================================
echo [ANALISANDO] Verificando variaveis ja existentes no Windows...
echo.

:: Captura variaveis diretamente do Registro (Sistema ou Usuario)
for /f "usebackq delims=" %%J in (`powershell -NoProfile -Command "$j = [Environment]::GetEnvironmentVariable('JAVA_HOME','Machine'); if(-not $j){$j = [Environment]::GetEnvironmentVariable('JAVA_HOME','User')}; $j"`) do set "EXIST_JAVA=%%J"
for /f "usebackq delims=" %%A in (`powershell -NoProfile -Command "$a = [Environment]::GetEnvironmentVariable('ANDROID_HOME','Machine'); if(-not $a){$a = [Environment]::GetEnvironmentVariable('ANDROID_HOME','User')}; if(-not $a){$a = [Environment]::GetEnvironmentVariable('ANDROID_SDK_ROOT','Machine')}; $a"`) do set "EXIST_ANDROID=%%A"

:: Verifica se os caminhos ja estao no Path
for /f "usebackq delims=" %%P in (`powershell -NoProfile -Command "$p = [Environment]::GetEnvironmentVariable('Path','Machine') + ';' + [Environment]::GetEnvironmentVariable('Path','User'); if ($p -like '*platform-tools*' -and $p -like '*cmdline-tools*') { 'OK' } else { 'FALTA' }"`) do set "EXIST_PATH=%%P"

set PRECISAR_ALTERAR=0
if not defined EXIST_JAVA set PRECISAR_ALTERAR=1
if not defined EXIST_ANDROID set PRECISAR_ALTERAR=1
if "%EXIST_PATH%"=="FALTA" set PRECISAR_ALTERAR=1

:: Se tudo ja existir, avisa e encerra sem mexer em nada
if "%PRECISAR_ALTERAR%"=="0" (
    echo [STATUS: AMBIENTE JA CONFIGURADO!]
    echo ----------------------------------------------------------------------------
    echo  - JAVA_HOME:    !EXIST_JAVA!
    echo  - ANDROID_HOME: !EXIST_ANDROID!
    echo  - PATH:         Caminhos platform-tools e cmdline-tools ja cadastrados.
    echo ----------------------------------------------------------------------------
    echo.
    echo [AVISO] Todas as variaveis ja existem neste computador.
    echo         Nao e necessario escrever ou alterar nenhuma configuracao!
    echo.
    pause
    exit
)

echo [DIAGNOSTICO PARCIAL]
if defined EXIST_JAVA (echo  [+] JAVA_HOME encontrado:    !EXIST_JAVA!) else (echo  [-] JAVA_HOME:    AUSENTE)
if defined EXIST_ANDROID (echo  [+] ANDROID_HOME encontrado: !EXIST_ANDROID!) else (echo  [-] ANDROID_HOME: AUSENTE)
if "%EXIST_PATH%"=="OK" (echo  [+] PATH Android:            OK) else (echo  [-] PATH Android:            INCOMPLETO)
echo ----------------------------------------------------------------------------
echo.

:: ============================================================================
:: 2. CONFIGURA JAVA_HOME (APENAS SE NAO EXISTIR)
:: ============================================================================
if defined EXIST_JAVA (
    echo [1/3] JAVA_HOME ja existe. Pulando...
) else (
    echo [1/3] Procurando instalacao do Java JDK em todo o sistema...
    set "JAVA_PATH="
    
    :: Tenta detectar pelo comando javac instalado no sistema ou nas pastas padrao
    for /f "usebackq delims=" %%J in (`powershell -NoProfile -Command "$c = Get-Command javac.exe -ErrorAction SilentlyContinue; if($c){ (Get-Item $c.Source).Directory.Parent.FullName } else { $dirs = @('C:\Program Files\Java\jdk*', 'C:\Program Files\Eclipse Adoptium\jdk*', 'C:\Program Files\Microsoft\jdk*', 'C:\Program Files\Zulu\zulu*', 'C:\Program Files\Android\Android Studio\jbr'); foreach($d in $dirs){ $f = Get-ChildItem $d -Directory -ErrorAction SilentlyContinue | Select-Object -First 1; if($f){ $f.FullName; break } } }"`) do set "JAVA_PATH=%%J"

    if defined JAVA_PATH (
        echo       [OK] Java encontrado automaticamente em: !JAVA_PATH!
        setx JAVA_HOME "!JAVA_PATH!" /M >nul
    ) else (
        color 0E
        echo       [AVISO] Nenhuma pasta JDK encontrada automaticamente.
        set /p JAVA_PATH="      >> Cole aqui o caminho completo da pasta do seu JDK: "
        setx JAVA_HOME "!JAVA_PATH!" /M >nul
        color 0A
    )
)

:: ============================================================================
:: 3. CONFIGURA ANDROID_HOME (APENAS SE NAO EXISTIR)
:: ============================================================================
echo.
if defined EXIST_ANDROID (
    echo [2/3] ANDROID_HOME ja existe. Pulando...
) else (
    echo [2/3] Configurando ANDROID_HOME para o usuario "%USERNAME%"...
    set "ANDROID_PATH=%LOCALAPPDATA%\Android\Sdk"
    if exist "!ANDROID_PATH!" (
        echo       [OK] Android SDK encontrado em: !ANDROID_PATH!
    ) else (
        echo       [AVISO] Pasta padrao nao encontrada. Definindo caminho padrao mesmo assim.
    )
    setx ANDROID_HOME "!ANDROID_PATH!" /M >nul
)

:: ============================================================================
:: 4. ATUALIZA O PATH (APENAS OS ITENS QUE ESTIVEREM FALTANDO)
:: ============================================================================
echo.
echo [3/3] Verificando e atualizando a variavel PATH...
powershell -NoProfile -Command "$target = [EnvironmentVariableTarget]::Machine; $currentPath = [Environment]::GetEnvironmentVariable('Path', $target); $pathsToAdd = @('%%JAVA_HOME%%\bin', '%%ANDROID_HOME%%\platform-tools', '%%ANDROID_HOME%%\cmdline-tools\latest\bin'); $updated = $false; foreach ($p in $pathsToAdd) { if ($currentPath -notlike \"*$p*\") { $currentPath = $currentPath.TrimEnd(';') + ';' + $p; $updated = $true; Write-Host \"      [+] Adicionado: $p\" -ForegroundColor Green } else { Write-Host \"      [=] Ja existe:  $p\" -ForegroundColor Yellow } }; if ($updated) { [Environment]::SetEnvironmentVariable('Path', $currentPath, $target) }"

echo.
echo ============================================================================
echo [SUCESSO] Configuracao concluida sem sobrescrever seus dados antigos!
echo [IMPORTANTE] Feche qualquer terminal aberto e abra um novo para aplicar.
echo ============================================================================
echo.
pause