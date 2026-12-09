#!/bin/bash

function update_prompt() {
    # Get project folder if any
    local project_name=""
    if [[ "$PWD/" =~ "/data/src/"*  ]]; then
        project_name="${PWD##/data/src/}"
        project_name="${project_name%%/*}"
    fi

    # 2. Get Git branch and status if inside a repo
    local git_branch=""
    local git_dirty=0
    if git rev-parse --is-inside-work-tree &>/dev/null; then
        git_branch=$(git symbolic-ref --short HEAD 2>/dev/null || git rev-parse --short HEAD 2>/dev/null)
        # Check for uncommitted changes (staged, unstaged, or untracked)
        if [[ -n $(git status --porcelain 2>/dev/null) ]]; then
            git_dirty=1
        fi
    fi

    # Powerline arrow character (requires a Nerd Font or Powerline font)
    local -r sep=$(printf '\xee\x82\xb0')

    # Segment 1: Project
    local seg1="\[\e[1;37;44m\] ${PROJECT:-SOLIS}${project_name:+ | $project_name} "
    local trans1="\[\e[0;34;47m\]${sep}"

    # Segment 2: User@host
    local seg2="\[\e[0;30;47m\] \u@\h "
    local trans2="\[\e[0;37;106m\]${sep}"

    # Segment 3: Current directory
    local seg3="\[\e[1;37;106m\] \w "

    # Segment 4: Git Branch
    local git_part=""
    if [[ -n "$git_branch" ]]; then
        if [[ $git_dirty -eq 1 ]]; then
            # Dirty repo: Magenta background (45)
            git_part="\[\e[0;96;45m\]${sep}\[\e[1;37;45m\]  ${git_branch} * \[\e[0;35;49m\]${sep}"
        else
            # Clean repo: Green background (42)
            git_part="\[\e[0;96;42m\]${sep}\[\e[0;30;42m\]  ${git_branch} \[\e[0;32;49m\]${sep}"
        fi
    else
        # Not a git repo: End straight from Blue (34)
        git_part="\[\e[0;96;49m\]${sep}"
    fi

    # Segment 5: prompt character ($ or #)
    local prompt_char="\\$"
    if [[ "$(id -u)" -eq 0 || "$USER" == "root" ]]; then
        prompt_char="#"
    fi

    PS1="${seg1}${trans1}${seg2}${trans2}${seg3}${git_part}\[\e[0m\]\n${prompt_char} "
}
PROMPT_COMMAND=update_prompt

# shellcheck source=./share/autocomplete.sh
source "/usr/share/solis/autocomplete.sh" || true