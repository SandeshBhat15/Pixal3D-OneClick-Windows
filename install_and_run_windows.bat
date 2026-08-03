@echo off
setlocal EnableDelayedExpansion
title Pixal3D - Full Auto Installer ^& Launcher
color 0A
echo.
echo  =====================================================================
echo  =   Pixal3D - Full Auto 1-Click Installer ^& Web Studio Launcher    =
echo  =   Image to 3D Model (.GLB) on Windows                            =
echo  =====================================================================
echo.

:: ========================================================================
:: CONFIGURATION - All paths relative to this script's directory
:: ========================================================================
set "WORK_DIR=%~dp0"
cd /d "%WORK_DIR%"

set "ENV_DIR=%WORK_DIR%pixal3d_env"
set "PIP_CACHE=%WORK_DIR%pip_cache"
set "HF_CACHE=%WORK_DIR%hf_cache"
set "TOOLS_DIR=%WORK_DIR%tools"

set "PIP_CACHE_DIR=%PIP_CACHE%"
set "HF_HOME=%HF_CACHE%"
set "ATTN_BACKEND=sdpa"
set "OPENCV_IO_ENABLE_OPENEXR=1"
set "PYTORCH_CUDA_ALLOC_CONF=expandable_segments:True"
set "HF_HUB_DISABLE_SYMLINKS_WARNING=1"

mkdir "%PIP_CACHE%" 2>nul
mkdir "%HF_CACHE%" 2>nul
mkdir "%TOOLS_DIR%" 2>nul

set "ERRORS_FOUND=0"

:: ========================================================================
:: STEP 1: Check and Install Git
:: ========================================================================
echo [1/7] Checking Git...
git --version >nul 2>&1
if %errorlevel% neq 0 (
    echo        Git not found. Installing Git via winget...
    winget install --id Git.Git -e --accept-source-agreements --accept-package-agreements >nul 2>&1
    if !errorlevel! neq 0 (
        echo        [!] Winget failed. Downloading Git installer directly...
        powershell -Command "Invoke-WebRequest -Uri 'https://github.com/git-for-windows/git/releases/download/v2.47.1.windows.2/Git-2.47.1.2-64-bit.exe' -OutFile '%TOOLS_DIR%\git_installer.exe'"
        if exist "%TOOLS_DIR%\git_installer.exe" (
            echo        Running Git installer (silent)...
            "%TOOLS_DIR%\git_installer.exe" /VERYSILENT /NORESTART /NOCANCEL /SP- /CLOSEAPPLICATIONS /RESTARTAPPLICATIONS /COMPONENTS="icons,ext\reg\shellhere,assoc,assoc_sh"
        ) else (
            echo        [ERROR] Failed to download Git. Please install manually from https://git-scm.com
            set "ERRORS_FOUND=1"
        )
    )
    :: Refresh PATH
    set "PATH=%PATH%;C:\Program Files\Git\cmd;C:\Program Files\Git\bin"
    git --version >nul 2>&1
    if !errorlevel! equ 0 (
        echo        [OK] Git installed successfully.
    ) else (
        echo        [WARNING] Git may require a system restart to be on PATH.
        echo        Please restart your PC and run this script again if Git commands fail.
    )
) else (
    for /f "tokens=*" %%v in ('git --version') do echo        [OK] %%v
)

:: ========================================================================
:: STEP 2: Check and Install Python 3.12
:: ========================================================================
echo [2/7] Checking Python 3.12...
set "PY_CMD="

py -3.12 --version >nul 2>&1
if %errorlevel% equ 0 (
    set "PY_CMD=py -3.12"
    for /f "tokens=*" %%v in ('py -3.12 --version 2^>^&1') do echo        [OK] %%v
    goto :python_found
)

py -3.11 --version >nul 2>&1
if %errorlevel% equ 0 (
    set "PY_CMD=py -3.11"
    for /f "tokens=*" %%v in ('py -3.11 --version 2^>^&1') do echo        [OK] %%v ^(3.11 detected^)
    goto :python_found
)

py -3.10 --version >nul 2>&1
if %errorlevel% equ 0 (
    set "PY_CMD=py -3.10"
    for /f "tokens=*" %%v in ('py -3.10 --version 2^>^&1') do echo        [OK] %%v ^(3.10 detected^)
    goto :python_found
)

python --version >nul 2>&1
if %errorlevel% equ 0 (
    for /f "tokens=2" %%v in ('python --version 2^>^&1') do set "PYVER=%%v"
    echo        Found Python !PYVER!
    set "PY_CMD=python"
    goto :python_found
)

