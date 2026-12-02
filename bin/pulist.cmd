@rem pulist(): N in env:ERRORLEVEL
@rem   listProcessesWithOwnersLikeResourceKitPulist()
:pulist
  @if "%~1" == "/?" (@goto pulist.help)
  @if NOT "%~1" == "" (@goto pulist.help)
@call "%~dp0..\..\.balib\acct\ps.cmd" :.ps.list
  @if "%.ps.n%" == "0" (@echo(Error: tasklist.exe is not available.>&2&@call "%~dp0..\..\.balib\acct\ps.cmd" :.ps.clean&@set "ERRORLEVEL=1"&@goto .std.err.out)
@set ".pu.sp=                         "
@echo(Process           PID  User
@for /l %%I in (1,1,%.ps.n%) do @call :pulist.row %%I
@call "%~dp0..\..\.balib\acct\ps.cmd" :.ps.clean&@set ".pu.sp="&@set ".pu.a="&@set ".pu.b="&@set ".pu.u="
@set "ERRORLEVEL=0"&@goto .std.err.out
  :pulist.help
@echo(Usage: pulist [\\computer]
@echo(       Lists running processes with their PID and owning user.
@echo(       Remote computers are not supported by this implementation.
@set "ERRORLEVEL=0"&@goto .std.err.out
  :pulist.row
@call set ".pu.a=%%.ps.name[%~1]%%%.pu.sp%"
@call set ".pu.b=%%.ps.pid[%~1]%%%.pu.sp%"
@call set ".pu.u=%%.ps.user[%~1]%%"
@set ".pu.x=%.pu.a:~0,17%"
  @if NOT "%.pu.a:~17,1%" == " " (@for /f "tokens=1* delims=|" %%A in ("%.pu.a: =|%") do @set ".pu.x=%.pu.a%")
@set ".pu.x=%.pu.x%                    "
@call :pulist.cut
@set ".pu.y=%.pu.b:~0,5%"
  @if NOT "%.pu.b:~4,1%" == " " (@set ".pu.y=%.pu.b:~0,6%")
@for /f "delims=" %%L in ("%.pu.x% %.pu.y%%.pu.u%") do @echo(%%L
@goto :eof
  :pulist.cut
  @if "%.pu.x:~-1%" == " " (@if NOT "%.pu.x:~17%" == "" (@set ".pu.x=%.pu.x:~0,-1%"&@goto pulist.cut))
@goto :eof

@rem std.errOut(): N in env:ERRORLEVEL
@rem   returnFrozenErrorLevel()
:.std.err.out
  @set "ERRORLEVEL="&@call "%WinDir%\System32\cmd.exe" /D /K @exit /B %ERRORLEVEL%
