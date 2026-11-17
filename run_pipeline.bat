
@echo off
echo ==========================================
echo       SUPERSTORE - DBT PIPELINE
echo ==========================================

cd /d "C:\Users\1lnbc\Desktop\dbt-star-schema-project"

call "C:\Users\1lnbc\Desktop\dbt_env\Scripts\activate.bat"

echo.
echo [1/1] Construction du staging et tests...
dbt build --select stg_superstore+

if errorlevel 1 (
    echo.
    echo ERREUR : le pipeline a echoue.
    pause
    exit /b 1
)

echo.
echo SUCCES : pipeline termine.
pause