:: Python not found - install it
echo        Python not found. Installing Python 3.12 via winget...
winget install --id Python.Python.3.12 -e --accept-source-agreements --accept-package-agreements >nul 2>&1
if !errorlevel! neq 0 (
    echo        [!] Winget failed. Downloading Python 3.12 installer directly...
    powershell -Command "Invoke-WebRequest -Uri 'https://www.python.org/ftp/python/3.12.8/python-3.12.8-amd64.exe' -OutFile '%TOOLS_DIR%\python_installer.exe'"
    if exist "%TOOLS_DIR%\python_installer.exe" (
        echo        Running Python 3.12 installer (silent, adding to PATH)...
        "%TOOLS_DIR%\python_installer.exe" /quiet InstallAllUsers=1 PrependPath=1 Include_pip=1
    ) else (
        echo        [ERROR] Failed to download Python. Please install from https://python.org
        set "ERRORS_FOUND=1"
        goto :check_errors
    )
)
:: Refresh PATH for newly installed Python
set "PATH=%PATH%;%LOCALAPPDATA%\Programs\Python\Python312;%LOCALAPPDATA%\Programs\Python\Python312\Scripts;C:\Python312;C:\Python312\Scripts"
py -3.12 --version >nul 2>&1
if !errorlevel! equ 0 (
    set "PY_CMD=py -3.12"
    echo        [OK] Python 3.12 installed successfully.
) else (
    python --version >nul 2>&1
    if !errorlevel! equ 0 (
        set "PY_CMD=python"
        echo        [OK] Python installed successfully.
    ) else (
        echo        [ERROR] Python installation failed. Please restart your PC and try again.
        set "ERRORS_FOUND=1"
        goto :check_errors
    )
)

:python_found

:: ========================================================================
:: STEP 3: Check NVIDIA GPU Driver and CUDA
:: ========================================================================
echo [3/7] Checking NVIDIA GPU ^& CUDA...
nvidia-smi >nul 2>&1
if %errorlevel% neq 0 (
    echo        [ERROR] nvidia-smi not found!
    echo        Please install NVIDIA GPU drivers from https://www.nvidia.com/drivers
    echo        CUDA-capable NVIDIA GPU with latest drivers is required.
    set "ERRORS_FOUND=1"
    goto :check_errors
) else (
    for /f "tokens=*" %%g in ('nvidia-smi --query-gpu=name^,memory.total --format=csv^,noheader^,nounits 2^>nul') do (
        echo        [OK] GPU: %%g MB VRAM
    )
)

:: ========================================================================
:: STEP 4: Check Visual C++ Build Tools (needed for CUDA extension compilation)
:: ========================================================================
echo [4/7] Checking Visual C++ Build Tools...
set "HAS_MSVC=0"
where cl.exe >nul 2>&1
if %errorlevel% equ 0 set "HAS_MSVC=1"
if exist "C:\Program Files\Microsoft Visual Studio\2022\BuildTools\VC\Tools\MSVC" set "HAS_MSVC=1"
if exist "C:\Program Files\Microsoft Visual Studio\2022\Community\VC\Tools\MSVC" set "HAS_MSVC=1"
if exist "C:\Program Files (x86)\Microsoft Visual Studio\2019\BuildTools\VC\Tools\MSVC" set "HAS_MSVC=1"

if "%HAS_MSVC%"=="0" (
    echo        Visual C++ Build Tools not found. Installing via winget...
    winget install --id Microsoft.VisualStudio.2022.BuildTools -e --accept-source-agreements --accept-package-agreements --override "--quiet --wait --add Microsoft.VisualStudio.Workload.VCTools --includeRecommended" >nul 2>&1
    if !errorlevel! neq 0 (
        echo        [WARNING] Auto-install of Build Tools may have failed.
        echo        If CUDA extension compilation fails later, please install manually:
        echo        https://visualstudio.microsoft.com/visual-cpp-build-tools/
        echo        Select "Desktop development with C++" workload.
    ) else (
        echo        [OK] Visual C++ Build Tools installed.
    )
) else (
    echo        [OK] Visual C++ Build Tools found.
)

:: ========================================================================
:: STEP 5: Create Virtual Environment and Install Dependencies
:: ========================================================================
echo [5/7] Setting up Python environment...

if not exist "%ENV_DIR%\Scripts\python.exe" (
    echo        Creating virtual environment...
    %PY_CMD% -m venv "%ENV_DIR%"
    if !errorlevel! neq 0 (
        echo        [ERROR] Failed to create virtual environment.
        set "ERRORS_FOUND=1"
        goto :check_errors
    )
)

set "PYTHON_BIN=%ENV_DIR%\Scripts\python.exe"
set "PIP_BIN=%ENV_DIR%\Scripts\pip.exe"

