@echo off
setlocal EnableExtensions DisableDelayedExpansion
pushd "%~dp0" || exit /b 2
set "OUT=Windows-run-%RANDOM%-%RANDOM%"
if exist "%OUT%" goto :occupied
mkdir "%OUT%" || goto :occupied
echo Heliograph x64 verification
echo Results will be written in %OUT%
echo Leave both automatic tests running until they close.
echo.
bin\helio.exe run tests/checks.txt --allow functions > "%OUT%\geometry.txt" 2>&1
if errorlevel 1 goto :fail
type "%OUT%\geometry.txt"
bin\helio.exe run core/extremes.txt --allow functions > "%OUT%\extremes.txt" 2>&1
if errorlevel 1 goto :fail
type "%OUT%\extremes.txt"
> "%OUT%\display.txt" 2>&1 Heliograph.exe --self-test
if errorlevel 1 goto :fail
type "%OUT%\display.txt"
echo Running six scenes
> "%OUT%\run.log" 2>&1 Heliograph.exe --benchmark
if errorlevel 1 goto :fail
echo Running six image sizes
>> "%OUT%\run.log" 2>&1 Heliograph.exe --resolutions
if errorlevel 1 goto :fail
bin\helio.exe run tailorbird/check-log.txt "%OUT%\run.log" tests/reference.tsv tests/resolution.tsv =desktop > "%OUT%\verification.txt" 2>&1
if errorlevel 1 goto :fail
type "%OUT%\verification.txt"
bin\helio.exe run shared/profile.txt "%OUT%\run.log" =desktop --output "%OUT%\timing.csv"
if errorlevel 1 goto :fail
if not exist "%OUT%\timing.csv" goto :fail
echo PASS  See %OUT%\timing.csv
popd
exit /b 0
:fail
echo FAILED or interrupted. Inspect the files in %OUT%
popd
exit /b 1
:occupied
echo Could not create a new result directory. Extract the package to a writable folder.
popd
exit /b 2
