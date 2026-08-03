"""
Pixal3D Windows MSVC Compatibility Patches
Automatically applies all C++ source code fixes required to compile
CUDA extensions with MSVC (Visual Studio) on Windows.

Patches applied:
1. FlexGEMM: Fix MSVC template syntax in sparse_neighbor_map.cu
2. o-voxel setup.py: Use MSVC-compatible compiler flags
3. o-voxel flexible_dual_grid.cpp: Remove GCC-only float literal suffixes
4. o-voxel filter_neighbor.cpp: Fix narrowing conversion errors
5. o-voxel filter_parent.cpp: Fix narrowing conversion errors
6. o-voxel svo.cpp: Fix narrowing conversion errors
"""

import os
import sys
import re

SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
WORK_DIR = os.path.dirname(SCRIPT_DIR)

def patch_file(filepath, replacements, description):
    """Apply text replacements to a file. Each replacement is (old, new)."""
    if not os.path.exists(filepath):
        print(f"  [SKIP] {description} - file not found: {filepath}")
        return False
    
    with open(filepath, 'r', encoding='utf-8', errors='replace') as f:
        content = f.read()
    
    original = content
    for old, new in replacements:
        content = content.replace(old, new)
    
    if content == original:
        print(f"  [OK]   {description} - already patched or not needed")
        return True
    
    with open(filepath, 'w', encoding='utf-8') as f:
        f.write(content)
    print(f"  [DONE] {description}")
    return True


def patch_flexgemm():
    """Fix MSVC template syntax error in FlexGEMM sparse_neighbor_map.cu"""
    filepath = os.path.join(WORK_DIR, "FlexGEMM", "flex_gemm", "kernels", "cuda", "spconv", "sparse_neighbor_map.cu")
    
    # The MSVC compiler can't resolve data_ptr<T>() on dependent template parameters.
    # Replace with reinterpret_cast<T*>(data_ptr())
    replacements = []
    
    # We need to handle the pattern: .data_ptr<SomeType>()
    # Replace all occurrences of .data_ptr<int32_t>() with reinterpret_cast
    if not os.path.exists(filepath):
        print("  [SKIP] FlexGEMM sparse_neighbor_map.cu - file not found")
        return
    
    with open(filepath, 'r', encoding='utf-8', errors='replace') as f:
        content = f.read()
    
    original = content
    
    # Fix data_ptr<T>() calls that MSVC can't resolve on dependent types
    # Pattern: variable.data_ptr<Type>()  ->  reinterpret_cast<Type*>(variable.data_ptr())
    content = re.sub(
        r'(\w+)\.data_ptr<(\w+)>\(\)',
        r'reinterpret_cast<\2*>(\1.data_ptr())',
        content
    )
    
    if content == original:
        print("  [OK]   FlexGEMM sparse_neighbor_map.cu - already patched")
    else:
        with open(filepath, 'w', encoding='utf-8') as f:
            f.write(content)
        print("  [DONE] FlexGEMM sparse_neighbor_map.cu - MSVC template fix applied")


def patch_ovoxel_setup():
    """Fix o-voxel setup.py to use MSVC-compatible compiler flags on Windows."""
    filepath = os.path.join(WORK_DIR, "TRELLIS.2", "o-voxel", "setup.py")
    if not os.path.exists(filepath):
        print("  [SKIP] o-voxel setup.py - file not found")
        return
    
    with open(filepath, 'r', encoding='utf-8', errors='replace') as f:
        content = f.read()
    
    # Check if already patched
    if 'sys.platform' in content and '/O2' in content:
        print("  [OK]   o-voxel setup.py - already patched")
        return
    
    # Add sys import if missing
    if 'import sys' not in content:
        content = 'import sys\n' + content
    
    # Replace GCC flags with platform-conditional flags
    content = content.replace(
        "extra_compile_args={'cxx': ['-O3', '-std=c++17']",
        "extra_compile_args={'cxx': ['/O2', '/std:c++17', '/EHsc'] if sys.platform == 'win32' else ['-O3', '-std=c++17']"
    )
    
    # Also handle if flags are in a different format
    content = content.replace(
        "'-O3', '-std=c++17'",
        "'/O2', '/std:c++17', '/EHsc'] if sys.platform == 'win32' else ['-O3', '-std=c++17'"
    ) if "'/O2'" not in content else content
    
    with open(filepath, 'w', encoding='utf-8') as f:
        f.write(content)
    print("  [DONE] o-voxel setup.py - MSVC compiler flags applied")


