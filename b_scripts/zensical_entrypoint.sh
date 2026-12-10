#!/bin/sh
# =================================================================================================
# Custom entrypoint for zensical building
# =================================================================================================

# Symlink data
ln -s /src/docs /docs/docs
ln -s /src/zensical.toml /docs/zensical.toml

cd /docs || exit 1

case "${1:-}" in
    "serve")
        # Zensical serve may crash because of "address already in use", so relaunch it in this case
        while true; do
            zensical serve --dev-addr=0.0.0.0:8000 2>&1 | grep -v "os error 98"
            echo "Zensical exited, restarting in 0.5s..."
            sleep 0.5
        done
        ;;
    "build")
        zensical build
        ;;
    *)
        echo "Unknown action '${1:-}'"
        ;;
esac