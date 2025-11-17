# Figure 15 Reproduction Guide

## Overview
Figure 15 evaluates the performance of different KV cache management schemes (UVM, UVM+H2O, FlexGen variants) across varying batch sizes (4, 8, 12, 16, 20).

## Requirements
- NVIDIA GPU with CUDA support (RTX A6000 or similar recommended)
- CUDA toolkit installed
- Python 3.9+
- Required packages (installed via `sh install.sh` in speedup directory)

## Estimated Runtime
- **220 minutes** on NVIDIA RTX A6000 GPU with 48GB memory

## What the Script Does

### Part 1: UVM-based Experiments
Tests unified virtual memory approaches:
- `uvm`: Baseline UVM implementation
- `uvm_h2o`: UVM with H2O (Heavy-Hitter Oracle) optimization

Configuration:
- Model: OPT-like (5120 embed dim, 40 layers, 40 heads)
- Batch sizes: 4, 8, 12, 16, 20
- Prompt length: 1920 tokens
- Generation length: 128 tokens

### Part 2: FlexGen-based Experiments
Tests FlexGen framework with different optimizations:
- `original`: Baseline FlexGen
- `int4`: 4-bit quantization for KV cache
- `h2o`: Heavy-Hitter Oracle eviction
- `infinigen`: InfiniGen prefetching strategy

Configuration:
- Model: OPT-13B
- Offloading: 100% weights to CPU, 100% KV cache to CPU
- Batch sizes: 4, 8, 12, 16, 20
- Prompt length: 1920 tokens
- Generation length: 128 tokens
- Input text: pg19_firstbook.txt

## How to Run

### Prerequisites
1. Set CUDA_HOME environment variable:
```bash
export CUDA_HOME=/path/to/cuda  # e.g., /usr/local/cuda
```

2. Ensure GPU is available:
```bash
nvidia-smi
```

### Run the Experiment
```bash
cd /home/user/InfiniGen_tzx/speedup/scripts/figure15
sh run.sh
```

### Run Individual Components

#### UVM experiments only:
```bash
UVM_PATH=../../uvm
export LD_LIBRARY_PATH=$PWD:$LD_LIBRARY_PATH

# Compile allocator
g++ $UVM_PATH/allocate.cpp -o allocate.so --shared -fPIC -I$CUDA_HOME/include

# Run UVM baseline
for BSZ in 4 8 12 16 20; do
    python $UVM_PATH/transformer.py --embed_dim 5120 --ffn_dim 20480 --enable_bias --n_head 40 --do_layer_norm_before --n_layer 40 --bsz $BSZ --prompt_len 1920 --gen_len 128 --runs 1
done

# Run UVM+H2O
for BSZ in 4 8 12 16 20; do
    python $UVM_PATH/transformer.py --embed_dim 5120 --ffn_dim 20480 --enable_bias --n_head 40 --do_layer_norm_before --n_layer 40 --bsz $BSZ --prompt_len 1920 --gen_len 128 --runs 1 --is_h2o --h2o_ratio 0.2
done

rm allocate.so
```

#### FlexGen experiments only:
```bash
FLEXGEN_PATH=../../flexgen

# Run for each scheme
for SCHEME in original int4 h2o infinigen; do
    # Set up symbolic links
    rm -f $FLEXGEN_PATH/flexgen/flex_opt.py
    rm -f $FLEXGEN_PATH/flexgen/pytorch_backend.py

    if [ "$SCHEME" = "int4" ]; then
        ln -s ../original/flex_opt.py $FLEXGEN_PATH/flexgen/flex_opt.py
        ln -s ../original/pytorch_backend.py $FLEXGEN_PATH/flexgen/pytorch_backend.py
    else
        ln -s ../$SCHEME/flex_opt.py $FLEXGEN_PATH/flexgen/flex_opt.py
        ln -s ../$SCHEME/pytorch_backend.py $FLEXGEN_PATH/flexgen/pytorch_backend.py
    fi

    # Run experiments
    for BSZ in 4 8 12 16 20; do
        CMD="--model huggingface/opt-13b --percent 100 0 0 100 100 0 --overlap false --gpu-batch-size $BSZ --num-gpu-batches 1 --prompt-len 1920 --gen-len 128 --warmup-input-path pg19_firstbook.txt --test-input-path pg19_firstbook.txt"

        if [ "$SCHEME" = "int4" ]; then
            CMD="$CMD --compress-cache"
        elif [ "$SCHEME" = "h2o" ]; then
            CMD="$CMD --max-num-kv 409 --hh-ratio 0.1 --hh-all"
        elif [ "$SCHEME" = "infinigen" ]; then
            CMD="$CMD --alpha 4 --partial-weight-ratio 0.2 --max-num-kv 409"
        fi

        python -m flexgen.flex_opt $CMD
    done
done
```

## Output
The script will output latency measurements for each configuration. These results correspond to Figure 15 in the paper, showing throughput comparison across different batch sizes.

## Troubleshooting

### No CUDA/GPU
- Error: `nvidia-smi: command not found` or CUDA errors
- Solution: This experiment requires an NVIDIA GPU. Cannot run on CPU-only systems.

### CUDA_HOME not set
- Error: Compilation failures when building allocate.so
- Solution: `export CUDA_HOME=/usr/local/cuda` (adjust path as needed)

### Out of memory
- Error: CUDA out of memory
- Solution: Reduce batch sizes or use a GPU with more memory

### Model download issues
- Error: Cannot download OPT-13B model
- Solution: Ensure internet connection and HuggingFace access. May need to accept model license.

## Expected Results
Figure 15 compares the normalized throughput of different KV cache management schemes as batch size increases. InfiniGen should show better throughput scaling compared to baseline approaches, especially at larger batch sizes.
