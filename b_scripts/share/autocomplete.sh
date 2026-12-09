#!/bin/bash
# =================================================================================================
# Autocompletion for solis command
# =================================================================================================

# Parse the available projects from the CMakelists
function solis.get_projects() {
    local -a cmakelists
    readarray -t cmakelists <<< "$(find "${SRC_DIR}" -maxdepth 2 -name "CMakeLists.txt" )"

    for file in "${cmakelists[@]}"; do
        # Parse project line
        grep -Poa "^project\([\w.+]+" "$file" | sed "s/project(//g"
    done
}

function solis.__complete() {
    local cur="${COMP_WORDS[COMP_CWORD]}"

    case $COMP_CWORD in
        1)
            candidates=("make" "build" "install")
            mapfile -t COMPREPLY < <(compgen -W "${candidates[*]}" -- "${cur}")
            ;;
        2)
            local -a projects
            mapfile -t projects < <(solis.get_projects)
            mapfile -t COMPREPLY < <(compgen -W "${projects[*]}" -- "${cur}")
            ;;
    esac
}

complete -F solis.__complete solis