# Pixal3D — 1-Click Windows Studio (12GB VRAM)

**Convert single 2D images into high-fidelity 3D models (.GLB) with 1-click setup on Windows.**

Optimized for NVIDIA GPUs with 12GB VRAM (RTX 3060 / 4060 / 4070 series).

---

## ⚡ 1-Click Setup & Launch

### Prerequisites
- **OS**: Windows 10 or Windows 11 (64-bit)
- **GPU**: NVIDIA GPU with 12GB+ VRAM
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

   *The installer automatically sets up Python, installs CUDA backends (`spconv`, `natten`, `flex_gemm`, `o_voxel`, `cumesh`, `nvdiffrast`), applies Windows C++ patches, and launches the studio.*

3. Open your web browser to:
   👉 **`http://localhost:7860/`**

---

## 📄 License

MIT License — Based on [Pixal3D](https://github.com/TencentARC/Pixal3D) and [TRELLIS.2](https://github.com/microsoft/TRELLIS.2).
