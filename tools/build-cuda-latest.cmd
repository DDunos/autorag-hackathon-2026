@echo off
rem Builds MinSync with CUDA into engines\cuda-<version>. AutoRAG main needs MinSync 0.7.9 or newer.
rem Usage: build-cuda-latest.cmd 0.7.10
rem Does not touch the existing AutoRAG / MinSync CPU install.
setlocal
set VER=%1
if "%VER%"=="" set VER=0.7.10
set ROOT=C:\Users\SSAFY\Desktop\autorag\engines
set VSCMD_SKIP_SENDTELEMETRY=1
call "C:\Program Files (x86)\Microsoft Visual Studio\2022\BuildTools\VC\Auxiliary\Build\vcvars64.bat" >nul 2>&1
set CUDA_PATH=C:\Program Files\NVIDIA GPU Computing Toolkit\CUDA\v12.9
set PROTOC=C:\Users\SSAFY\AppData\Local\Microsoft\WinGet\Packages\Google.Protobuf_Microsoft.Winget.Source_8wekyb3d8bbwe\bin\protoc.exe
set PATH=%USERPROFILE%\.cargo\bin;%CUDA_PATH%\bin;%PATH%
set CARGO_TARGET_DIR=%ROOT%\t

echo start %DATE% %TIME% > "%ROOT%\cuda-%VER%-status.txt"
cargo install minsync --version %VER% --locked --features cuda --root "%ROOT%\cuda-%VER%" > "%ROOT%\build-cuda-%VER%.log" 2>&1
echo exit %ERRORLEVEL% %DATE% %TIME% >> "%ROOT%\cuda-%VER%-status.txt"
type "%ROOT%\cuda-%VER%-status.txt"
endlocal