def patch_ovoxel_float_literals():
    """Remove GCC-only 'd' suffix on float literals in flexible_dual_grid.cpp."""
    filepath = os.path.join(WORK_DIR, "TRELLIS.2", "o-voxel", "src", "convert", "flexible_dual_grid.cpp")
    patch_file(filepath, [
        ('1e-6d', '1e-6'),
        ('0.0d', '0.0'),
    ], "o-voxel flexible_dual_grid.cpp - float literal suffixes")


def patch_ovoxel_narrowing():
    """Fix narrowing conversion errors (size_t -> int64_t) in o-voxel source files."""
    
    # filter_neighbor.cpp
    filepath = os.path.join(WORK_DIR, "TRELLIS.2", "o-voxel", "src", "io", "filter_neighbor.cpp")
    if os.path.exists(filepath):
        with open(filepath, 'r', encoding='utf-8', errors='replace') as f:
            content = f.read()
        original = content
        # Replace size_t N, C declarations with int64_t
        content = content.replace('size_t N = ', 'int64_t N = ')
        content = content.replace('size_t C = ', 'int64_t C = ')
        if content != original:
            with open(filepath, 'w', encoding='utf-8') as f:
                f.write(content)
            print("  [DONE] o-voxel filter_neighbor.cpp - narrowing conversion fix")
        else:
            print("  [OK]   o-voxel filter_neighbor.cpp - already patched")
    
    # filter_parent.cpp
    filepath = os.path.join(WORK_DIR, "TRELLIS.2", "o-voxel", "src", "io", "filter_parent.cpp")
    if os.path.exists(filepath):
        with open(filepath, 'r', encoding='utf-8', errors='replace') as f:
            content = f.read()
        original = content
        content = content.replace('size_t N_leaf = ', 'int64_t N_leaf = ')
        content = content.replace('size_t N_node = ', 'int64_t N_node = ')
        content = content.replace('size_t C = ', 'int64_t C = ')
        if content != original:
            with open(filepath, 'w', encoding='utf-8') as f:
                f.write(content)
            print("  [DONE] o-voxel filter_parent.cpp - narrowing conversion fix")
        else:
            print("  [OK]   o-voxel filter_parent.cpp - already patched")
    
    # svo.cpp - static_cast for torch::from_blob shape
    filepath = os.path.join(WORK_DIR, "TRELLIS.2", "o-voxel", "src", "io", "svo.cpp")
    if os.path.exists(filepath):
        with open(filepath, 'r', encoding='utf-8', errors='replace') as f:
            content = f.read()
        original = content
        # Add static_cast<int64_t> around .size() calls in from_blob shapes
        content = re.sub(
            r'(torch::from_blob\([^,]+,\s*\{)\s*([\w.]+)\.size\(\)\s*(\})',
            r'\1static_cast<int64_t>(\2.size())\3',
            content
        )
        if content != original:
            with open(filepath, 'w', encoding='utf-8') as f:
                f.write(content)
            print("  [DONE] o-voxel svo.cpp - static_cast narrowing fix")
        else:
            print("  [OK]   o-voxel svo.cpp - already patched")


def main():
    print("=" * 60)
    print("Pixal3D Windows MSVC Compatibility Patcher")
    print("=" * 60)
    print()
    
    print("[FlexGEMM Patches]")
    patch_flexgemm()
    print()
    
    print("[o-voxel Patches]")
    patch_ovoxel_setup()
    patch_ovoxel_float_literals()
    patch_ovoxel_narrowing()
    print()
    
    print("All patches applied successfully!")
    print()


if __name__ == "__main__":
    main()
