@echo off
rem Builds MinSync 0.7.6 with CUDA and with MKL into separate folders.
rem Does not touch the existing AutoRAG / MinSync CPU install.
setlocal
set ROOT=C:\Users\SSAFY\Desktop\autorag\engines
if not exist "%ROOT%" mkdir "%ROOT%"
set VSCMD_SKIP_SENDTELEMETRY=1
call "C:\Program Files (x86)\Microsoft Visual Studio\2022\BuildTools\VC\Auxiliary\Build\vcvars64.bat" >nul 2>&1
set CUDA_PATH=C:\Program Files\NVIDIA GPU Computing Toolkit\CUDA\v12.9
set PROTOC=C:\Users\SSAFY\AppData\Local\Microsoft\WinGet\Packages\Google.Protobuf_Microsoft.Winget.Source_8wekyb3d8bbwe\bin\protoc.exe
set PATH=%USERPROFILE%\.cargo\bin;%CUDA_PATH%\bin;%PATH%
set CARGO_TARGET_DIR=%ROOT%\t

echo === cuda : start %TIME%
echo start %DATE% %TIME% > "%ROOT%\cuda-status.txt"
cargo install minsync --version 0.7.6 --locked --features cuda --root "%ROOT%\cuda" > "%ROOT%\build-cuda.log" 2>&1
echo exit %ERRORLEVEL% %DATE% %TIME% >> "%ROOT%\cuda-status.txt"
echo === cuda : done %TIME%

echo === mkl : start %TIME%
echo start %DATE% %TIME% > "%ROOT%\mkl-status.txt"
cargo install minsync --version 0.7.6 --locked --features mkl --root "%ROOT%\mkl" > "%ROOT%\build-mkl.log" 2>&1
echo exit %ERRORLEVEL% %DATE% %TIME% >> "%ROOT%\mkl-status.txt"
echo === mkl : done %TIME%

echo ALL-BUILDS-FINISHED
endlocal
