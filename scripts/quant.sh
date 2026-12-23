# Run a command in the quant Python environment, from the current folder.
# uv builds the environment on first use, from the versions pinned in quant/uv.lock.
export UV_PROJECT_ENVIRONMENT="$HOME/.local/share/quant/venv"

case "${1:-}" in
  '' | -h | --help | help)
    cat <<'EOF'
quant lab              open JupyterLab in this folder
quant python FILE.py   run a script
quant COMMAND ...      run any other command in the quant environment
EOF
    ;;
  lab)
    shift
    exec uv run --frozen --project "$HOME/repos/jc-mac-config/quant" jupyter lab "$@"
    ;;
  *) exec uv run --frozen --project "$HOME/repos/jc-mac-config/quant" -- "$@" ;;
esac
