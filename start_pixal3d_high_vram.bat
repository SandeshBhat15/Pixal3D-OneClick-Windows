@echo off
title Pixal3D Web Studio (High-VRAM Mode 16GB-24GB+)
echo ========================================================
echo   Launching Pixal3D (High-VRAM Mode - Max Speed)
echo ========================================================
echo.

set PIP_CACHE_DIR=H:\Sandesh\Antigravity project\pip_cache
set HF_HOME=H:\Sandesh\Antigravity project\hf_cache
set LOW_VRAM=0
set ATTN_BACKEND=sdpa
set OPENCV_IO_ENABLE_OPENEXR=1
set PYTORCH_CUDA_ALLOC_CONF=expandable_segments:True

cd /d "H:\Sandesh\Antigravity project\Pixal3D"

"H:\Sandesh\Antigravity project\pixal3d_env\Scripts\python.exe" app.py

pause
