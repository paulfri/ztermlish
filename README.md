# ztermlish

A zsh plugin that translates "termlish" — a mix of shell commands and plain English — into executable shell commands using a local LLM.

## Examples

```
$ tar xzvf this whole directory && scp to gcs://sonora-shared (make sure it's globally readable)
[Ctrl+P]
→ tar czvf archive.tar.gz . && gsutil -m cp archive.tar.gz gs://sonora-shared/ && gsutil acl ch -u AllUsers:R gs://sonora-shared/archive.tar.gz

$ find all python files modified today && zip them up
[Ctrl+P]
→ find . -name "*.py" -mtime 0 -exec zip python_files.zip {} +

$ git diff but only show file names
[Ctrl+P]
→ git diff --name-only
```

## Requirements

- zsh
- Python 3.8+
- [llama.cpp](https://github.com/ggml-org/llama.cpp) (`brew install llama.cpp` on macOS)

## Installation

```bash
git clone https://github.com/yourusername/ztermlish.git
cd ztermlish
./install.sh
```

The installer will:
1. Copy files to `~/.local/share/ztermlish/`
2. Optionally download the recommended model (~2GB)
3. Generate config at `~/.config/ztermlish/`

Then add to your `~/.zshrc`:

```bash
source ~/.local/share/ztermlish/zsh/ztermlish.plugin.zsh
```

## Usage

1. Type your termlish (mixed shell + English)
2. Press **Ctrl+P** to translate
3. Review the preview:
   - **Enter** — Accept and replace
   - **Esc** — Cancel
   - **Ctrl+P** — Regenerate

## Configuration

Edit `~/.config/ztermlish/ztermlish.conf`:

```bash
# Path to GGUF model
ZTERMLISH_MODEL="~/.local/share/ztermlish/models/qwen2.5-coder-3b-instruct-q4_k_m.gguf"

# Server port (default: 8787)
ZTERMLISH_PORT=8787

# Context window size
ZTERMLISH_CONTEXT=4096
```

Change the keybinding in your `.zshrc` before sourcing the plugin:

```bash
ZTERMLISH_KEYBIND="^T"  # Use Ctrl+T instead
source ~/.local/share/ztermlish/zsh/ztermlish.plugin.zsh
```

## Model

The default model is [Qwen2.5-Coder-3B-Instruct](https://huggingface.co/Qwen/Qwen2.5-Coder-3B-Instruct-GGUF) (Q4_K_M quantization, ~2GB).

To use a different model:

```bash
# Download
hf download TheBloke/CodeLlama-7B-Instruct-GGUF codellama-7b-instruct.Q4_K_M.gguf \
    --local-dir ~/.local/share/ztermlish/models/

# Configure
echo 'ZTERMLISH_MODEL="~/.local/share/ztermlish/models/codellama-7b-instruct.Q4_K_M.gguf"' \
    >> ~/.config/ztermlish/ztermlish.conf

# Restart daemon
~/.local/share/ztermlish/bin/ztermlishd restart
```

## Daemon Management

```bash
~/.local/share/ztermlish/bin/ztermlishd status   # Check if running
~/.local/share/ztermlish/bin/ztermlishd start    # Start daemon
~/.local/share/ztermlish/bin/ztermlishd stop     # Stop daemon
~/.local/share/ztermlish/bin/ztermlishd restart  # Restart daemon
```

## Customizing the Prompt

Edit `~/.config/ztermlish/prompt.txt` to customize how the LLM interprets termlish. The default prompt includes examples and rules for translation.

## License

MIT
