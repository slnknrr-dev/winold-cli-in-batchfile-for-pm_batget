@rem uptime([\\server] [/s] [/a] [/d:date] [/p:days] [/heartbeat]): N in env:ERRORLEVEL
@rem   printUptimeLikeResourceKitUptime(server)
:uptime
@set ".argp.win=1"&@set ".argp.prog=uptime"&@set ".argp.code=1"
@goto .argp.parse

@rem arg: /? /help
:arg.help
:arg[/help]
@echo(UPTIME, Version 1.01
@echo(
@echo(Usage: Uptime [server] [/s ] [/a] [/d:mm/dd/yyyy ^| /p:n] [/heartbeat] [/? ^| /help]
@echo(        server  Name or IP address of remote server to process.
@echo(        /s      Display key system events and statistics.
@echo(        /a      Display application failure events (assumes /s).
@echo(        /d:     Only calculate for events after mm/dd/yyyy.
@echo(        /p:     Only calculate for events in the previous n days.
@echo(        /heartbeat  Turn on/off the system's heartbeat
@echo(        /?      Basic usage.
@echo(        /help   Additional usage information.
@echo(
@echo(This implementation reads the boot time from "net statistics workstation"
@echo(and supports the local computer only; /s /a /d /p /heartbeat need the
@echo(event log tools of the original.
@set "argc="&@goto .argp.stop

@rem arg: event-log switches of the original
:arg[/s][/a][/d][/p][/heartbeat]
@set ".argp.err=Option '%.argp.o%' is not supported by this implementation."&@goto .argp.fail

@rem main(): N in env:ERRORLEVEL
@rem   computeUptime()
:main
@set ".up.rc=1"&@set ".up.host=%COMPUTERNAME%"
  @if %argc% GTR 1 (@echo(Error: too many arguments.>&2&@goto main.end)
  @if "%argc%" == "1" (@set ".up.host=%argv[1]%")
@set ".up.t=%.up.host:\=%"
  @if /i NOT "%.up.t%" == "%COMPUTERNAME%" (@if /i NOT "%.up.t%" == "localhost" (@if NOT "%.up.t%" == "127.0.0.1" (@echo(Error: remote computers are not supported by this implementation.>&2&@goto main.end)))
@set ".up.since="
@for /f "delims=" %%L in ('@call "%WinDir%\System32\net.exe" statistics workstation 2^>NUL') do @if NOT defined .up.since @set ".up.l=%%L"&@call :up.line
  @if NOT defined .up.since (@echo(Error: the boot time could not be read.>&2&@goto main.end)
@call "%~dp0..\..\.balib\dt\dt.cmd" :.dt.iso "%.up.d%"
@call "%~dp0..\..\.balib\dt\dt.cmd" :.dt.jdn "%.dt.iso%"
@set ".up.n0=%.dt.n%"
@for /f "tokens=1-3 delims=:" %%A in ("%.up.tm%") do @set /a ".up.s0=%%A*3600+(1%%B-100)*60+(1%%C-100)"
@call "%~dp0..\..\.balib\dt\dt.cmd" :.dt.now
@set /a ".up.d=(%.dt.n%-%.up.n0%)*86400+%.dt.s%-%.up.s0%"
@call "%~dp0..\..\.balib\dt\dt.cmd" :.dt.span %.up.d%
@echo(\\%COMPUTERNAME% has been up for: %.dt.sd% day(s), %.dt.sh% hour(s), %.dt.sm% minute(s), %.dt.ss% second(s)
@set ".up.rc=0"
  :main.end
@set "ERRORLEVEL=%.up.rc%"
@for %%P in (argv[ argk[ .up. .dt.) do @for /f "delims==" %%V in ('@set %%P 2^>NUL') do @set "%%V="
@set "argc="&@goto .std.err.out

@rem up.line(): S in env:.up.since .up.d .up.tm
@rem   findTheStatisticsSinceLine(lineIn.up.l)
:up.line
@set ".up.d="&@set ".up.tm="&@set ".up.ap="
@for %%W in (%.up.l%) do @call :up.word "%%~W"
  @if NOT defined .up.tm (@goto :eof)
  @if NOT defined .up.d (@goto :eof)
  @if /i "%.up.ap%" == "PM" (@for /f "tokens=1* delims=:" %%A in ("%.up.tm%") do @if NOT "%%A" == "12" @set /a ".up.h=%%A+12"&@call set ".up.tm=%%.up.h%%:%%B")
  @if /i "%.up.ap%" == "AM" (@for /f "tokens=1* delims=:" %%A in ("%.up.tm%") do @if "%%A" == "12" @set ".up.tm=0:%%B")
@set ".up.since=1"
@goto :eof
  :up.word
@set ".up.w=%~1"
  @if /i "%.up.w%" == "AM" (@set ".up.ap=AM"&@goto :eof)
  @if /i "%.up.w%" == "PM" (@set ".up.ap=PM"&@goto :eof)
@set ".up.x=%.up.w::=%"
  @if NOT "%.up.x%" == "%.up.w%" (@set ".up.tm=%.up.w%"&@goto :eof)
@set ".up.x=%.up.w:/=%"
@set ".up.x=%.up.x:.=%"
@set ".up.x=%.up.x:-=%"
  @if NOT "%.up.x%" == "%.up.w%" (@set ".up.d=%.up.w%")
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
