#!/bin/bash
# =================================================================================================
# Entrypoint script for solis development docker images
#
# This file automatically remap the docker's user GID/UID to match the host user
# =================================================================================================
set -e

HOST_UID=${HOST_UID:-1000}
HOST_GID=${HOST_GID:-1000}

# Only remap if the host user is NOT 1000:1000
if [ "$HOST_UID" != "1000" ] || [ "$HOST_GID" != "1000" ]; then
    groupmod -o -g "$HOST_GID" "${USERNAME}"
    usermod -o -u "$HOST_UID" "${USERNAME}"

    # Fix ownership of home directory and workspace (skipping read-only toolchain dirs)
    chown -R "$HOST_UID:$HOST_GID" "/home/${USERNAME}" /data/src
fi

# Ensure mounted SSH agent socket is readable by the user
if [ -S "$SSH_AUTH_SOCK" ]; then
    chown "$HOST_UID:$HOST_GID" "$SSH_AUTH_SOCK"
fi

# Drop from root to the user and execute the container command
exec gosu "${USERNAME}" "$@"
