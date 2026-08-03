# Pixal3D — 1-Click Windows Studio

**Convert single 2D images into high-fidelity 3D models (.GLB) with 1-click setup on Windows.**

Supports NVIDIA GPUs with 8GB, 12GB, 16GB, or 24GB+ VRAM.

---

## ⚡ 1-Click Setup & Launch

### What You Need
- **OS**: Windows 10 or Windows 11 (64-bit)
- **GPU**: Any NVIDIA GPU with 8GB+ VRAM

**Everything else is installed automatically** — Python, Git, Visual C++ Build Tools, PyTorch, CUDA backends, and model weights.

---

### Instructions

1. [Download this repository](https://github.com/SandeshBhat15/Pixal3D-OneClick-Windows/archive/refs/heads/main.zip) and extract it, or clone via Git:
   ```cmd
   git clone https://github.com/SandeshBhat15/Pixal3D-OneClick-Windows.git
   cd Pixal3D-OneClick-Windows
   ```

2. Double-click **`install_and_run_windows.bat`**.

   The installer automatically:
   - ✅ Installs **Git** (if missing)
   - ✅ Installs **Python 3.12** (if missing)
   - ✅ Checks **NVIDIA GPU drivers**
   - ✅ Installs **Visual C++ Build Tools** (if missing)
   - ✅ Sets up Python environment with **PyTorch CUDA 12.4**
   - ✅ Compiles CUDA extensions (`spconv`, `natten`, `flex_gemm`, `o_voxel`, `cumesh`, `nvdiffrast`)
   - ✅ Applies all Windows MSVC compatibility patches automatically
   - ✅ Downloads model weights (~25 GB, first run only)
   - ✅ Launches the web studio

3. Open your browser to:
   👉 **`http://localhost:7860/`**

---

## 🎛️ GPU Modes

On launch, you are asked to select your GPU mode:

| Mode | VRAM | GPUs | Description |
|------|------|------|-------------|
| **Low-VRAM** | 8GB - 12GB | RTX 3060, 4060, 3070 | Loads models on demand per stage |
| **High-VRAM** | 16GB - 24GB+ | RTX 3090, 4080, 4090 | Keeps all models in memory for max speed |

Both modes support **1536 High Quality** resolution by default.

---

## 🔧 Quick Launch Scripts (After First Install)

- **`start_pixal3d.bat`** — Low-VRAM Mode (8GB - 12GB)
- **`start_pixal3d_high_vram.bat`** — High-VRAM Mode (16GB+)

---

## 📄 License

MIT License — Based on [Pixal3D](https://github.com/TencentARC/Pixal3D) and [TRELLIS.2](https://github.com/microsoft/TRELLIS.2).
