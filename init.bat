@ECHO OFF
REM oh my unix cmd - framework bootstrap
REM
REM Executed by the user AutoRun hook (~/.cmd/autorun.bat), or manually:
REM   cmd /c "%HOME%\.oh-my-unix-cmd\init.bat"
REM
REM NOTE: this shell executes batch files one line at a time and does not
REM assemble multi-line (...) blocks, so every statement below is a single
REM line.

IF NOT DEFINED OMUC_HOME SET "OMUC_HOME=%~dp0"

IF EXIST "%OMUC_HOME%config.bat" CALL "%OMUC_HOME%config.bat"

CALL "%OMUC_HOME%lib\core.bat"

IF DEFINED OMUC_THEME IF EXIST "%OMUC_HOME%themes/%OMUC_THEME%.bat" CALL "%OMUC_HOME%themes/%OMUC_THEME%.bat"

FOR %%P IN (%OMUC_PLUGINS%) DO IF EXIST "%OMUC_HOME%plugins/%%P.bat" CALL "%OMUC_HOME%plugins/%%P.bat"

REM Provide an in-session "reload" that re-runs this bootstrap.  DOSKEY
REM macro values are expanded from the variables at definition time, so the
REM stored command already contains the absolute path to init.bat.
DOSKEY reload=CALL "%OMUC_HOME%init.bat"
