@echo off
setlocal
chcp 65001 >nul
rem WorkBuddy's Bash tool exports NODE_OPTIONS with its safe-delete shim, which turns
rem fs.rmSync into a trash operation and fails on UNC paths. A claim can crash while
rem releasing its queue lock AFTER it has written claim.json. This helper needs plain
rem Node semantics for its own lock files.
set "NODE_OPTIONS="
rem The repo may live on a UNC share. cmd.exe cannot set a UNC directory as cwd
rem (cd /d silently falls back to C:\Windows), so resolve paths absolutely and pushd.
for %%I in ("%~dp0..") do set "GW_ROOT=%%~fI"
if not defined WORKBUDDY_BACKEND set "WORKBUDDY_BACKEND=desktop-queue"
if not defined WORKBUDDY_DB_FILE set "WORKBUDDY_DB_FILE=%GW_ROOT%\data\tasks.sqlite"
if not defined WORKBUDDY_RUNS_DIR set "WORKBUDDY_RUNS_DIR=%GW_ROOT%\data\runs"
if not defined WORKBUDDY_SERVICE_CONFIG set "WORKBUDDY_SERVICE_CONFIG=%GW_ROOT%\data\persistent-service.json"
pushd "%GW_ROOT%"
if defined WORKBUDDY_NODE_BIN (set "NODE_BIN=%WORKBUDDY_NODE_BIN%") else (set "NODE_BIN=node")
"%NODE_BIN%" "%GW_ROOT%\dist\desktop-worker-cli.js" %*
