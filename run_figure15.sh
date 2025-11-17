#!/bin/bash

# Quick start script for reproducing Figure 15
# This script provides a guided workflow for running the Figure 15 experiments

set -e  # Exit on error

echo "================================================"
echo "  InfiniGen Figure 15 Reproduction Script"
echo "================================================"
echo ""

# Color codes for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${GREEN}✓${NC} $1"
}

print_error() {
    echo -e "${RED}✗${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}⚠${NC} $1"
}

# Check if we're in the right directory
if [ ! -f "README.md" ] || [ ! -d "speedup" ]; then
    print_error "Please run this script from the InfiniGen_tzx root directory"
    exit 1
fi

print_status "Found InfiniGen_tzx repository"
echo ""

# Step 1: Check environment
echo "Step 1: Checking environment..."
echo "================================"
cd speedup/scripts/figure15

if [ -f "check_env.sh" ]; then
    bash check_env.sh
    CHECK_RESULT=$?
else
    print_warning "Environment check script not found, proceeding anyway..."
    CHECK_RESULT=0
fi

echo ""

# Ask user if they want to continue
if [ $CHECK_RESULT -ne 0 ]; then
    print_warning "Environment check reported issues"
fi

read -p "Do you want to continue with the experiment? (y/n) " -n 1 -r
echo ""

if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    print_error "Experiment cancelled by user"
    exit 1
fi

echo ""

# Step 2: Verify packages
echo "Step 2: Verifying Python packages..."
echo "====================================="

MISSING_PKGS=()

for pkg in "torch" "transformers" "numpy" "infinigen" "flexgen"; do
    if python -c "import $pkg" 2>/dev/null; then
        print_status "$pkg is installed"
    else
        print_error "$pkg is NOT installed"
        MISSING_PKGS+=($pkg)
    fi
done

if [ ${#MISSING_PKGS[@]} -gt 0 ]; then
    print_error "Missing packages: ${MISSING_PKGS[*]}"
    print_warning "Please run: cd speedup && sh install.sh"
    exit 1
fi

echo ""

# Step 3: Set CUDA_HOME
echo "Step 3: CUDA Configuration..."
echo "=============================="

if [ -z "$CUDA_HOME" ]; then
    print_warning "CUDA_HOME is not set"

    # Try to find CUDA
    POSSIBLE_CUDA_PATHS=(
        "/usr/local/cuda"
        "/usr/local/cuda-12.0"
        "/usr/local/cuda-11.0"
        "/opt/cuda"
    )

    for path in "${POSSIBLE_CUDA_PATHS[@]}"; do
        if [ -d "$path" ]; then
            print_status "Found CUDA at: $path"
            export CUDA_HOME=$path
            print_status "Set CUDA_HOME=$CUDA_HOME"
            break
        fi
    done

    if [ -z "$CUDA_HOME" ]; then
        print_error "Could not find CUDA installation"
        print_warning "Please set CUDA_HOME manually: export CUDA_HOME=/path/to/cuda"
        exit 1
    fi
else
    print_status "CUDA_HOME is set to: $CUDA_HOME"
fi

echo ""

# Step 4: Estimate time
echo "Step 4: Time Estimate..."
echo "========================"
print_warning "This experiment will take approximately 220 minutes (3.7 hours)"
print_warning "Make sure you have:"
echo "  - Stable power supply"
echo "  - Sufficient cooling for GPU"
echo "  - At least 50GB free disk space (for model downloads)"
echo ""

read -p "Ready to start the experiment? (y/n) " -n 1 -r
echo ""

if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    print_error "Experiment cancelled by user"
    exit 1
fi

echo ""

# Step 5: Run experiment
echo "Step 5: Running Figure 15 Experiments..."
echo "========================================="
print_status "Starting at: $(date)"
echo ""

START_TIME=$(date +%s)

# Run the main script
sh run.sh

END_TIME=$(date +%s)
DURATION=$((END_TIME - START_TIME))
HOURS=$((DURATION / 3600))
MINUTES=$(((DURATION % 3600) / 60))
SECONDS=$((DURATION % 60))

echo ""
print_status "Experiment completed at: $(date)"
print_status "Total time: ${HOURS}h ${MINUTES}m ${SECONDS}s"
echo ""

# Step 6: Summary
echo "Step 6: Summary..."
echo "=================="
print_status "Figure 15 experiments completed successfully!"
echo ""
echo "The output contains latency measurements for:"
echo "  - UVM baseline and UVM+H2O"
echo "  - FlexGen original, int4, H2O, and InfiniGen"
echo "  - Batch sizes: 4, 8, 12, 16, 20"
echo ""
print_status "You can now analyze the results to reproduce Figure 15"
echo ""
echo "================================================"
