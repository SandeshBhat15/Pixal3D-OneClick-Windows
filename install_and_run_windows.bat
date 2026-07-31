@echo off
title Pixal3D Windows 1-Click Installer & Launcher
echo ======================================================================
echo    Pixal3D Windows 1-Click Installer & Web Studio Launcher
echo ======================================================================
echo.

set WORK_DIR=%~dp0
cd /d "%WORK_DIR%"

set ENV_DIR=%WORK_DIR%pixal3d_env
set PIP_CACHE=%WORK_DIR%pip_cache
set HF_CACHE=%WORK_DIR%hf_cache

set PIP_CACHE_DIR=%PIP_CACHE%
set HF_HOME=%HF_CACHE%
set ATTN_BACKEND=sdpa
set OPENCV_IO_ENABLE_OPENEXR=1
set PYTORCH_CUDA_ALLOC_CONF=expandable_segments:True

:: 1. Check Python
echo [1/5] Checking Python installation...
py -3.12 --version >nul 2>&1
if %errorlevel% equ 0 (
    set PY_CMD=py -3.12
) else (
    py -3.10 --version >nul 2>&1
    if %errorlevel% equ 0 (
        set PY_CMD=py -3.10
    ) else (
        python --version >nul 2>&1
        if %errorlevel% equ 0 (
            set PY_CMD=python
        ) else (
            echo ERROR: Python 3.10+ is required. Please install Python 3.12 from python.org.
            pause
            exit /b 1
        )
    )
)

:: 2. Create Virtual Environment
if not exist "%ENV_DIR%\Scripts\python.exe" (
    echo [2/5] Creating virtual environment in %ENV_DIR%...
    %PY_CMD% -m venv "%ENV_DIR%"
)

set PYTHON_BIN=%ENV_DIR%\Scripts\python.exe
set PIP_BIN=%ENV_DIR%\Scripts\pip.exe

:: 3. Check and Install Dependencies
echo [3/5] Verifying dependencies...
"%PYTHON_BIN%" -c "import torch, natten, spconv, flex_gemm, cumesh, o_voxel, utils3d, nvdiffrast, einops" >nul 2>&1
if %errorlevel% neq 0 (
    echo Installing core PyTorch CUDA 12.4...
    "%PIP_BIN%" install torch torchvision torchaudio --index-url https://download.pytorch.org/whl/cu124
    
    echo Installing base requirements...
    "%PIP_BIN%" install -r requirements.txt
    "%PIP_BIN%" install natten spconv-cu124 einops ninja
    "%PIP_BIN%" install triton-windows==3.2.0.post21 --force-reinstall --no-deps
    "%PIP_BIN%" install git+https://github.com/NVlabs/nvdiffrast.git --no-build-isolation
    "%PIP_BIN%" install --force-reinstall --no-deps https://github.com/LDYang694/Storages/releases/download/20260430/utils3d-0.0.2-py3-none-any.whl

    :: Build custom extensions if missing
    if not exist "%WORK_DIR%TRELLIS.2" (
        echo Cloning TRELLIS.2 for o-voxel backend...
        git clone https://github.com/microsoft/TRELLIS.2.git "%WORK_DIR%TRELLIS.2"
        git -C "%WORK_DIR%TRELLIS.2" submodule update --init --recursive
    )
    if not exist "%WORK_DIR%FlexGEMM" (
        echo Cloning FlexGEMM...
        git clone https://github.com/JeffreyXiang/FlexGEMM.git "%WORK_DIR%FlexGEMM"
    )
    echo Building CUDA extensions (FlexGEMM, o_voxel, cumesh)...
    "%PIP_BIN%" install "%WORK_DIR%FlexGEMM" --no-build-isolation
    "%PIP_BIN%" install "%WORK_DIR%TRELLIS.2\o-voxel" --no-build-isolation
)

echo [4/5] Environment is ready!
echo.
echo ======================================================================
echo Select GPU Mode:
echo   [1] Low-VRAM Mode  (Recommended for 8GB - 12GB GPUs like RTX 3060)
echo   [2] High-VRAM Mode (Recommended for 16GB - 24GB+ GPUs for max speed)
echo ======================================================================
set /p VRAM_CHOICE="Enter choice (1 or 2, default=1): "

if "%VRAM_CHOICE%"=="2" (
    echo Launching in High-VRAM Mode (Max Performance)...
    set LOW_VRAM=0
    "%PYTHON_BIN%" app.py
) else (
    echo Launching in Low-VRAM Mode (12GB Optimized)...
    set LOW_VRAM=1
    "%PYTHON_BIN%" app.py --low_vram
)

pause
