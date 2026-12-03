@rem sleep([-m] time): N in env:ERRORLEVEL
@rem   pauseLikeResourceKitSleep(seconds, milliseconds)
:sleep
@set ".argp.win=1"&@set ".argp.prog=sleep"&@set ".argp.code=1"
@set ".sl.ms="
@goto .argp.parse

@rem arg: /?
:arg.help
@call :sl.usage
@set "argc="&@set ".sl.ms="&@goto .argp.stop

@rem arg: -m milliseconds
:arg[/m]
@set ".sl.ms=1"&@goto .argp.next
:arg[/c]
@set ".argp.err=Option '-c' (committed memory ratio) is not supported."&@set ".sl.ms="&@goto .argp.fail

@rem main(): N in env:ERRORLEVEL
@rem   waitRequestedTime()
:main
@set ".sl.rc=1"
  @if NOT "%argc%" == "1" (@call :sl.usage&@goto main.end)
@set ".sl.t=%argv[1]%"
@set ".sl.z=#%.sl.t%"
@for %%C in (0 1 2 3 4 5 6 7 8 9) do @call set ".sl.z=%%.sl.z:%%C=%%"
  @if NOT "%.sl.z%" == "#" (@call :sl.usage&@goto main.end)
@set ".sl.rc=0"
  @if defined .sl.ms (@goto main.ms)
@set /a ".sl.n=%.sl.t%+1"
@call "%WinDir%\System32\ping.exe" -n %.sl.n% 127.0.0.1 >NUL
@goto main.end
  :main.ms
@set ".sl.ps=%WinDir%\System32\WindowsPowerShell\v1.0\powershell.exe"
  @if exist "%.sl.ps%" (@"%.sl.ps%" -NoProfile -NonInteractive -Command "Start-Sleep -Milliseconds %.sl.t%"&@goto main.end)
@set /a ".sl.n=(%.sl.t%+999)/1000+1"
@call "%WinDir%\System32\ping.exe" -n %.sl.n% 127.0.0.1 >NUL
  :main.end
@set "ERRORLEVEL=%.sl.rc%"
@for %%P in (argv[ argk[ .sl.) do @for /f "delims==" %%V in ('@set %%P 2^>NUL') do @set "%%V="
@set "argc="&@goto .std.err.out

@rem sl.usage(): void
@rem   printResourceKitUsage()
:sl.usage
@echo(Usage:  sleep      time-to-sleep-in-seconds
@echo(        sleep [-m] time-to-sleep-in-milliseconds
@echo(        sleep [-c] commited-memory ratio (1%%-100%%)
@goto :eof

@rem argp.parse(args...): goto main
@rem   parseCommandLineArgumentsInCallerFrame(commandLine)
:.argp.parse
@set ".argp.src=%~f0"&@set ".argp.name=%~n0"&@set ".argp.cli="
  @if NOT exist "%~f0" (@for %%E in (.cmd .bat) do @if exist "%~f0%%E" @set ".argp.src=%~f0%%E")
  :.argp.parse.init
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.begin
  @if defined .argp.err (@goto .argp.parse.fail)
  :.argp.parse.cap
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.cap.pre
@(
  @echo on
  @for %%# in (%%#) do rem # %1 #
) >"%.argp.tmp%"
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.cap.post
  @if defined .argp.end (@goto .argp.parse.run)
@shift /1
@goto .argp.parse.cap
  :.argp.parse.run
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.step
  @if defined .argp.err (@goto .argp.parse.fail)
  @if defined .argp.done (@goto .argp.parse.done)
@call :%.argp.hit%
  @if defined .argp.halt (@set ".argp.halt="&@goto .std.err.out)
@goto .argp.parse.run
  :.argp.parse.done
  @if defined .argp.cli (@echo(argc=%argc%&@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.clean&@set "ERRORLEVEL=0"&@goto .std.err.out)
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.clean
@goto main
  :.argp.parse.fail
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.fail.out
@goto .std.err.out

@rem argp.next(): void
@rem   returnFromHandlerToParser()
:.argp.next
@goto :eof

@rem argp.stop(): void in env:.argp.halt
@rem   endProgramFromHandler()
:.argp.stop
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.clean all
@set ".argp.halt=1"&@goto :eof

@rem argp.take(): goto .argp.ret
@rem   takeValueForHandler()
:.argp.take
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.pop
@goto %.argp.ret%

@rem argp.peek(): goto .argp.ret
@rem   lookAtNextWordForHandler()
:.argp.peek
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.look
@goto %.argp.ret%

@rem argp.need(): void in env:.argp.halt ERRORLEVEL
@rem   failForMissingValue()
:.argp.need
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.need.err
  :.argp.fail
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.fail.out
@set ".argp.halt=1"&@goto :eof

@rem std.errOut(): N in env:ERRORLEVEL
@rem   returnFrozenErrorLevel()
:.std.err.out
  @set "ERRORLEVEL="&@call "%WinDir%\System32\cmd.exe" /D /K @exit /B %ERRORLEVEL%