:: Upgrade pip
"%PYTHON_BIN%" -m pip install --upgrade pip >nul 2>&1

:: Check if all dependencies are already installed
"%PYTHON_BIN%" -c "import torch, natten, spconv, flex_gemm, cumesh, o_voxel, utils3d, nvdiffrast, einops; print('OK')" >nul 2>&1
if %errorlevel% equ 0 (
    echo        [OK] All dependencies already installed.
    goto :deps_done
)

echo        Installing PyTorch with CUDA 12.4...
"%PIP_BIN%" install torch torchvision torchaudio --index-url https://download.pytorch.org/whl/cu124
if !errorlevel! neq 0 (
    echo        [ERROR] PyTorch installation failed. Check your internet connection.
    set "ERRORS_FOUND=1"
    goto :check_errors
)

echo        Installing Python packages from requirements.txt...
"%PIP_BIN%" install -r requirements.txt

echo        Installing additional packages (natten, spconv, einops, ninja)...
"%PIP_BIN%" install natten spconv-cu124 einops openexr ninja

echo        Installing triton-windows (compatible with PyTorch 2.6)...
"%PIP_BIN%" install triton-windows==3.2.0.post21 --force-reinstall --no-deps

echo        Installing nvdiffrast (NVIDIA Differentiable Rasterizer)...
"%PIP_BIN%" install git+https://github.com/NVlabs/nvdiffrast.git --no-build-isolation

echo        Installing utils3d...
"%PIP_BIN%" install --force-reinstall --no-deps https://github.com/LDYang694/Storages/releases/download/20260430/utils3d-0.0.2-py3-none-any.whl

:: ========================================================================
:: STEP 6: Clone and Build CUDA C++ Extensions
:: ========================================================================
echo [6/7] Building CUDA extensions...

:: Clone TRELLIS.2 if missing
if not exist "%WORK_DIR%TRELLIS.2" (
    echo        Cloning TRELLIS.2 (o-voxel backend)...
    git clone https://github.com/microsoft/TRELLIS.2.git "%WORK_DIR%TRELLIS.2"
    git -C "%WORK_DIR%TRELLIS.2" submodule update --init --recursive
)

:: Clone FlexGEMM if missing
if not exist "%WORK_DIR%FlexGEMM" (
    echo        Cloning FlexGEMM...
    git clone https://github.com/JeffreyXiang/FlexGEMM.git "%WORK_DIR%FlexGEMM"
)

:: Apply MSVC compatibility patches automatically
echo        Applying Windows MSVC compatibility patches...
"%PYTHON_BIN%" "%WORK_DIR%patches\apply_patches.py"

:: Build and install extensions
echo        Building FlexGEMM...
"%PIP_BIN%" install "%WORK_DIR%FlexGEMM" --no-build-isolation

echo        Building o_voxel...
"%PIP_BIN%" install "%WORK_DIR%TRELLIS.2\o-voxel" --no-build-isolation

:: Final verification
"%PYTHON_BIN%" -c "import torch, natten, spconv, flex_gemm, cumesh, o_voxel, utils3d, nvdiffrast, einops; print('ALL_OK')" >nul 2>&1
if %errorlevel% equ 0 (
    echo        [OK] All CUDA extensions built and verified!
) else (
    echo        [WARNING] Some extensions may not have compiled. The app will attempt to run anyway.
)

:deps_done

:: ========================================================================
:: CHECK FOR ERRORS
:: ========================================================================
:check_errors
if "%ERRORS_FOUND%"=="1" (
    echo.
    echo  =====================================================================
    echo  [!] Some prerequisites could not be installed automatically.
    echo  Please fix the errors above and run this script again.
    echo  =====================================================================
    pause
    exit /b 1
)

:: ========================================================================
:: STEP 7: Launch Pixal3D Web Studio
:: ========================================================================
echo.
echo  =====================================================================
echo  Select GPU Mode:
echo    [1] Low-VRAM Mode  (8GB - 12GB GPUs: RTX 3060/4060/3070)
echo    [2] High-VRAM Mode (16GB - 24GB+ GPUs: RTX 3090/4080/4090)
echo  =====================================================================
set /p VRAM_CHOICE="  Enter choice (1 or 2, default=1): "

echo.
echo  [7/7] Starting Pixal3D Web Studio...
echo         Open your browser to: http://localhost:7860
echo.

if "%VRAM_CHOICE%"=="2" (
    echo  Mode: High-VRAM ^(Max Performance^)
    set "LOW_VRAM=0"
    "%PYTHON_BIN%" app.py
) else (
    echo  Mode: Low-VRAM ^(Memory Optimized^)
    set "LOW_VRAM=1"
    "%PYTHON_BIN%" app.py --low_vram
)

pause
