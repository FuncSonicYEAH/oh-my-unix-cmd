@ECHO OFF
REM oh my unix cmd plugin: suggest
REM Fish-style interactive command-line hints.
REM
REM Requires cmd built with the "lsuggest" editing support (see the cmd
REM project); without it this plugin simply has no effect.
REM
REM   OMUC_SUGGEST=on   the most recent history command that starts with
REM                     what you have typed is shown dimmed after the
REM                     cursor; press Right or Ctrl+F to accept it.
REM   OMUC_CHECK=on     the first word is painted green when it names an
REM                     existing command (builtin, PATH program or file)
REM                     and red when the command is not found.
REM
REM Set either variable below to "off" to disable that feature while the
REM plugin stays enabled.

SET "OMUC_SUGGEST=on"
SET "OMUC_CHECK=on"
