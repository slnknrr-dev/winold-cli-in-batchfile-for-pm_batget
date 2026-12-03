@rem ifmember([/verbose] [/list] group...): N in env:ERRORLEVEL
@rem   countGroupMembershipsLikeResourceKitIfmember(groups)
:ifmember
@set ".argp.win=1"&@set ".argp.prog=IfMember"&@set ".argp.code=0"
@for %%V in (v l) do @set ".im.%%V="
@goto .argp.parse

@rem arg: /?
:arg.help
@echo(IfMember: Checks whether the current user is in one or more groups
@echo(
@echo(usage: IfMember [/verbose] [/list] Group Name ...
@echo(
@echo(/verbose : print all group matches
@echo(/list    : print all groups user is a member of
@echo(
@echo(Return value is number of groups user is member of.
@echo(
@echo(Group names may be written as DOMAIN\group or just group.
@set "argc="&@set ".im.v="&@set ".im.l="&@goto .argp.stop

@rem arg: switches
:arg[/verbose][/v]
@set ".im.v=1"&@goto .argp.next
:arg[/list][/l]
@set ".im.l=1"&@goto .argp.next

@rem main(): N in env:ERRORLEVEL
@rem   loadGroupsAndCount()
:main
@set ".im.rc=0"&@set ".im.n=0"
@call :im.load
  @if defined .im.l (@for /l %%I in (1,1,%.im.n%) do @call :im.list %%I)
@for /l %%I in (1,1,%argc%) do @call :im.check %%I
@set "ERRORLEVEL=%.im.rc%"
@for %%P in (argv[ argk[ .im. .sidi.) do @for /f "delims==" %%V in ('@set %%P 2^>NUL') do @set "%%V="
@set "argc="&@goto .std.err.out

@rem im.load(): N in env:.im.n  S in env:.im.g[k]
@rem   groupsOfCurrentToken()
:im.load
  @if NOT exist "%WinDir%\System32\whoami.exe" (@goto im.load.sidi)
@for /f "delims=" %%L in ('@call "%WinDir%\System32\whoami.exe" /groups /fo csv /nh 2^>NUL') do @set ".im.r=%%L"&@call :im.row
@goto :eof
  :im.row
@set ".im.r=%.im.r:"=%"
@set ".im.s=%.im.r:*,S-1-=%"
@for /f "delims=," %%S in ("S-1-%.im.s%") do @set ".im.s=%%S"
@for /f "delims=," %%N in ("%.im.r%") do @set /a ".im.n+=1"&@call :im.put "%%N"
@goto :eof
  :im.put
@set ".im.g[%.im.n%]=%~1"&@set ".im.s[%.im.n%]=%.im.s%"
@goto :eof
  :im.load.sidi
@call "%~dp0..\..\.balib\acct\sidi.cmd" :.sidi.load "%USERNAME%"
@for /l %%I in (1,1,%.sidi.n%) do @call :im.sidi %%I
@goto :eof
  :im.sidi
@call set ".im.s=%%.sidi.s[%~1]%%"
@call set ".im.x=%%.sidi.g[%~1]%%"
@set /a ".im.n+=1"
@set ".im.s[%.im.n%]=%.im.s%"
  @if "%.im.s:~0,9%" == "S-1-5-32-" (@set ".im.g[%.im.n%]=BUILTIN\%.im.x%") else (@set ".im.g[%.im.n%]=%COMPUTERNAME%\%.im.x%")
@goto :eof

@rem im.list(index): void
@rem   printOneGroup(index)
:im.list
@call set ".im.x=%%.im.g[%~1]%%"
@for /f "delims=" %%G in ("%.im.x%") do @echo(%%G
@goto :eof

@rem im.check(index): void in env:.im.rc
@rem   countOneRequestedGroup(argumentIndex)
:im.check
@call set ".im.q=%%argv[%~1]%%"
@set ".im.hit="&@set ".im.qs="
@set ".im.y=#%.im.q%"
@set ".im.y=%.im.y:*\=%"
  @if "%.im.y:~0,1%" == "#" (@set ".im.y=%.im.y:~1%")
@for %%W in ("Administrators:544" "Users:545" "Guests:546" "Power Users:547" "Account Operators:548" "Server Operators:549" "Print Operators:550" "Backup Operators:551" "Replicator:552" "Remote Desktop Users:555" "Network Configuration Operators:556" "Performance Monitor Users:558" "Performance Log Users:559" "Distributed COM Users:562" "IIS_IUSRS:568" "Cryptographic Operators:569" "Event Log Readers:573" "Hyper-V Administrators:578" "Remote Management Users:580") do @for /f "tokens=1,2 delims=:" %%A in (%%W) do @if /i "%%A" == "%.im.y%" @set ".im.qs=S-1-5-32-%%B"
  @if /i "%.im.q:~0,4%" == "S-1-" (@set ".im.qs=%.im.q%")
@for /l %%K in (1,1,%.im.n%) do @call :im.cmp %%K
  @if defined .im.hit (@set /a ".im.rc+=1")
  @if defined .im.v (@if defined .im.hit (@echo(User is a member of group %.im.hit%.) else (@echo(User is not a member of group %.im.q%.))
@goto :eof
  :im.cmp
  @if defined .im.hit (@goto :eof)
@call set ".im.x=%%.im.g[%~1]%%"
@call set ".im.z=%%.im.s[%~1]%%"
  @if /i "%.im.x%" == "%.im.q%" (@set ".im.hit=%.im.x%"&@goto :eof)
  @if defined .im.qs (@if /i "%.im.z%" == "%.im.qs%" (@set ".im.hit=%.im.x%"&@goto :eof))
@set ".im.y=#%.im.x%"
@set ".im.y=%.im.y:*\=%"
  @if "%.im.y:~0,1%" == "#" (@set ".im.y=%.im.y:~1%")
  @if /i "%.im.y%" == "%.im.q%" (@set ".im.hit=%.im.x%")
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
