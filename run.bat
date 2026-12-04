@echo off
setlocal EnableExtensions
chcp 65001 >nul
title Course Selection System - Lab 1
cd /d "%~dp0"

echo ============================================================
echo   Course Selection System - Web Application Lab 1
echo   JDK 17 / Tomcat 10.1.62 / MySQL / Jakarta Servlet 6.0
echo ============================================================
echo.

rem ---------- 1. JDK ----------
if exist "%~dp0tools\jdk-17\bin\java.exe" set "JAVA_HOME=%~dp0tools\jdk-17"
if not exist "%~dp0tools\jdk-17\bin\java.exe" if exist "C:\Program Files\Java\jdk-21\bin\java.exe" set "JAVA_HOME=C:\Program Files\Java\jdk-21"
if not exist "%JAVA_HOME%\bin\java.exe" set "JAVA_HOME=C:\Program Files\Java\jdk-21"
if not exist "%JAVA_HOME%\bin\java.exe" (
    echo [ERROR] JDK 17 or newer not found. Set JAVA_HOME to a JDK 17+ installation.
    pause
    exit /b 1
)
set "PATH=%JAVA_HOME%\bin;%PATH%"
echo [INFO] JAVA_HOME=%JAVA_HOME%

rem ---------- 2. Maven ----------
set "MVN=%~dp0tools\apache-maven-3.9.11\bin\mvn.cmd"
if not exist "%MVN%" (
    set "MVN=mvn.cmd"
)
where mvn >nul 2>&1
if not exist "%~dp0tools\apache-maven-3.9.11\bin\mvn.cmd" if errorlevel 1 (
    echo [ERROR] Maven 3.9.x not found. Install Maven or keep the bundled tools\apache-maven-3.9.11.
    pause
    exit /b 1
)

rem ---------- 3. Build WAR ----------
echo [1/4] Building course-system.war ...
call "%MVN%" -o -q clean package
if errorlevel 1 (
    echo [INFO] Offline build failed. Retrying with network ...
    call "%MVN%" -q clean package
)
if errorlevel 1 (
    echo [ERROR] Maven build failed. Please check the output above.
    pause
    exit /b 1
)
if not exist "%~dp0target\course-system.war" (
    echo [ERROR] target\course-system.war was not generated.
    pause
    exit /b 1
)

rem ---------- 4. Port 8080 ----------
netstat -ano | findstr /C:":8080 " | findstr /C:"LISTENING" >nul
if not errorlevel 1 (
    echo [INFO] Port 8080 is already in use. Opening the application ...
    start "" "http://localhost:8080/course-system/index.html"
    pause
    exit /b 0
)

rem ---------- 5. MySQL service ----------
set "MYSQL_SERVER_HOME="
if defined MYSQL_HOME if exist "%MYSQL_HOME%\bin\mysqld.exe" set "MYSQL_SERVER_HOME=%MYSQL_HOME%"
if not defined MYSQL_SERVER_HOME if exist "C:\Program Files\MySQL\MySQL Server 9.2\bin\mysqld.exe" set "MYSQL_SERVER_HOME=C:\Program Files\MySQL\MySQL Server 9.2"
if not defined MYSQL_SERVER_HOME (
    for /d %%D in ("C:\Program Files\MySQL\MySQL Server *") do (
        if exist "%%~fD\bin\mysqld.exe" set "MYSQL_SERVER_HOME=%%~fD"
    )
)
if not defined MYSQL_SERVER_HOME (
    echo [ERROR] MySQL server not found. Install MySQL 8.0+ or set MYSQL_HOME.
    echo         See db\README.md for database setup.
    pause
    exit /b 1
)
set "MYSQLD=%MYSQL_SERVER_HOME%\bin\mysqld.exe"
set "MYSQL=%MYSQL_SERVER_HOME%\bin\mysql.exe"
set "MYSQLADMIN=%MYSQL_SERVER_HOME%\bin\mysqladmin.exe"
set "MYSQL_BASE=%~dp0.mysql"
set "MYSQL_DATA=%MYSQL_BASE%\data"
set "MYSQL_LOG=%MYSQL_BASE%\mysql-error.log"
set "STARTED_MYSQL=0"

netstat -ano | findstr /C:":3307 " | findstr /C:"LISTENING" >nul
if not errorlevel 1 (
    echo [INFO] MySQL is already listening on port 3307.
    goto :mysql_ready
)

echo [2/4] Starting project MySQL on 127.0.0.1:3307 ...
if not exist "%MYSQL_BASE%" mkdir "%MYSQL_BASE%"
if not exist "%MYSQL_DATA%\mysql" (
    echo [INFO] Initializing MySQL data directory ...
    "%MYSQLD%" --initialize-insecure --basedir="%MYSQL_SERVER_HOME%" --datadir="%MYSQL_DATA%" --console > "%MYSQL_LOG%" 2>&1
    if errorlevel 1 (
        echo [ERROR] MySQL initialization failed. See %MYSQL_LOG%
        pause
        exit /b 1
    )
)
start "CourseSystemMySQL" /min "%MYSQLD%" --basedir="%MYSQL_SERVER_HOME%" --datadir="%MYSQL_DATA%" --port=3307 --bind-address=127.0.0.1 --mysqlx=0 --log-error="%MYSQL_LOG%"
set "STARTED_MYSQL=1"

