@echo off
rem Baixa o Maven na primeira vez (em %USERPROFILE%\.m2\wrapper) e roda o comando pedido.
rem Assim nao e preciso instalar o Maven para rodar o projeto, so o Java 17 ou mais novo.
setlocal
set "MAVEN_VERSION=3.9.11"
if "%MVNW_REPOURL%"=="" set "MVNW_REPOURL=https://repo.maven.apache.org/maven2"
set "MAVEN_HOME=%USERPROFILE%\.m2\wrapper\apache-maven-%MAVEN_VERSION%"

if not exist "%MAVEN_HOME%\bin\mvn.cmd" (
  echo Baixando o Maven %MAVEN_VERSION%...
  powershell -NoProfile -ExecutionPolicy Bypass -Command "$ErrorActionPreference = 'Stop'; [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12; $dir = Join-Path $env:USERPROFILE '.m2\wrapper'; New-Item -ItemType Directory -Force -Path $dir | Out-Null; $zip = Join-Path $env:TEMP 'apache-maven-%MAVEN_VERSION%-bin.zip'; Invoke-WebRequest -UseBasicParsing -Uri '%MVNW_REPOURL%/org/apache/maven/apache-maven/%MAVEN_VERSION%/apache-maven-%MAVEN_VERSION%-bin.zip' -OutFile $zip; Expand-Archive -Force -Path $zip -DestinationPath $dir; Remove-Item $zip"
  if errorlevel 1 (
    echo Nao foi possivel baixar o Maven. Confira a sua conexao com a internet.
    exit /b 1
  )
)

call "%MAVEN_HOME%\bin\mvn.cmd" %*
