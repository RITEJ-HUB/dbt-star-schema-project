@echo off
cd /d "%~dp0"

echo ==========================================
echo    SUPERSTORE - DBT PIPELINE WITH GATE
echo ==========================================

echo.
echo [1/3] dbt build (seed + models + snapshot + tests)...
dbt build
if errorlevel 1 (
    echo.
    echo GATE FAILED: dbt build or tests failed. Docs and AI helper NOT run.
    pause
    exit /b 1
)

echo.
echo [2/3] dbt docs generate (verified manifest.json)...
dbt docs generate
if errorlevel 1 (
    echo.
    echo ERROR: docs generation failed.
    pause
    exit /b 1
)

echo.
echo [3/3] AI documentation helper (manifest only)...
python ai_helper\ai_doc_helper.py --mode template --out docs\ai_generated
if errorlevel 1 (
    echo.
    echo ERROR: AI helper failed.
    pause
    exit /b 1
)

echo.
echo SUCCESS: gate passed, docs and AI descriptions generated.
pause
