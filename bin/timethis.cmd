@rem timethis(command...): N in env:ERRORLEVEL
@rem   measureCommandLikeResourceKitTimethis(commandLine)
:timethis
  @if "%~1" == "/?" (@goto timethis.help)
  @if "%~1" == "" (@goto timethis.help)
@call "%~dp0..\..\.balib\dt\dt.cmd" :.dt.now
@set ".tt.n0=%.dt.n%"&@set ".tt.s0=%.dt.s%"&@set ".tt.c0=%.dt.cs%"&@set ".tt.h0=%.dt.hms%"
@call "%~dp0..\..\.balib\dt\dt.cmd" :.dt.ctime %.tt.n0% %.tt.h0%
@set ".tt.start=%.dt.ctime%"
@echo(
@for /f "delims=" %%C in ("%*") do @echo(TimeThis :  Command Line :  %%C
@echo(TimeThis :    Start Time :  %.tt.start%
@echo(
  @if "%~2" == "" (@%~1) else (@%*)
@call :tt.rc
@call "%~dp0..\..\.balib\dt\dt.cmd" :.dt.now
@call "%~dp0..\..\.balib\dt\dt.cmd" :.dt.ctime %.dt.n% %.dt.hms%
@set /a ".tt.d=((%.dt.n%-%.tt.n0%)*86400+%.dt.s%-%.tt.s0%)*100+%.dt.cs%-%.tt.c0%"
@set /a ".tt.h=%.tt.d%/360000"&@set /a ".tt.m=%.tt.d%/6000%%60"&@set /a ".tt.s=%.tt.d%/100%%60"&@set /a ".tt.c=%.tt.d%%%100"
@set ".tt.h=0%.tt.h%"&@set ".tt.m=0%.tt.m%"&@set ".tt.s=0%.tt.s%"&@set ".tt.c=0%.tt.c%"
@echo(
@for /f "delims=" %%C in ("%*") do @echo(TimeThis :  Command Line :  %%C
@echo(TimeThis :    Start Time :  %.tt.start%
@echo(TimeThis :      End Time :  %.dt.ctime%
@echo(TimeThis :  Elapsed Time :  %.tt.h:~-2%:%.tt.m:~-2%:%.tt.s:~-2%.%.tt.c:~-2%0
@for /f "delims==" %%V in ('@set .dt. 2^>NUL') do @set "%%V="
@set "ERRORLEVEL=%.tt.rc%"&@for /f "delims==" %%V in ('@set .tt. 2^>NUL') do @set "%%V="
@goto .std.err.out
  :timethis.help
@echo(Usage : TIMETHIS "command"
@echo(
@echo(    TimeThis runs the command and prints its start, end and elapsed time.
@echo(    The command runs in the current cmd, so built-ins and batch files work.
@set "ERRORLEVEL=0"&@goto .std.err.out

@rem tt.rc(): N in env:.tt.rc
@rem   rememberExitCodeOfCommand()
:tt.rc
@set ".tt.rc=%ERRORLEVEL%"
@goto :eof

@rem std.errOut(): N in env:ERRORLEVEL
@rem   returnFrozenErrorLevel()
:.std.err.out
  @set "ERRORLEVEL="&@call "%WinDir%\System32\cmd.exe" /D /K @exit /B %ERRORLEVEL%
