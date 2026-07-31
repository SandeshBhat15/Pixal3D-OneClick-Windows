@echo off
title Pixal3D Web Studio (12GB VRAM Mode)
echo ========================================================
echo   Launching Pixal3D (Optimized for 12GB VRAM)
echo ========================================================
echo.

set PIP_CACHE_DIR=H:\Sandesh\Antigravity project\pip_cache
set HF_HOME=H:\Sandesh\Antigravity project\hf_cache
set LOW_VRAM=1
set ATTN_BACKEND=sdpa
set OPENCV_IO_ENABLE_OPENEXR=1
set PYTORCH_CUDA_ALLOC_CONF=expandable_segments:True

cd /d "H:\Sandesh\Antigravity project\Pixal3D"

"H:\Sandesh\Antigravity project\pixal3d_env\Scripts\python.exe" app.py --low_vram

pause
