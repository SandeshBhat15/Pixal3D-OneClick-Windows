# Pixal3D — Windows 1-Click Installer (12GB VRAM Edition)

This repository is a pre-configured Windows release of **[TencentARC Pixal3D](https://github.com/TencentARC/Pixal3D)** optimized for mid-range GPUs (e.g. NVIDIA RTX 3060 12GB, RTX 4070 Ti 12GB).

---

## ⚡ 1-Click Setup & Launch for Windows

### Prerequisites
- **OS**: Windows 10 / 11 (64-bit)
- **GPU**: NVIDIA GPU with 12GB+ VRAM (RTX 3060 / 4060 / 4070 series)
- **Python**: Python 3.10, 3.11, or 3.12 installed ([Download Python](https://www.python.org/downloads/))
- **Git**: Installed ([Download Git](https://git-scm.com/downloads))

---

### Instructions

1. Clone or download this repository:
   ```cmd
   git clone https://github.com/SandeshBhat15/Pixal3D-OneClick-Windows.git
   cd Pixal3D-OneClick-Windows
   ```

2. Double-click **`install_and_run_windows.bat`**.

3. The 1-click script automatically:
   - Sets up the Python environment.
   - Installs PyTorch (CUDA 12.4), `spconv`, `natten`, `flex_gemm`, `o_voxel`, `cumesh`, `nvdiffrast`, and `einops`.
   - Patches C++ MSVC compiler compatibility fixes for Windows.
   - Replaces gated model restrictions (`RMBG-2.0`) with ungated, free open models (`ZhengPeng7/BiRefNet`).
   - Launches the Gradio web UI in **low-VRAM mode**.

4. Open your browser to:
   👉 **`http://localhost:7860/`**

---

## 🎨 Features & Fixes Included

- **12GB VRAM Low-VRAM Pipeline**: Lazy-loads models per generation stage to avoid Out-Of-Memory errors.
- **Ungated Background Removal**: Uses `ZhengPeng7/BiRefNet` so no HuggingFace login tokens are required.
- **Pre-Patched C++ Extensions**: Fixes MSVC template syntax (`reinterpret_cast`), float literal suffixes (`0.0`), and narrowing conversions (`size_t` to `int64_t`).

---

## 📄 License

MIT License — Built on top of [Pixal3D](https://github.com/TencentARC/Pixal3D) and [TRELLIS.2](https://github.com/microsoft/TRELLIS.2).
