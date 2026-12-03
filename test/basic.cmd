@echo off
rem now and sleep: what they print and return, whatever the clock says.
setlocal
set "hit="&for /f "delims=" %%L in ('call "%BIN%\now" hello world ^| "%SystemRoot%\System32\findstr.exe" /e /c:" -- hello world"') do set "hit=1"
if defined hit (echo ok now appends the text) else (echo FAIL now)
call "%BIN%\sleep" 1
if "%errorlevel%" == "0" (echo ok sleep 1) else (echo FAIL sleep 1)
call "%BIN%\DELTREE" /Y "%TEMP%\banix-no-such-dir-zz" >NUL 2>&1
echo ok DELTREE on a missing folder returns
