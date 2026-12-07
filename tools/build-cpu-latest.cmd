@echo off
rem Builds MinSync without extra features (what AutoRAG's installer runs) into engines\cpu-<version>.
rem Usage: build-cpu-latest.cmd 0.7.10
setlocal
set VER=%1
if "%VER%"=="" set VER=0.7.10
set ROOT=C:\Users\SSAFY\Desktop\autorag\engines
set VSCMD_SKIP_SENDTELEMETRY=1
call "C:\Program Files (x86)\Microsoft Visual Studio\2022\BuildTools\VC\Auxiliary\Build\vcvars64.bat" >nul 2>&1
set PROTOC=C:\Users\SSAFY\AppData\Local\Microsoft\WinGet\Packages\Google.Protobuf_Microsoft.Winget.Source_8wekyb3d8bbwe\bin\protoc.exe
set PATH=%USERPROFILE%\.cargo\bin;%PATH%
set CARGO_TARGET_DIR=%ROOT%\t

echo start %DATE% %TIME% > "%ROOT%\cpu-%VER%-status.txt"
cargo install minsync --version %VER% --locked --root "%ROOT%\cpu-%VER%" > "%ROOT%\build-cpu-%VER%.log" 2>&1
echo exit %ERRORLEVEL% %DATE% %TIME% >> "%ROOT%\cpu-%VER%-status.txt"
type "%ROOT%\cpu-%VER%-status.txt"
endlocal
