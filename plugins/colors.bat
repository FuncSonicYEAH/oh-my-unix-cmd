@ECHO OFF
REM oh my unix cmd plugin: colors
REM Refreshes the ANSI colour variables for PROMPT strings.
REM They are defined by lib\core.bat by default; this plugin exists so
REM you can customise them (edit this file) and toggle them on/off.

SET "OMUC_RESET=$E[0m"
SET "OMUC_FG_BLACK=$E[30m"
SET "OMUC_FG_RED=$E[31m"
SET "OMUC_FG_GREEN=$E[32m"
SET "OMUC_FG_YELLOW=$E[33m"
SET "OMUC_FG_BLUE=$E[34m"
SET "OMUC_FG_MAGENTA=$E[35m"
SET "OMUC_FG_CYAN=$E[36m"
SET "OMUC_FG_WHITE=$E[37m"
SET "OMUC_BOLD=$E[1m"
SET "OMUC_DIM=$E[2m"