set /a MYSQL_TRIES=0
:wait_mysql
"%MYSQLADMIN%" --protocol=TCP --host=127.0.0.1 --port=3307 --user=root ping >nul 2>&1
if not errorlevel 1 goto :mysql_ready
set /a MYSQL_TRIES+=1
if %MYSQL_TRIES% GEQ 30 (
    echo [ERROR] MySQL did not start within 30 seconds. See %MYSQL_LOG%
    pause
    exit /b 1
)
timeout /t 1 /nobreak >nul
goto :wait_mysql

:mysql_ready
echo [3/4] Initializing course_system database ...
"%MYSQL%" --protocol=TCP --host=127.0.0.1 --port=3307 --user=root --default-character-set=utf8mb4 < "%~dp0db\init.sql" > "%MYSQL_LOG%.init" 2>&1
if errorlevel 1 (
    echo [ERROR] Database initialization failed. See %MYSQL_LOG%.init
    echo         If the existing MySQL on port 3307 uses another root password,
    echo         initialize the database manually according to db\README.md.
    if "%STARTED_MYSQL%"=="1" "%MYSQLADMIN%" --protocol=TCP --host=127.0.0.1 --port=3307 --user=root shutdown >nul 2>&1
    pause
    exit /b 1
)

rem ---------- 6. Deploy to Tomcat 10.1.62 ----------
set "TOMCAT_HOME=%~dp0tools\apache-tomcat-10.1.62"
if not exist "%TOMCAT_HOME%\bin\catalina.bat" set "TOMCAT_HOME=%CATALINA_HOME%"
if not exist "%TOMCAT_HOME%\bin\catalina.bat" (
    echo [ERROR] Tomcat 10.1.62 not found. Install it or set CATALINA_HOME.
    pause
    exit /b 1
)
if not exist "%TOMCAT_HOME%\lib\servlet-api.jar" (
    echo [ERROR] Tomcat 10.x with Jakarta Servlet 6.0 is required. Current Tomcat is not 10.x.
    pause
    exit /b 1
)
findstr /C:"Apache Tomcat Version 10.1" "%TOMCAT_HOME%\RELEASE-NOTES" >nul 2>&1
if errorlevel 1 (
    echo [ERROR] Tomcat 10.1.x is required. Current CATALINA_HOME is not 10.1.
    pause
    exit /b 1
)

set "CATALINA_HOME=%TOMCAT_HOME%"
set "CATALINA_BASE=%~dp0.tomcat"
if not exist "%CATALINA_BASE%" mkdir "%CATALINA_BASE%"
if not exist "%CATALINA_BASE%\conf\server.xml" (
    echo [INFO] Initializing local Tomcat configuration ...
    xcopy "%CATALINA_HOME%\conf\*" "%CATALINA_BASE%\conf\" /E /I /Q /Y >nul
)
if exist "%CATALINA_BASE%\conf\Catalina" rmdir /s /q "%CATALINA_BASE%\conf\Catalina"
for %%D in (logs temp webapps work) do (
    if not exist "%CATALINA_BASE%\%%D" mkdir "%CATALINA_BASE%\%%D"
)

if exist "%CATALINA_BASE%\webapps\course-system" rmdir /s /q "%CATALINA_BASE%\webapps\course-system"
if exist "%CATALINA_BASE%\webapps\course-system.war" del /q "%CATALINA_BASE%\webapps\course-system.war"
copy /y "%~dp0target\course-system.war" "%CATALINA_BASE%\webapps\course-system.war" >nul

set "COURSE_DB_URL=jdbc:mysql://127.0.0.1:3307/course_system?useUnicode=true&characterEncoding=UTF-8&useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=Asia/Shanghai"
set "COURSE_DB_USER=course_app"
set "COURSE_DB_PASSWORD=CourseApp2026"
set "CATALINA_OPTS=-Dfile.encoding=UTF-8 %CATALINA_OPTS%"

echo.
echo   URL:      http://localhost:8080/course-system/index.html
echo   Student:  20260001 / demo123  (also 20260002 / demo456)
echo   Database: MySQL 127.0.0.1:3307 / course_system
echo   Close this window or press Ctrl+C to stop Tomcat.
echo.
if not defined COURSESYS_NO_BROWSER (
    start "" cmd /c "timeout /t 8 /nobreak >nul & explorer http://localhost:8080/course-system/index.html"
)

echo [4/4] Starting Tomcat 10.1.62 ...
call "%CATALINA_HOME%\bin\catalina.bat" run

echo.
echo Tomcat stopped.
if "%STARTED_MYSQL%"=="1" (
    echo Stopping project MySQL ...
    "%MYSQLADMIN%" --protocol=TCP --host=127.0.0.1 --port=3307 --user=root shutdown >nul 2>&1
)
pause
exit /b 0
