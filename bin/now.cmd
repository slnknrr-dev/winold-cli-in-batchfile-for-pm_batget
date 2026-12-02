@rem now([text...]): N in env:ERRORLEVEL
@rem   printTimestampAndTextLikeResourceKitNow(text)
:now
  @if "%~1" == "/?" (@goto now.help)
@call "%~dp0..\..\.balib\dt\dt.cmd" :.dt.now
@call "%~dp0..\..\.balib\dt\dt.cmd" :.dt.ctime %.dt.n% %.dt.hms%
  @if "%~1" == "" (@echo(%.dt.ctime%) else (@echo(%.dt.ctime% -- %*)
@for /f "delims==" %%V in ('@set .dt. 2^>NUL') do @set "%%V="
@set "ERRORLEVEL=0"&@goto .std.err.out
  :now.help
@echo(Usage: now [text]
@echo(       Displays the current date and time followed by the optional text,
@echo(       for example to timestamp lines in a batch log.
@set "ERRORLEVEL=0"&@goto .std.err.out

@rem std.errOut(): N in env:ERRORLEVEL
@rem   returnFrozenErrorLevel()
:.std.err.out
  @set "ERRORLEVEL="&@call "%WinDir%\System32\cmd.exe" /D /K @exit /B %ERRORLEVEL%
