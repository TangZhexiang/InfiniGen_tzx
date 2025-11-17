#!/bin/bash

# Environment check script for Figure 15 reproduction

echo "=== Figure 15 Environment Check ==="
echo ""

# Check CUDA
echo "1. Checking CUDA installation..."
if command -v nvcc &> /dev/null; then
    echo "   ✓ CUDA compiler found:"
    nvcc --version | grep "release"
    if [ -z "$CUDA_HOME" ]; then
        echo "   ⚠ CUDA_HOME is not set"
        echo "   Please run: export CUDA_HOME=/path/to/cuda"
    else
        echo "   ✓ CUDA_HOME = $CUDA_HOME"
    fi
else
    echo "   ✗ CUDA compiler (nvcc) not found"
    echo "   Please install CUDA toolkit"
fi

echo ""

# Check GPU
echo "2. Checking GPU availability..."
if command -v nvidia-smi &> /dev/null; then
    echo "   ✓ nvidia-smi found:"
    nvidia-smi --query-gpu=name,memory.total --format=csv,noheader
else
    echo "   ✗ nvidia-smi not found"
    echo "   This experiment requires an NVIDIA GPU"
fi

echo ""

# Check Python
echo "3. Checking Python version..."
if command -v python &> /dev/null; then
    PYTHON_VERSION=$(python --version 2>&1)
    echo "   ✓ $PYTHON_VERSION"
else
    echo "   ✗ Python not found"
fi

echo ""

# Check packages
echo "4. Checking required Python packages..."
for pkg in "torch" "transformers" "numpy" "infinigen" "flexgen"; do
    if python -c "import $pkg" 2>/dev/null; then
        VERSION=$(python -c "import $pkg; print($pkg.__version__ if hasattr($pkg, '__version__') else 'installed')" 2>/dev/null)
        echo "   ✓ $pkg ($VERSION)"
    else
        echo "   ✗ $pkg not installed"
    fi
done

echo ""

# Check input file
echo "5. Checking input data..."
if [ -f "pg19_firstbook.txt" ]; then
    SIZE=$(du -h pg19_firstbook.txt | cut -f1)
    echo "   ✓ pg19_firstbook.txt ($SIZE)"
else
    echo "   ✗ pg19_firstbook.txt not found"
fi

echo ""

# Estimate disk space
echo "6. Checking disk space..."
AVAILABLE=$(df -h . | awk 'NR==2 {print $4}')
echo "   Available: $AVAILABLE"
echo "   Note: OPT-13B model requires ~26GB download"

echo ""
echo "=== Environment Check Complete ==="
echo ""

# Final recommendation
if command -v nvidia-smi &> /dev/null && command -v nvcc &> /dev/null; then
    echo "✓ Environment appears ready for running experiments"
    echo "  To run: sh run.sh"
else
    echo "✗ Environment is NOT ready"
    echo "  Please install CUDA and ensure GPU is available"
fi
