@rem freedisk([/D drive] [value[KB|MB|GB|TB]]): N in env:ERRORLEVEL
@rem   checkFreeSpaceLikeResourceKitFreedisk(drive, amount)
:freedisk
@set ".argp.win=1"&@set ".argp.prog=FREEDISK"&@set ".argp.code=1"
@set ".fd.drv="
@goto .argp.parse

@rem arg: /?
:arg.help
@echo(
@echo(FREEDISK [/S system [/U [domain\]user [/P [password]]]] [/D volume] [value]
@echo(
@echo(Description:
@echo(    Checks to see if the specified amount of disk space is available.
@echo(    If no value is specified, the amount of free disk space on the
@echo(    specified drive is displayed.
@echo(
@echo(Parameter List:
@echo(    /D    volume       Specifies the volume to perform the operation on.
@echo(                       Default is the current volume.
@echo(
@echo(    value              Checks for a particular amount of free disk space.
@echo(                       Units such as KB, MB, GB and TB can be specified.
@echo(
@echo(    /S /U /P           Remote systems are not supported here.
@echo(
@echo(Examples:
@echo(    FREEDISK
@echo(    FREEDISK /D C: 50MB
@set "argc="&@set ".fd.drv="&@goto .argp.stop

@rem arg: /D volume
:arg[/d]
@set ".argp.ret=fd.d.got"&@goto .argp.take
  :fd.d.got
  @if defined .argp.end (@goto .argp.need)
@set ".fd.drv=%.argp.w%"
@goto .argp.next
:arg[/s][/u][/p]
@set ".argp.err=Remote systems are not supported by this implementation."&@set ".fd.drv="&@goto .argp.fail

@rem main(): N in env:ERRORLEVEL
@rem   readFreeBytesAndCompare()
:main
@set ".fd.rc=1"
  @if %argc% GTR 1 (@for /f "tokens=1* delims==" %%A in ('@set argv[2] 2^>NUL') do @if "%%A" == "argv[2]" @echo(ERROR: Invalid argument/option - '%%B'.>&2&@echo(Type "FREEDISK /?" for usage.>&2)
  @if %argc% GTR 1 (@goto main.end)
  @if NOT defined .fd.drv (@for %%D in (.) do @set ".fd.drv=%%~dD")
@set ".fd.drv=%.fd.drv:~0,1%:"
  @if NOT exist "%.fd.drv%\" (@echo(ERROR: The system cannot find the drive specified.>&2&@goto main.end)
@set ".fd.free="
@for /f "tokens=3" %%N in ('@dir /-c /a "%.fd.drv%\" 2^>NUL') do @set ".fd.free=%%N"
  @if NOT defined .fd.free (@echo(ERROR: The free space could not be read.>&2&@goto main.end)
  @if "%argc%" == "0" (@set ".fd.rc=0"&@call :fd.group&@goto main.end)
@set ".fd.want=%argv[1]%"&@set ".fd.mul=0"
@for %%U in (KB:1 MB:2 GB:3 TB:4 K:1 M:2 G:3 T:4 B:0) do @for /f "tokens=1,2 delims=:" %%A in ("%%U") do @call :fd.unit %%A %%B
@set ".fd.z=#%.fd.want%"
@for %%C in (0 1 2 3 4 5 6 7 8 9) do @call set ".fd.z=%%.fd.z:%%C=%%"
  @if NOT "%.fd.z%" == "#" (@echo(ERROR: Invalid value '%argv[1]%' specified.>&2&@goto main.end)
  :main.mul
  @if %.fd.mul% GTR 0 (@call :fd.x1024&@set /a ".fd.mul-=1"&@goto main.mul)
@set ".fd.a=00000000000000000000000000%.fd.free%"
@set ".fd.b=00000000000000000000000000%.fd.want%"
  @if "%.fd.a:~-26%" GEQ "%.fd.b:~-26%" (@echo(INFO: The specified amount of free space is available.&@set ".fd.rc=0") else (@echo(ERROR: There is not enough free disk space.>&2)
  :main.end
@set "ERRORLEVEL=%.fd.rc%"
@for %%P in (argv[ argk[ .fd.) do @for /f "delims==" %%V in ('@set %%P 2^>NUL') do @set "%%V="
@set "argc="&@goto .std.err.out

@rem fd.unit(suffix, power): void in env:.fd.want .fd.mul
@rem   stripUnitSuffix(suffix, powerOf1024)
:fd.unit
  @if NOT "%.fd.mul%" == "0" (@goto :eof)
@call set ".fd.t=%%.fd.want:~-%~1%%"
  @if "%~1" == "KB" (@set ".fd.n=2") else (@if "%~1" == "MB" (@set ".fd.n=2") else (@if "%~1" == "GB" (@set ".fd.n=2") else (@if "%~1" == "TB" (@set ".fd.n=2") else (@set ".fd.n=1"))))
@call set ".fd.t=%%.fd.want:~-%.fd.n%%%"
  @if /i NOT "%.fd.t%" == "%~1" (@goto :eof)
@call set ".fd.want=%%.fd.want:~0,-%.fd.n%%%"
@set ".fd.mul=%~2"
  @if "%~2" == "0" (@set ".fd.mul=0")
@goto :eof

@rem fd.x1024(): void in env:.fd.want
@rem   multiplyDecimalStringBy1024()
:fd.x1024
@set ".fd.r="&@set ".fd.c=0"&@set ".fd.s=%.fd.want%"
  :fd.x1024.loop
  @if NOT defined .fd.s (@goto fd.x1024.end)
@set /a ".fd.c=%.fd.s:~-1%*1024+%.fd.c%"
@set /a ".fd.d=%.fd.c%%%10"&@set /a ".fd.c=%.fd.c%/10"
@set ".fd.r=%.fd.d%%.fd.r%"&@set ".fd.s=%.fd.s:~0,-1%"
@goto fd.x1024.loop
  :fd.x1024.end
  @if NOT "%.fd.c%" == "0" (@set ".fd.r=%.fd.c%%.fd.r%"&@set ".fd.c=0")
@set ".fd.want=%.fd.r%"
@goto :eof

@rem fd.group(): void
@rem   printFreeBytesWithThousandsSeparators()
:fd.group
@set ".fd.s=%.fd.free%"&@set ".fd.r="
  :fd.group.loop
  @if "%.fd.s:~3%" == "" (@set ".fd.r=%.fd.s%%.fd.r%"&@goto fd.group.end)
@set ".fd.r=,%.fd.s:~-3%%.fd.r%"&@set ".fd.s=%.fd.s:~0,-3%"
@goto fd.group.loop
  :fd.group.end
@echo(INFO: The amount of free space on %.fd.drv% is %.fd.r% bytes.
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
