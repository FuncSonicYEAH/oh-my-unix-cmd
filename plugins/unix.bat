@ECHO OFF
REM oh my unix cmd plugin: unix
REM A few unix-shell conveniences on top of cmd.

DOSKEY ..=cd .. $*
DOSKEY ...=cd ../.. $*
DOSKEY ....=cd ../../.. $*
DOSKEY home=cd %HOME% $*
DOSKEY e=echo $*
