#!/bin/bash
# =================================================================================================
# Docker image publishing script
# =================================================================================================

function text.center()  {
    local -r text="${1:-}"
    local -r -i width="${2:-80}"
    local -r fill="${3:- }"

    local -i padding=$(( width - ${#text} ))
    local -i lpadding=$(( padding >> 1 ))

    perl -e "print '$fill' x $lpadding"
    echo "$text"
}
function text.line() {
    local -r fill="${1:-=}"
    local -i width="${2:-80}"

    perl -e "print '$fill' x $width"
    echo
}

# =================================================================================================

text.line
text.center "Docker image publishing script"
text.line

username="$USER"

# Parse arguments
PARSED=$(getopt --options="u:" --longoptions="username:" --name "$0" -- "$@") || exit 1
eval set -- "$PARSED"
while true; do
    case "$1" in
        -u|--username)
            username="$2"
            shift 2
            ;;
        --)
            shift
            break
            ;;
        *)
            echo "Unexpected parsing error" >&2
            exit 1
            ;;
    esac
done

# Get image to publish
docker_image="${1:-}"
readarray -t images <<< "$(docker images | cut -d " " -f 1)"
if [[ -z "$docker_image" ]]; then
    for (( image_idx = 0; image_idx < "${#images[@]}"; image_idx++)) do
        (( image_idx == 0 )) && continue
        [[ -z "${images[$image_idx]}" ]] && continue
        echo "  [$image_idx] ${images[$image_idx]}"
    done
    read -r -p "Image to publish> " docker_index
    docker_image="${images[$docker_index]}"
fi
[[ ! "${images[@]}" =~ $docker_image || -z "$docker_image" ]] && echo "Unknown docker image '$docker_image'" 1>&2 && exit 1
echo "Publishing image $docker_image"

# Get token from system keyring if it exists
if command -v secret-tool &>/dev/null; then
    token=$(secret-tool lookup service ghcr.io username "$username" 2>/dev/null)
fi

# Else save it to system keyring
if [[ -z "$token" ]]; then
    read -r -p "Github Token (Classic)> " token
    printf '%s' "$token" | secret-tool store --label="GHCR Docker Token" service ghcr.io username "$username"  2>/dev/null
fi


echo "$token" | docker login ghcr.io -u "$username" --password-stdin
docker push "$docker_image:latest"
docker logout ghcr.io
