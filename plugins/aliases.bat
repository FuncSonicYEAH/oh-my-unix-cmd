@ECHO OFF
REM oh my unix cmd plugin: aliases
REM Convenient DOSKEY macros (command aliases).
REM Use "DOSKEY name=command $*" to add your own.

DOSKEY ll=ls -l $*
DOSKEY la=ls -la $*
DOSKEY lh=ls -lh $*
DOSKEY lt=ls -lt $*
DOSKEY g=git $*
DOSKEY gs=git status $*
DOSKEY gd=git diff $*
DOSKEY gl=git log --oneline $*
DOSKEY gp=git push $*
DOSKEY gpl=git pull $*
