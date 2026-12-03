@rem DelProf([/q] [/i] [/p] [/c:\\computer] [/d:days]): N in env:ERRORLEVEL
@rem   deleteInactiveUserProfilesLikeResourceKitDelprof(quiet, ignoreErrors, prompt, days)
:DelProf
@set ".argp.win=1"&@set ".argp.prog=DelProf"&@set ".argp.code=1"
@for %%V in (q i p days) do @set ".dp.%%V="
@goto .argp.parse

@rem arg: /?
:arg.help
@echo(Usage:  DELPROF [/Q] [/I] [/P] [/C:\\^<computername^>] [/D:^<days^>]
@echo(
@echo(        /Q      Quiet, no confirmation.
@echo(        /I      Ignore errors and continue deleting.
@echo(        /P      Prompts for confirmation before deleting each profile.
@echo(        /C      Remote computer name (only the local computer is supported).
@echo(        /D      Number of days of inactivity.
@echo(
@echo(Profiles of the current user, profiles that are loaded and system
@echo(profiles are never deleted. On Windows Vista and later the profile is
@echo(removed through WMI (Win32_UserProfile); on XP its folder and its
@echo(ProfileList key are deleted. Set BANIX_DRYRUN=1 to see what would happen.
@call :dp.clean&@goto .argp.stop

@rem arg: switches
:arg[/q]
@set ".dp.q=1"&@goto .argp.next
:arg[/i]
@set ".dp.i=1"&@goto .argp.next
:arg[/p]
@set ".dp.p=1"&@goto .argp.next
:arg[/c]
@set ".argp.ret=dp.c.got"&@goto .argp.take
  :dp.c.got
  @if defined .argp.end (@goto .argp.need)
@set ".dp.t=%.argp.w:\=%"
  @if /i NOT "%.dp.t%" == "%COMPUTERNAME%" (@set ".argp.err=Remote computers are not supported by this implementation."&@call :dp.clean&@goto .argp.fail)
@goto .argp.next
:arg[/d]
@set ".argp.ret=dp.d.got"&@goto .argp.take
  :dp.d.got
  @if defined .argp.end (@goto .argp.need)
@set ".dp.days=%.argp.w%"
@set ".dp.t=#%.dp.days%"
@for %%C in (0 1 2 3 4 5 6 7 8 9) do @call set ".dp.t=%%.dp.t:%%C=%%"
  @if NOT "%.dp.t%" == "#" (@set ".argp.err=Invalid number of days '%.dp.days%'."&@call :dp.clean&@goto .argp.fail)
@goto .argp.next

@rem main(): N in env:ERRORLEVEL
@rem   selectAndDeleteProfiles()
:main
@set ".dp.rc=1"
  @if NOT "%argc%" == "0" (@for /f "tokens=1* delims==" %%A in ('@set argv[1] 2^>NUL') do @if "%%A" == "argv[1]" @echo(Invalid parameter: %%B>&2)
  @if NOT "%argc%" == "0" (@goto main.end)
@call "%~dp0..\..\.balib\acct\acct.cmd" :.acct.root
  @if NOT defined .acct.r (@echo(Error: you must be an administrator on \\%COMPUTERNAME% to delete profiles.>&2&@goto main.end)
@call "%~dp0..\..\.balib\acct\sidi.cmd" :.sidi.load "%USERNAME%"
@set ".dp.me=%.sidi.sid%"
@call "%~dp0..\..\.balib\dt\dt.cmd" :.dt.now
@set ".dp.today=%.dt.n%"
@set ".dp.key=HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\ProfileList"
@set ".dp.ps=%WinDir%\System32\WindowsPowerShell\v1.0\powershell.exe"
  @if NOT exist "%.dp.ps%" (@set ".dp.ps=")
  @if defined .dp.days (@echo(Delete inactive profiles ^(%.dp.days% days^) on \\%COMPUTERNAME%) else (@echo(Delete inactive profiles on \\%COMPUTERNAME%)
  @if defined .dp.q (@goto main.go)
  @if defined .dp.p (@goto main.go)
@<NUL set /p ".dp.z=Are you sure? [yn] "
@call :dp.key
@echo(%.dp.k%
  @if /i NOT "%.dp.k%" == "y" (@set ".dp.rc=0"&@goto main.end)
  :main.go
@set ".dp.rc=0"&@set ".dp.n=0"&@set ".dp.stop="
@for /f "delims=" %%K in ('@call "%WinDir%\System32\reg.exe" query "%.dp.key%" 2^>NUL ^| "%WinDir%\System32\find.exe" /i "\ProfileList\S-1-5-21-"') do @if NOT defined .dp.stop @call :dp.one "%%~nxK"
  @if "%.dp.n%" == "0" (@echo(No profiles were deleted.)
  :main.end
@call :dp.clean&@set "ERRORLEVEL=%.dp.rc%"&@set ".dp.rc="&@goto .std.err.out

@rem dp.one(sid): void in env:.dp.rc .dp.n .dp.stop
@rem   checkAndDeleteOneProfile(sid)
:dp.one
@set ".dp.sid=%~1"
  @if /i "%.dp.sid:~-4%" == ".bak" (@goto :eof)
  @if /i "%.dp.sid%" == "%.dp.me%" (@goto :eof)
@call "%WinDir%\System32\reg.exe" query "HKU\%.dp.sid%" >NUL 2>NUL
  @if NOT errorlevel 1 (@goto :eof)
@set ".dp.path="
@for /f "tokens=1,2*" %%A in ('@call "%WinDir%\System32\reg.exe" query "%.dp.key%\%.dp.sid%" /v ProfileImagePath 2^>NUL') do @if /i "%%A" == "ProfileImagePath" @call set ".dp.path=%%C"
  @if NOT defined .dp.path (@goto :eof)
  @if NOT defined .dp.days (@goto dp.one.ask)
@set ".dp.age=99999"
@for %%F in ("%.dp.path%\NTUSER.DAT") do @if exist "%%~fF" @set ".dp.ft=%%~tF"&@call :dp.age
  @if %.dp.age% LSS %.dp.days% (@goto :eof)
  :dp.one.ask
  @if NOT defined .dp.p (@goto dp.one.go)
@<NUL set /p ".dp.z=Delete %.dp.path%? [yn] "
@call :dp.key
@echo(%.dp.k%
  @if /i NOT "%.dp.k%" == "y" (@goto :eof)
  :dp.one.go
@echo(Deleting "%.dp.path%" ...
  @if defined BANIX_DRYRUN (@call :dp.dry&@set /a ".dp.n+=1"&@goto :eof)
@set ".dp.r=1"
  @if defined .dp.ps (@set "BANIX_DP_SID=%.dp.sid%")
  @if defined .dp.ps (@call :dp.wmi)
  @if defined .dp.ps (@set "BANIX_DP_SID=")
  @if NOT defined .dp.ps (@rd /s /q "%.dp.path%" 2>NUL&@call "%WinDir%\System32\reg.exe" delete "%.dp.key%\%.dp.sid%" /f >NUL 2>NUL&@call :dp.rc)
  @if exist "%.dp.path%\NTUSER.DAT" (@set ".dp.r=1")
  @if "%.dp.r%" == "0" (@set /a ".dp.n+=1"&@echo(Profile "%.dp.path%" deleted.&@goto :eof)
@echo(Error deleting profile "%.dp.path%".>&2
@set ".dp.rc=1"
  @if NOT defined .dp.i (@set ".dp.stop=1")
@goto :eof
  :dp.dry
  @if defined .dp.ps (@echo(+ powershell Get-WmiObject Win32_UserProfile -Filter "SID='%.dp.sid%'" ^| ForEach-Object { $_.Delete^(^) }) else (@echo(+ rd /s /q "%.dp.path%"&@echo(+ reg delete "%.dp.key%\%.dp.sid%" /f)
@goto :eof
  :dp.wmi
@for /f "delims=" %%R in ('""%.dp.ps%" -NoProfile -NonInteractive -EncodedCommand JABQAHIAbwBnAHIAZQBzAHMAUAByAGUAZgBlAHIAZQBuAGMAZQA9ACcAUwBpAGwAZQBuAHQAbAB5AEMAbwBuAHQAaQBuAHUAZQAnADsAJABzAD0AJABlAG4AdgA6AEIAQQBOAEkAWABfAEQAUABfAFMASQBEADsAdAByAHkAewBHAGUAdAAtAFcAbQBpAE8AYgBqAGUAYwB0ACAAVwBpAG4AMwAyAF8AVQBzAGUAcgBQAHIAbwBmAGkAbABlACAALQBGAGkAbAB0AGUAcgAgACgAIgBTAEkARAA9ACcAIgArACQAcwArACIAJwAiACkAIAAtAEUAcgByAG8AcgBBAGMAdABpAG8AbgAgAFMAdABvAHAAfABGAG8AcgBFAGEAYwBoAC0ATwBiAGoAZQBjAHQAewAkAF8ALgBEAGUAbABlAHQAZQAoACkAfQA7ACcAbwBrACcAfQBjAGEAdABjAGgAewAnAGYAYQBpAGwAJwB9AA==" 2^>NUL') do @if "%%R" == "ok" @set ".dp.r=0"
@goto :eof
  :dp.rc
@set ".dp.r=%ERRORLEVEL%"
@goto :eof
  :dp.age
@call "%~dp0..\..\.balib\dt\dt.cmd" :.dt.iso "%.dp.ft%"
@call "%~dp0..\..\.balib\dt\dt.cmd" :.dt.jdn "%.dt.iso%"
@set /a ".dp.age=%.dp.today%-%.dt.n%"
@goto :eof

@rem dp.key(): S in env:.dp.k
@rem   readOneKeyWithoutEnter()
:dp.key
@set ".dp.k="&@set ".dp.l="
@for /f "delims=" %%K in ('@call "%WinDir%\System32\xcopy.exe" /w /l "%~f0" "%~f0" 2^>NUL') do @if NOT defined .dp.l @set ".dp.l=%%K"
  @if defined .dp.l (@set ".dp.k=%.dp.l:~-1%")
@goto :eof

@rem dp.clean(): void
@rem   removeVariables()
:dp.clean
@for %%P in (argv[ argk[ .dp. .dt. .sidi. .acct.) do @for /f "delims==" %%V in ('@set %%P 2^>NUL') do @set "%%V="
@set "argc="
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
