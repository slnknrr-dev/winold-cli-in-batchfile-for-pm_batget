@rem kill([-f] pid|pattern...): N in env:ERRORLEVEL
@rem   terminateProcessesLikeResourceKitKill(force, targets)
:kill
@set ".argp.win=1"&@set ".argp.prog=kill"&@set ".argp.code=1"
@set ".kl.f="
@goto .argp.parse

@rem arg: /?
:arg.help
@call :kl.usage
@set "argc="&@set ".kl.f="&@goto .argp.stop

@rem arg: -f force
:arg[/f]
@set ".kl.f=/F"&@goto .argp.next

@rem main(): N in env:ERRORLEVEL
@rem   killEveryTarget()
:main
@set ".kl.rc=0"
  @if "%argc%" == "0" (@call :kl.usage&@set ".kl.rc=1"&@goto main.end)
  @if NOT exist "%WinDir%\System32\taskkill.exe" (@echo(Error: taskkill.exe is not available.>&2&@set ".kl.rc=1"&@goto main.end)
@for /l %%I in (1,1,%argc%) do @call :kl.one %%I
  :main.end
@set "ERRORLEVEL=%.kl.rc%"
@for %%P in (argv[ argk[ .kl.) do @for /f "delims==" %%V in ('@set %%P 2^>NUL') do @set "%%V="
@call "%~dp0..\..\.balib\acct\ps.cmd" :.ps.clean&@set "argc="&@goto .std.err.out

@rem kl.one(index): void in env:.kl.rc
@rem   killProcessesMatchingOneTarget(argumentIndex)
:kl.one
@call set ".kl.t=%%argv[%~1]%%"
@set ".kl.z=#%.kl.t%"
@for %%C in (0 1 2 3 4 5 6 7 8 9) do @call set ".kl.z=%%.kl.z:%%C=%%"
  @if "%.kl.z%" == "#" (@call "%~dp0..\..\.balib\acct\ps.cmd" :.ps.list "PID eq %.kl.t%"&@goto kl.one.go)
@set ".kl.q=%.kl.t%"
@set ".kl.x=%.kl.t:.=%"
  @if "%.kl.x%" == "%.kl.t%" (@if "%.kl.t:**=%" == "%.kl.t%" (@set ".kl.q=%.kl.t%.exe"))
@call "%~dp0..\..\.balib\acct\ps.cmd" :.ps.list "IMAGENAME eq %.kl.q%"
  @if "%.ps.n%" == "0" (@call "%~dp0..\..\.balib\acct\ps.cmd" :.ps.list "WINDOWTITLE eq %.kl.t%")
  :kl.one.go
  @if "%.ps.n%" == "0" (@echo(process "%.kl.t%" not found>&2&@set ".kl.rc=1"&@goto :eof)
@for /l %%K in (1,1,%.ps.n%) do @call :kl.kill %%K
@goto :eof
  :kl.kill
@call set ".kl.p=%%.ps.pid[%~1]%%"
@call set ".kl.n=%%.ps.name[%~1]%%"
@call set ".kl.w=%%.ps.title[%~1]%%"
  @if defined BANIX_DRYRUN (@echo(+ taskkill %.kl.f% /PID %.kl.p%&@goto kl.kill.ok)
@call "%WinDir%\System32\taskkill.exe" %.kl.f% /PID %.kl.p% >NUL 2>NUL
  @if errorlevel 1 (@echo(process %.kl.n% ^(%.kl.p%^) could not be killed>&2&@set ".kl.rc=1"&@goto :eof)
  :kl.kill.ok
@for /f "delims=" %%L in ("process %.kl.n% (%.kl.p%) - '%.kl.w%' killed") do @echo(%%L
@goto :eof

@rem kl.usage(): void
@rem   printResourceKitUsage()
:kl.usage
@echo(usage: KILL [options] ^<^<pid^> ^| ^<pattern^>^>*
@echo(
@echo(           [options]:
@echo(               -f     Force process kill
@echo(
@echo(           ^<pid^>
@echo(              This is the process id for the task
@echo(               to be killed.  Use TLIST to get a
@echo(               valid pid
@echo(
@echo(           ^<pattern^>
@echo(              The pattern can be a complete task
@echo(              name or a regular expression pattern
@echo(              to use as a match.  Kill matches the
@echo(              supplied pattern against the task names
@echo(              and the window titles.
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
