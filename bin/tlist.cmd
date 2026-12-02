@rem tlist([pid|pattern]): N in env:ERRORLEVEL
@rem   listTasksWithWindowTitlesLikeDebuggingToolsTlist(filter)
:tlist
  @if "%~1" == "/?" (@goto tlist.help)
  @if /i "%~1" == "-t" (@echo(Error: the process tree ^(-t^) is not supported.>&2&@set "ERRORLEVEL=1"&@goto .std.err.out)
@set ".tl.f="
  @if NOT "%~1" == "" (@set ".tl.f=%~1")
  @if NOT defined .tl.f (@goto tlist.all)
@set ".tl.z=#%.tl.f%"
@for %%C in (0 1 2 3 4 5 6 7 8 9) do @call set ".tl.z=%%.tl.z:%%C=%%"
  @if "%.tl.z%" == "#" (@call "%~dp0..\..\.balib\acct\ps.cmd" :.ps.list "PID eq %.tl.f%") else (@call "%~dp0..\..\.balib\acct\ps.cmd" :.ps.list "IMAGENAME eq %.tl.f%")
@goto tlist.out
  :tlist.all
@call "%~dp0..\..\.balib\acct\ps.cmd" :.ps.list
  :tlist.out
@set ".tl.sp=                         "
@for /l %%I in (1,1,%.ps.n%) do @call :tlist.row %%I
@set ".tl.rc=0"
  @if "%.ps.n%" == "0" (@set ".tl.rc=1")
@call "%~dp0..\..\.balib\acct\ps.cmd" :.ps.clean
@set "ERRORLEVEL=%.tl.rc%"&@for /f "delims==" %%V in ('@set .tl. 2^>NUL') do @set "%%V="
@goto .std.err.out
  :tlist.help
@echo(Usage: tlist [pid ^| pattern]
@echo(       Lists processes as "PID name [window title]".
@echo(       pid      lists only that process
@echo(       pattern  lists processes whose image name matches (wildcard * allowed)
@set "ERRORLEVEL=0"&@goto .std.err.out
  :tlist.row
@call set ".tl.p=    %%.ps.pid[%~1]%%"
  @if NOT "%.tl.p:~8%" == "" (@set ".tl.p=%.tl.p:~4%") else (@set ".tl.p=%.tl.p:~-4%")
@call set ".tl.a=%%.ps.name[%~1]%%"
@call set ".tl.t=%%.ps.title[%~1]%%"
  @if defined .tl.t (@set ".tl.a=%.tl.a%%.tl.sp%")
  @if defined .tl.t (@for /f "delims=" %%L in ("%.tl.p% %.tl.a:~0,17% %.tl.t%") do @echo(%%L)
  @if NOT defined .tl.t (@for /f "delims=" %%L in ("%.tl.p% %.tl.a%") do @echo(%%L)
@goto :eof

@rem std.errOut(): N in env:ERRORLEVEL
@rem   returnFrozenErrorLevel()
:.std.err.out
  @set "ERRORLEVEL="&@call "%WinDir%\System32\cmd.exe" /D /K @exit /B %ERRORLEVEL%
