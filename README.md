# Pixal3D — 1-Click Windows Studio

**Convert single 2D images into high-fidelity 3D models (.GLB) with 1-click setup on Windows.**

Supports both **Low-VRAM GPUs** (8GB - 12GB like RTX 3060) and **High-VRAM GPUs** (16GB - 24GB+ like RTX 3090 / 4080 / 4090).

---

## ⚡ 1-Click Setup & Launch

### Prerequisites
- **OS**: Windows 10 or Windows 11 (64-bit)
- **GPU**: NVIDIA GPU (8GB, 12GB, 16GB, or 24GB+ VRAM)
- **Python**: Python 3.10, 3.11, or 3.12 ([Download Python](https://www.python.org/downloads/))
- **Git**: Installed ([Download Git](https://git-scm.com/downloads))

---

### Instructions

1. Clone or download this repository:
   ```cmd
   git clone https://github.com/SandeshBhat15/Pixal3D-OneClick-Windows.git
   cd Pixal3D-OneClick-Windows
   ```

2. Double-click **`install_and_run_windows.bat`**.

   *The installer automatically sets up Python, compiles CUDA backends (`spconv`, `natten`, `flex_gemm`, `o_voxel`, `cumesh`, `nvdiffrast`), applies Windows C++ patches, and lets you choose between Low-VRAM (12GB) and High-VRAM (24GB+) modes.*

3. Open your web browser to:
   👉 **`http://localhost:7860/`**

---

## 🎛️ VRAM Launch Options

- **`start_pixal3d.bat`**: Launches in **Low-VRAM Mode** (8GB - 12GB VRAM cards like RTX 3060 / 4060). Loads model stages on demand to avoid OOM.
- **`start_pixal3d_high_vram.bat`**: Launches in **High-VRAM Mode** (16GB - 24GB+ VRAM cards like RTX 3090 / 4080 / 4090 / RTX 6000). Keeps all models loaded simultaneously in memory for maximum generation speed and ultra-high resolution (1536).

---

## 📄 License

MIT License — Based on [Pixal3D](https://github.com/TencentARC/Pixal3D) and [TRELLIS.2](https://github.com/microsoft/TRELLIS.2).
