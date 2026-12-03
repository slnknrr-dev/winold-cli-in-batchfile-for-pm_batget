@rem DELTREE([/Y] path...): N in env:ERRORLEVEL
@rem   deleteDirectoriesAndFilesLikeDosDeltree(confirm, paths)
:DELTREE
@set ".argp.win=1"&@set ".argp.prog=DELTREE"&@set ".argp.code=1"
@set ".dt3.y="
@goto .argp.parse

@rem arg: /?
:arg.help
@echo(Deletes a directory and all the subdirectories and files in it.
@echo(
@echo(To delete one or more files and directories:
@echo(DELTREE [/Y] [drive:]path [[drive:]path[...]]
@echo(
@echo(  /Y              Suppresses prompting to confirm you want to delete
@echo(                  the subdirectory.
@echo(  [drive:]path    Specifies the name of the directory you want to delete.
@echo(
@echo(Note: Use DELTREE cautiously. Every file and subdirectory within the
@echo(specified directory will be deleted.
@set "argc="&@set ".dt3.y="&@goto .argp.stop

@rem arg: /Y
:arg[/y]
@set ".dt3.y=1"&@goto .argp.next

@rem main(): N in env:ERRORLEVEL
@rem   deleteEveryPath()
:main
@set ".dt3.rc=0"
  @if "%argc%" == "0" (@echo(Required parameter missing>&2&@set ".dt3.rc=1"&@goto main.end)
@for /l %%I in (1,1,%argc%) do @call :dt3.arg %%I
  :main.end
@set "ERRORLEVEL=%.dt3.rc%"
@for %%P in (argv[ argk[ .dt3.) do @for /f "delims==" %%V in ('@set %%P 2^>NUL') do @set "%%V="
@set "argc="&@goto .std.err.out

@rem dt3.arg(index): void
@rem   expandOnePathAndDeleteMatches(argumentIndex)
:dt3.arg
@call set ".dt3.a=%%argv[%~1]%%"
@set ".dt3.t=#%.dt3.a%"
@set ".dt3.w="
  @if NOT "%.dt3.t:?=%" == "%.dt3.t%" (@set ".dt3.w=1")
  @if NOT "%.dt3.t:**=%" == "%.dt3.t%" (@set ".dt3.w=1")
  @if defined .dt3.w (@goto dt3.arg.wild)
  @if NOT exist "%.dt3.a%" (@goto :eof)
@for %%F in ("%.dt3.a%") do @call :dt3.one "%%~fF"
@goto :eof
  :dt3.arg.wild
@for %%F in ("%.dt3.a%") do @set ".dt3.d=%%~dpF"
@for /f "delims=" %%N in ('@dir /b /a "%.dt3.a%" 2^>NUL') do @call :dt3.one "%.dt3.d%%%N"
@goto :eof

@rem dt3.one(path): void
@rem   confirmAndDeleteOneEntry(fullPath)
:dt3.one
@set ".dt3.dir="
  @if exist "%~1\" (@set ".dt3.dir=1")
  @if defined .dt3.y (@goto dt3.one.go)
  @if defined .dt3.dir (@<NUL set /p ".dt3.z=Delete directory "%~1" and all its subdirectories? [yn] ") else (@<NUL set /p ".dt3.z=Delete file "%~1"? [yn] ")
@call :dt3.key
@echo(%.dt3.k%
  @if /i NOT "%.dt3.k%" == "y" (@goto :eof)
  :dt3.one.go
@echo(Deleting %~1...
  @if defined BANIX_DRYRUN (@goto :eof)
  @if defined .dt3.dir (@rd /s /q "%~1" 2>NUL) else (@del /f /q /a "%~1" 2>NUL)
  @if exist "%~1" (@echo(Unable to delete %~1>&2&@set ".dt3.rc=1")
@goto :eof

@rem dt3.key(): S in env:.dt3.k
@rem   readOneKeyWithoutEnter()
:dt3.key
@set ".dt3.k="&@set ".dt3.l="
@for /f "delims=" %%K in ('@call "%WinDir%\System32\xcopy.exe" /w /l "%~f0" "%~f0" 2^>NUL') do @if NOT defined .dt3.l @set ".dt3.l=%%K"
  @if defined .dt3.l (@set ".dt3.k=%.dt3.l:~-1%")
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
