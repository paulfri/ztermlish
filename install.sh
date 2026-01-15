#!/usr/bin/env bash
# ztermlish installer

set -e

# Determine source directory (where this script lives)
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Installation directories
INSTALL_DIR="${ZTERMLISH_HOME:-$HOME/.local/share/ztermlish}"
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/ztermlish"
BIN_DIR="$INSTALL_DIR/bin"
ZSH_DIR="$INSTALL_DIR/zsh"
MODEL_DIR="$INSTALL_DIR/models"

echo "Installing ztermlish..."
echo ""

# Create directories
echo "Creating directories..."
mkdir -p "$BIN_DIR" "$ZSH_DIR" "$CONFIG_DIR" "$MODEL_DIR"

# Copy files
echo "Copying files..."
cp "$SCRIPT_DIR/bin/ztermlishd" "$BIN_DIR/"
cp "$SCRIPT_DIR/bin/ztermlish-translate" "$BIN_DIR/"
cp "$SCRIPT_DIR/zsh/ztermlish.plugin.zsh" "$ZSH_DIR/"

# Copy config only if it doesn't exist (don't overwrite user customizations)
if [[ ! -f "$CONFIG_DIR/prompt.txt" ]]; then
    cp "$SCRIPT_DIR/config/prompt.txt" "$CONFIG_DIR/"
fi

# Make executables
chmod +x "$BIN_DIR/ztermlishd" "$BIN_DIR/ztermlish-translate"

# Generate default config if it doesn't exist
if [[ ! -f "$CONFIG_DIR/ztermlish.conf" ]]; then
    cat > "$CONFIG_DIR/ztermlish.conf" << EOF
# ztermlish configuration
# Uncomment and modify as needed

# Path to the GGUF model file
# ZTERMLISH_MODEL="$MODEL_DIR/qwen2.5-coder-3b-instruct-q4_k_m.gguf"

# Server port (default: 8787)
# ZTERMLISH_PORT=8787

# Context window size (default: 4096)
# ZTERMLISH_CONTEXT=4096

# Number of threads (default: 4)
# ZTERMLISH_THREADS=4
EOF
fi

echo ""
echo "Checking dependencies..."

# Check for llama-server
if command -v llama-server &>/dev/null; then
    echo "  [OK] llama-server found"
else
    echo "  [!!] llama-server not found"
    echo ""
    echo "  Install llama.cpp:"
    echo "    macOS:  brew install llama.cpp"
    echo "    Linux:  Build from source: https://github.com/ggml-org/llama.cpp"
    echo ""
fi

# Check for Python 3
if command -v python3 &>/dev/null; then
    echo "  [OK] python3 found"
else
    echo "  [!!] python3 not found - required for translation"
fi

# Check for model
if [[ -f "$MODEL_DIR/qwen2.5-coder-3b-instruct-q4_k_m.gguf" ]]; then
    echo "  [OK] Model already downloaded"
    MODEL_EXISTS=1
else
    echo "  [--] Model not found"
    MODEL_EXISTS=0
fi

echo ""

# Offer to download model
if [[ "$MODEL_EXISTS" -eq 0 ]]; then
    echo "Would you like to download the recommended model?"
    echo "  Model: Qwen2.5-Coder-3B-Instruct (Q4_K_M quantization)"
    echo "  Size:  ~2GB"
    echo ""
    read -p "Download model? [y/N] " -n 1 -r
    echo ""

    if [[ $REPLY =~ ^[Yy]$ ]]; then
        # Check for huggingface CLI (could be 'hf' or 'huggingface-cli')
        hf_cmd=""
        if command -v hf &>/dev/null; then
            hf_cmd="hf"
        elif command -v huggingface-cli &>/dev/null; then
            hf_cmd="huggingface-cli"
        fi

        if [[ -n "$hf_cmd" ]]; then
            echo ""
            echo "Downloading model (this may take a few minutes)..."
            "$hf_cmd" download Qwen/Qwen2.5-Coder-3B-Instruct-GGUF \
                qwen2.5-coder-3b-instruct-q4_k_m.gguf \
                --local-dir "$MODEL_DIR/"
            echo ""
            echo "Model downloaded successfully!"
        else
            echo ""
            echo "huggingface CLI not found (checked 'hf' and 'huggingface-cli')."
            echo ""
            echo "Install it with:"
            echo "  pip install huggingface_hub[cli]"
            echo ""
            echo "Then download the model manually:"
            echo "  hf download Qwen/Qwen2.5-Coder-3B-Instruct-GGUF \\"
            echo "      qwen2.5-coder-3b-instruct-q4_k_m.gguf \\"
            echo "      --local-dir $MODEL_DIR/"
        fi
    fi
fi

echo ""
echo "========================================"
echo "Installation complete!"
echo "========================================"
echo ""
echo "Add this line to your ~/.zshrc:"
echo ""
echo "  source $ZSH_DIR/ztermlish.plugin.zsh"
echo ""
echo "Then restart your shell or run:"
echo ""
echo "  source ~/.zshrc"
echo ""
echo "Usage:"
echo "  1. Type your termlish (mixed shell + English)"
echo "  2. Press Ctrl+P to translate"
echo "  3. Press Enter to accept, Esc to cancel, Ctrl+P to regenerate"
echo ""
echo "Example:"
echo "  $ find all python files modified today && zip them up"
echo "  [Ctrl+P]"
echo "  -> find . -name \"*.py\" -mtime 0 -exec zip python_files.zip {} +"
echo ""
