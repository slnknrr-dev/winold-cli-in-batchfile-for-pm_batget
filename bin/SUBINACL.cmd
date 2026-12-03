@rem SUBINACL([/testmode] [/noverbose] /file|/subdirectories object [/display] [/grant=user=perm] [/deny=user=perm] [/revoke=user] [/setowner=user]...): N in env:ERRORLEVEL
@rem   showOrChangeFileSecurityLikeResourceKitSubinacl(objects, actions)
:SUBINACL
@set ".argp.win=1"&@set ".argp.prog=SUBINACL"&@set ".argp.code=1"
@for %%V in (obj rec test quiet na) do @set ".sa.%%V="
@set ".sa.na=0"
@goto .argp.parse

@rem arg: /?
:arg.help
@echo(SubInACL version 5.2.3790 (banix cmd implementation)
@echo(
@echo(USAGE :
@echo(  SUBINACL [/noverbose] [/testmode] /objecttype objectname [/action[=parameter]...]
@echo(
@echo(  /objecttype :
@echo(      /file              objectname is a file or a wildcard pattern
@echo(      /subdirectories    objectname is dir\pattern; every match below dir
@echo(
@echo(  /action :
@echo(      /display           show the owner and the access control entries (default)
@echo(      /grant=[Domain\]User[=Access]    add an allow entry (default access F)
@echo(      /deny=[Domain\]User[=Access]     add a deny entry (default access F)
@echo(      /revoke=[Domain\]User            remove every entry of the user
@echo(      /setowner=[Domain\]User          change the owner
@echo(
@echo(  Access for files and directories:
@echo(      F : Full Control       C : Change            R : Read
@echo(      W : Write              X : Execute           E : Read (Execute)
@echo(      D : Delete             P : Change Permissions  O : Take Ownership
@echo(
@echo(  /testmode    show what would change without changing it
@echo(  /noverbose   print only the summary
@echo(
@echo(  Changes go through icacls.exe (Vista and later) or cacls.exe (XP).
@echo(  /setowner needs icacls.exe.
@call :sa.clean&@goto .argp.stop

@rem arg: object types
:arg[/file]
@set ".sa.rec="&@goto sa.obj
:arg[/subdirectories]
@set ".sa.rec=1"&@goto sa.obj
  :sa.obj
@set ".argp.ret=sa.obj.got"&@goto .argp.take
  :sa.obj.got
  @if defined .argp.end (@goto .argp.need)
@set ".sa.obj="
  @if defined .argp.w (@set ".sa.obj=%.argp.w:{q}=%")
@goto .argp.next
:arg[/keyreg][/subkeyreg][/service][/share][/printer][/kernelobject][/metabase][/process][/samobject][/clustershare]
@set ".argp.err=Object type '%.argp.o%' is not supported by this implementation."&@call :sa.clean&@goto .argp.fail

@rem arg: modes
:arg[/testmode]
@set ".sa.test=1"&@goto .argp.next
:arg[/noverbose]
@set ".sa.quiet=1"&@goto .argp.next
:arg[/verbose]
@set ".sa.quiet="&@goto .argp.next
:arg[/outputlog][/errorlog][/playfile][/help]
@set ".argp.err=Option '%.argp.o%' is not supported by this implementation."&@call :sa.clean&@goto .argp.fail

@rem arg: actions
:arg[/display]
@call :sa.act display&@goto .argp.next
:arg[/grant]
@set ".sa.verb=grant"&@goto sa.who
:arg[/deny]
@set ".sa.verb=deny"&@goto sa.who
:arg[/revoke]
@set ".sa.verb=revoke"&@goto sa.who
:arg[/setowner]
@set ".sa.verb=setowner"&@goto sa.who
  :sa.who
@set ".argp.ret=sa.who.got"&@goto .argp.take
  :sa.who.got
  @if defined .argp.end (@goto .argp.need)
@set ".sa.who="
  @if defined .argp.w (@set ".sa.who=%.argp.w:{q}=%")
@set ".sa.perm="
  @if "%.sa.verb%" == "revoke" (@call :sa.act revoke "%.sa.who%"&@goto .argp.next)
  @if "%.sa.verb%" == "setowner" (@call :sa.act setowner "%.sa.who%"&@goto .argp.next)
@set ".argp.ret=sa.perm.got"&@goto .argp.peek
  :sa.perm.got
@set ".sa.p=#"
  @if defined .argp.w (@set ".sa.p=#%.argp.w%")
@for %%C in (F C R W X E D P O f c r w x e d p o) do @call set ".sa.p=%%.sa.p:%%C=%%"
  @if NOT "%.sa.p%" == "#" (@set ".sa.perm=F"&@goto sa.who.put)
  @if "%.argp.end%" == "1" (@set ".sa.perm=F"&@goto sa.who.put)
@set ".sa.perm=%.argp.w%"
@call :sa.act %.sa.verb% "%.sa.who%" %.sa.perm%
@set ".argp.ret=sa.perm.skip"&@goto .argp.take
  :sa.perm.skip
@goto .argp.next
  :sa.who.put
@call :sa.act %.sa.verb% "%.sa.who%" %.sa.perm%
@goto .argp.next

@rem sa.act(verb, user, perm): void in env:.sa.na .sa.a[k]
@rem   rememberOneAction(verb, user, perm)
:sa.act
@set /a ".sa.na+=1"
@set ".sa.a[%.sa.na%]=%~1|%~2|%~3"
@goto :eof

@rem main(): N in env:ERRORLEVEL
@rem   applyActionsToEveryObject()
:main
@set ".sa.rc=1"
  @if NOT defined .sa.obj (@echo(Error: no object specified. Use /file or /subdirectories.>&2&@goto main.end)
  @if NOT "%argc%" == "0" (@for /f "tokens=1* delims==" %%A in ('@set argv[1] 2^>NUL') do @if "%%A" == "argv[1]" @echo(Error: unexpected parameter '%%B'.>&2)
  @if NOT "%argc%" == "0" (@goto main.end)
  @if "%.sa.na%" == "0" (@call :sa.act display)
@set ".sa.ic="
  @if exist "%WinDir%\System32\icacls.exe" (@set ".sa.ic=1")
@set ".sa.done=0"&@set ".sa.mod=0"&@set ".sa.fail=0"&@set ".sa.last="
@call "%~dp0..\..\.balib\dt\dt.cmd" :.dt.now
@set ".sa.t0=%.dt.s%"&@set ".sa.n0=%.dt.n%"
  @if defined .sa.rec (@for /f "delims=" %%F in ('@dir /b /s /a "%.sa.obj%" 2^>NUL') do @call :sa.one "%%F")
  @if defined .sa.rec (@goto main.sum)
@set ".sa.t=#%.sa.obj%"
@set ".sa.w="
  @if NOT "%.sa.t:?=%" == "%.sa.t%" (@set ".sa.w=1")
  @if NOT "%.sa.t:**=%" == "%.sa.t%" (@set ".sa.w=1")
  @if NOT defined .sa.w (@if exist "%.sa.obj%" (@for %%F in ("%.sa.obj%") do @call :sa.one "%%~fF"))
  @if defined .sa.w (@for %%F in ("%.sa.obj%") do @set ".sa.d=%%~dpF")
  @if defined .sa.w (@for /f "delims=" %%N in ('@dir /b /a "%.sa.obj%" 2^>NUL') do @call :sa.one "%.sa.d%%%N")
  :main.sum
  @if "%.sa.done%" == "0" (@echo(%.sa.obj% - OpenFile Error : 2 The system cannot find the file specified.>&2&@set /a ".sa.fail+=1")
@call "%~dp0..\..\.balib\dt\dt.cmd" :.dt.now
@set /a ".sa.el=(%.dt.n%-%.sa.n0%)*86400+%.dt.s%-%.sa.t0%"
@call "%~dp0..\..\.balib\dt\dt.cmd" :.dt.span %.sa.el%
@set ".sa.h=0%.dt.sh%"&@set ".sa.m=0%.dt.sm%"&@set ".sa.s=0%.dt.ss%"
@echo(
@echo(Elapsed Time: %.dt.sd%0 %.sa.h:~-2%:%.sa.m:~-2%:%.sa.s:~-2%
@echo(Done:        %.sa.done%, Modified        %.sa.mod%, Failed        %.sa.fail%, Syntax errors        0
  @if defined .sa.last (@for /f "delims=" %%L in ("%.sa.last%") do @echo(Last Done  : %%L)
@set ".sa.rc=0"
  @if NOT "%.sa.fail%" == "0" (@set ".sa.rc=1")
  :main.end
@call :sa.clean&@set "ERRORLEVEL=%.sa.rc%"&@set ".sa.rc="&@goto .std.err.out

@rem sa.one(path): void
@rem   applyEveryActionToOneObject(fullPath)
:sa.one
@set ".sa.f=%~1"&@set ".sa.ch="
@set /a ".sa.done+=1"
@set ".sa.last=%~1"
@for /l %%A in (1,1,%.sa.na%) do @call :sa.do %%A
  @if defined .sa.ch (@set /a ".sa.mod+=1")
@goto :eof
  :sa.do
@call set ".sa.x=%%.sa.a[%~1]%%"
@for /f "tokens=1-3 delims=|" %%A in ("%.sa.x%|") do @set ".sa.v=%%A"&@set ".sa.u=%%B"&@set ".sa.p=%%C"
  @if "%.sa.v%" == "display" (@goto sa.display)
@call :sa.perm.map
  @if defined .sa.ic (@goto sa.do.icacls)
  @if "%.sa.v%" == "setowner" (@echo(%.sa.f% - /setowner needs icacls.exe>&2&@set /a ".sa.fail+=1"&@goto :eof)
  @if "%.sa.v%" == "grant" (@set .sa.cmd=cacls "%.sa.f%" /E /G "%.sa.u%:%.sa.cp%")
  @if "%.sa.v%" == "deny" (@set .sa.cmd=cacls "%.sa.f%" /E /D "%.sa.u%")
  @if "%.sa.v%" == "revoke" (@set .sa.cmd=cacls "%.sa.f%" /E /R "%.sa.u%")
@goto sa.do.run
  :sa.do.icacls
@set ".sa.un=%.sa.u%"
  @if /i "%.sa.u:~0,4%" == "S-1-" (@set ".sa.u=*%.sa.u%")
@for %%W in ("Everyone:S-1-1-0" "SYSTEM:S-1-5-18" "NT AUTHORITY\SYSTEM:S-1-5-18" "Authenticated Users:S-1-5-11" "NT AUTHORITY\Authenticated Users:S-1-5-11" "CREATOR OWNER:S-1-3-0" "Administrators:S-1-5-32-544" "BUILTIN\Administrators:S-1-5-32-544" "Users:S-1-5-32-545" "BUILTIN\Users:S-1-5-32-545" "Guests:S-1-5-32-546" "BUILTIN\Guests:S-1-5-32-546" "Power Users:S-1-5-32-547" "Backup Operators:S-1-5-32-551" "Remote Desktop Users:S-1-5-32-555") do @for /f "tokens=1* delims=:" %%A in (%%W) do @if /i "%%A" == "%.sa.u%" @set ".sa.u=*%%B"
  @if "%.sa.v%" == "grant" (@set .sa.cmd=icacls "%.sa.f%" /grant "%.sa.u%:%.sa.ip%")
  @if "%.sa.v%" == "deny" (@set .sa.cmd=icacls "%.sa.f%" /deny "%.sa.u%:%.sa.ip%")
  @if "%.sa.v%" == "revoke" (@set .sa.cmd=icacls "%.sa.f%" /remove "%.sa.u%")
  @if "%.sa.v%" == "setowner" (@set .sa.cmd=icacls "%.sa.f%" /setowner "%.sa.u%")
  :sa.do.run
  @if defined .sa.test (@echo(%.sa.f% : %.sa.v% %.sa.u% [testmode] %.sa.cmd%&@goto :eof)
  @if defined BANIX_DRYRUN (@echo(+ %.sa.cmd%&@set ".sa.ch=1"&@goto :eof)
@set ".sa.r=0"
  @if defined .sa.ic (@call "%WinDir%\System32\icacls.exe" %.sa.cmd:~7% >NUL 2>NUL&@call :sa.rc)
  @if NOT defined .sa.ic (@echo y| "%WinDir%\System32\cacls.exe" %.sa.cmd:~6% >NUL 2>NUL&@call :sa.rc)
  @if NOT "%.sa.r%" == "0" (@echo(%.sa.f% - %.sa.v% %.sa.u% failed>&2&@set /a ".sa.fail+=1"&@goto :eof)
@set ".sa.ch=1"
  @if defined .sa.quiet (@goto :eof)
  @if defined .sa.un (@set ".sa.u=%.sa.un%")
  @if "%.sa.v%" == "grant" (@echo(%.sa.f% : new ace for %.sa.u%)
  @if "%.sa.v%" == "deny" (@echo(%.sa.f% : new ace for %.sa.u%)
  @if "%.sa.v%" == "revoke" (@echo(%.sa.f% : delete Perm. ACE for %.sa.u%)
  @if "%.sa.v%" == "setowner" (@echo(%.sa.f% : new owner : %.sa.u%)
@goto :eof
  :sa.rc
@set ".sa.r=%ERRORLEVEL%"
@goto :eof

@rem sa.permMap(): S in env:.sa.ip .sa.cp
@rem   subinaclAccessLettersToIcaclsAndCacls(lettersIn.sa.p)
:sa.perm.map
@set ".sa.ip="&@set ".sa.cp=R"&@set ".sa.q=%.sa.p%"
  @if NOT defined .sa.q (@set ".sa.q=F")
  :sa.perm.map.loop
  @if NOT defined .sa.q (@goto sa.perm.map.end)
@set ".sa.c=%.sa.q:~0,1%"&@set ".sa.q=%.sa.q:~1%"
@for %%M in (F:F C:M R:R W:W X:X E:RX D:D P:WDAC O:WO) do @for /f "tokens=1,2 delims=:" %%A in ("%%M") do @if /i "%%A" == "%.sa.c%" @set ".sa.ip=%.sa.ip%,%%B"
@for %%M in (F:F C:C W:W) do @for /f "tokens=1,2 delims=:" %%A in ("%%M") do @if /i "%%A" == "%.sa.c%" @set ".sa.cp=%%B"
@goto sa.perm.map.loop
  :sa.perm.map.end
  @if defined .sa.ip (@set ".sa.ip=(%.sa.ip:~1%)")
@goto :eof

@rem sa.display(): void
@rem   printOwnerAndEntriesOfOneObject()
:sa.display
@echo(
@echo(+File %.sa.f%
@call :sa.owner
@echo(/owner             =%.sa.own%
@set ".sa.k=0"&@set ".sa.pre=%.sa.f% "
@for /f "delims=" %%L in ('@call "%WinDir%\System32\icacls.exe" "%.sa.f%" 2^>NUL') do @set ".sa.l=%%L"&@call :sa.count
@echo(/perm. ace count   =%.sa.k%
@for /f "delims=" %%L in ('@call "%WinDir%\System32\icacls.exe" "%.sa.f%" 2^>NUL') do @set ".sa.l=%%L"&@call :sa.ace
@goto :eof
  :sa.count
@call :sa.ace.text
  @if defined .sa.e (@set /a ".sa.k+=1")
@goto :eof
  :sa.ace.text
@set ".sa.e="
@call set ".sa.y=%%.sa.l:*%.sa.pre%=%%"
  @if NOT "%.sa.y%" == "%.sa.l%" (@set ".sa.l=%.sa.y%")
@for /f "tokens=*" %%T in ("%.sa.l%") do @set ".sa.l=%%T"
@set ".sa.y=%.sa.l::(=%"
  @if "%.sa.y%" == "%.sa.l%" (@goto :eof)
@set ".sa.e=%.sa.l%"
@goto :eof
  :sa.ace
@call :sa.ace.text
  @if NOT defined .sa.e (@goto :eof)
@for /f "tokens=1* delims=:" %%A in ("%.sa.e%") do @set ".sa.au=%%A"&@set ".sa.ar=%%B"
@for %%L in (a b c d e f g h i j k l m n o p q r s t u v w x y z) do @call set ".sa.au=%%.sa.au:%%L=%%L%%"
@set ".sa.ty=ACCESS_ALLOWED_ACE_TYPE-0x0"&@set ".sa.fl="&@set ".sa.acc=#"
@set ".sa.ar=%.sa.ar:)(= %"
@set ".sa.ar=%.sa.ar:(=%"
@set ".sa.ar=%.sa.ar:)=%"
@for %%T in (%.sa.ar:,= %) do @call :sa.ace.tok %%T
@echo(/pace =%.sa.au% 	%.sa.ty%
  @if defined .sa.fl (@for %%F in (%.sa.fl%) do @echo(	%%F)
@echo(	Type of access:
@echo(		%.sa.acc:~3%
@goto :eof
  :sa.ace.tok
  @if /i "%~1" == "DENY" (@set ".sa.ty=ACCESS_DENIED_ACE_TYPE-0x1"&@goto :eof)
  @if /i "%~1" == "I" (@set ".sa.fl=%.sa.fl% INHERITED_ACE-0x10"&@goto :eof)
  @if /i "%~1" == "OI" (@set ".sa.fl=%.sa.fl% OBJECT_INHERIT_ACE-0x1"&@goto :eof)
  @if /i "%~1" == "CI" (@set ".sa.fl=%.sa.fl% CONTAINER_INHERIT_ACE-0x2"&@goto :eof)
  @if /i "%~1" == "IO" (@set ".sa.fl=%.sa.fl% INHERIT_ONLY_ACE-0x8"&@goto :eof)
  @if /i "%~1" == "NP" (@set ".sa.fl=%.sa.fl% NO_PROPAGATE_INHERIT_ACE-0x4"&@goto :eof)
@set ".sa.n=%~1"
@for %%M in (F:Full_Control M:Change RX:Read_and_Execute R:Read W:Write D:Delete N:No_Access) do @for /f "tokens=1,2 delims=:" %%A in ("%%M") do @if /i "%%A" == "%~1" @set ".sa.n=%%B"
@set ".sa.acc=%.sa.acc%, %.sa.n:_= %"
@goto :eof

@rem sa.owner(): S in env:.sa.own
@rem   ownerOfObjectFromDirQ(pathIn.sa.f)
:sa.owner
@set ".sa.own=?"
@for %%F in ("%.sa.f%") do @set ".sa.nx=%%~nxF"&@set ".sa.dp=%%~dpF"
@set ".sa.ow="
  @if exist "%.sa.f%\" (@for /f "tokens=3*" %%A in ('@dir /q /a /-c "%.sa.f%\." 2^>NUL ^| "%WinDir%\System32\find.exe" "<DIR>"') do @if NOT defined .sa.ow @set ".sa.ow=%%A %%B")
  @if NOT exist "%.sa.f%\" (@for /f "tokens=3*" %%A in ('@dir /q /a /-c "%.sa.f%" 2^>NUL ^| "%WinDir%\System32\find.exe" /i "%.sa.nx%"') do @if NOT defined .sa.ow @set ".sa.ow=%%A %%B")
  @if NOT defined .sa.ow (@goto :eof)
@for /f "tokens=1*" %%A in ("%.sa.ow%") do @set ".sa.o1=%%A"&@set ".sa.ow=%%B"
  @if /i "%.sa.o1%" == "AM" (@for /f "tokens=1*" %%A in ("%.sa.ow%") do @set ".sa.ow=%%B")
  @if /i "%.sa.o1%" == "PM" (@for /f "tokens=1*" %%A in ("%.sa.ow%") do @set ".sa.ow=%%B")
@set ".sa.own=%.sa.ow:~0,23%"
@set ".sa.own=%.sa.own%#"
  :sa.owner.trim
  @if "%.sa.own:~-2%" == " #" (@set ".sa.own=%.sa.own:~0,-2%#"&@goto sa.owner.trim)
@set ".sa.own=%.sa.own:~0,-1%"
@for %%L in (a b c d e f g h i j k l m n o p q r s t u v w x y z) do @call set ".sa.own=%%.sa.own:%%L=%%L%%"
@set ".sa.ow="
@goto :eof

@rem sa.clean(): void
@rem   removeVariables()
:sa.clean
@for %%P in (argv[ argk[ .sa. .dt.) do @for /f "delims==" %%V in ('@set %%P 2^>NUL') do @set "%%V="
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
