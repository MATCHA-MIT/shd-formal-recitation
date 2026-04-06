confirm_and_run() {
    read -p "Run '$*'? [Y/n] " answer
    case "$answer" in
        [nN]|[nN][oO]) echo "Skipped." ;;
        *) eval "$*" ;;
    esac
}

confirm_and_run pip3 install typer
confirm_and_run curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs \| sh -s -- -y --default-toolchain nightly
confirm_and_run make ric3
confirm_and_run make aigerlib
