#!/bin/bash
cd "$(dirname "$0")"

echo ""
echo "========================================"
echo "  Autonomous Coding Agent"
echo "========================================"
echo ""

# Check if Codex CLI is installed
if ! command -v codex &> /dev/null; then
    echo "[ERROR] Codex CLI not found"
    echo ""
    echo "Please install Codex CLI first:"
    echo "  https://platform.openai.com/docs/codex/cli"
    echo ""
    echo "Then run this script again."
    exit 1
fi

echo "[OK] Codex CLI found"

# Check if user has credentials
CODEX_CREDS="$HOME/.codex/.credentials.json"
if [ -f "$CODEX_CREDS" ]; then
    echo "[OK] Codex credentials found"
elif [ -n "$OPENAI_API_KEY" ]; then
    echo "[OK] OPENAI_API_KEY found"
else
    echo "[!] Not authenticated with Codex"
    echo ""
    echo "Set OPENAI_API_KEY or run 'codex login' to authenticate."
    echo "Codex CLI will open a browser window to sign in."
    echo ""
    read -p "Would you like to run 'codex login' now? (y/n): " LOGIN_CHOICE

    if [[ "$LOGIN_CHOICE" =~ ^[Yy]$ ]]; then
        echo ""
        echo "Running 'codex login'..."
        echo "Complete the login in your browser, then return here."
        echo ""
        codex login

        # Check if login succeeded
        if [ -f "$CODEX_CREDS" ] || [ -n "$OPENAI_API_KEY" ]; then
            echo ""
            echo "[OK] Login successful!"
        else
            echo ""
            echo "[ERROR] Login failed or was cancelled."
            echo "Please try again."
            exit 1
        fi
    else
        echo ""
        echo "Please set OPENAI_API_KEY or run 'codex login' manually, then try again."
        exit 1
    fi
fi

echo ""

# Check if venv exists, create if not
if [ ! -d "venv" ]; then
    echo "Creating virtual environment..."
    python3 -m venv venv
fi

# Activate the virtual environment
source venv/bin/activate

# Install dependencies
echo "Installing dependencies..."
pip install -r requirements.txt --quiet

# Run the app
python start.py
