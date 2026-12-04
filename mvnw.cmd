@echo off
setlocal
set "BASE=%~dp0"
if exist "%BASE%tools\jdk-17\bin\java.exe" set "JAVA_HOME=%BASE%tools\jdk-17"
if not exist "%BASE%tools\jdk-17\bin\java.exe" if exist "C:\Program Files\Java\jdk-21\bin\java.exe" set "JAVA_HOME=C:\Program Files\Java\jdk-21"
if exist "%BASE%tools\apache-maven-3.9.11\bin\mvn.cmd" (
    call "%BASE%tools\apache-maven-3.9.11\bin\mvn.cmd" %*
    exit /b %ERRORLEVEL%
)
where mvn >nul 2>&1
if errorlevel 1 (
    echo [ERROR] Maven 3.9.x not found. Install Maven or keep the bundled tools\apache-maven-3.9.11.
    exit /b 1
)
call mvn %*
exit /b %ERRORLEVEL%
