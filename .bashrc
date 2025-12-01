# ===== Shyam's Atomic Single-Line Prompt (Git Bash) =====
# - Primary capsule: bash | user | folder | git
# - Node / Python / Java / RAM / Time / Exec capsules
# - High-contrast colors, single corner color
# - Single decorative line + second line for input

RESET="\[\e[0m\]"

# -------------------------
# Background colors
# -------------------------
BG_PRIMARY="\[\e[48;2;15;23;42m\]"        # deep slate
BG_NODE="\[\e[48;2;22;163;74m\]"          # green
BG_PY="\[\e[48;2;37;99;235m\]"            # blue
BG_JAVA="\[\e[48;2;234;88;12m\]"          # orange
BG_RAM="\[\e[48;2;109;40;217m\]"          # purple
BG_TIME="\[\e[48;2;8;145;178m\]"          # cyan
BG_EXEC="\[\e[48;2;34;197;94m\]"          # teal

# -------------------------
# Foreground colors
# -------------------------
FG_WHITE="\[\e[38;2;248;250;252m\]"       # near white
FG_SOFT="\[\e[38;2;148;163;184m\]"        # soft gray for separators

# Accents inside primary capsule
FG_ACCENT_TERM="\[\e[38;2;56;189;248m\]"  # cyan
FG_ACCENT_USER="\[\e[38;2;244;114;182m\]" # pink
FG_ACCENT_DIR="\[\e[38;2;251;191;36m\]"   # amber
FG_ACCENT_GIT="\[\e[38;2;74;222;128m\]"   # green

# Capsule text colors
FG_NODE_TEXT="\[\e[38;2;240;253;244m\]"
FG_PY_TEXT="\[\e[38;2;219;234;254m\]"
FG_JAVA_TEXT="\[\e[38;2;255;247;237m\]"
FG_RAM_TEXT="\[\e[38;2;237;233;254m\]"
FG_TIME_TEXT="\[\e[38;2;224;242;254m\]"
FG_EXEC_TEXT="\[\e[38;2;240;253;250m\]"

# Status colors
FG_STATUS_OK="\[\e[38;2;34;197;94m\]"
FG_STATUS_ERR="\[\e[38;2;248;113;113m\]"

# One nice corner color for all capsules (light sky blue)
FG_CORNER="\[\e[38;2;191;219;254m\]"

# Rounded edges (drawn with FG color only)
SEP_L=""
SEP_R=""

# Icons (Nerd Font)
ICON_TERM=""
ICON_USER=""
ICON_FOLDER=""
ICON_GIT=""
ICON_PENCIL=""
ICON_CHECK=""
ICON_NODE=""
ICON_PY=""
ICON_JAVA=""
ICON_RAM=""
ICON_TIME=""
ICON_EXEC=""

# Separator between capsules
SEP_BETWEEN="${FG_SOFT} ┆⋆┆ ${RESET}"

# --------------------------------------------------------
# PRIMARY capsule: bash | user | folder | git
# --------------------------------------------------------
__primary_segment() {
    local u="${USERNAME:-$USER}"
    [ -z "$u" ] && u="user"

    # Current directory only
    local dir="${PWD##*/}"
    [ -z "$dir" ] && dir="/"

    # Git info
    local git_txt=""
    if git rev-parse --is-inside-work-tree &>/dev/null; then
        local branch dirty staged
        branch=$(git symbolic-ref --short HEAD 2>/dev/null || git rev-parse --short HEAD 2>/dev/null)

        if ! git diff --quiet --ignore-submodules -- 2>/dev/null; then
            dirty=" ${ICON_PENCIL}"
        fi
        if ! git diff --cached --quiet --ignore-submodules -- 2>/dev/null; then
            staged=" ${ICON_CHECK}"
        fi

        git_txt=" ${FG_SOFT}• ${FG_ACCENT_GIT}${ICON_GIT}${FG_WHITE} ${branch}${dirty}${staged}"
    fi

    # Single combined capsule
    printf "%b" "${FG_CORNER}${SEP_L}${BG_PRIMARY}${FG_WHITE} \
${FG_ACCENT_TERM}${ICON_TERM}${FG_WHITE} bash ${FG_SOFT}• \
${FG_ACCENT_USER}${ICON_USER}${FG_WHITE} ${u} ${FG_SOFT}• \
${FG_ACCENT_DIR}${ICON_FOLDER}${FG_WHITE} ${dir}${git_txt} \
${RESET}${FG_CORNER}${SEP_R}${RESET}"
}

# --------------------------------------------------------
# Node capsule
# --------------------------------------------------------
__node_segment() {
    command -v node >/dev/null 2>&1 || return
    local ver
    ver=$(node -v 2>/dev/null)
    printf "%b" "${FG_CORNER}${SEP_L}${BG_NODE}${FG_NODE_TEXT} ${ICON_NODE} ${ver} ${RESET}${FG_CORNER}${SEP_R}${RESET}"
}

# --------------------------------------------------------
# Python capsule
# --------------------------------------------------------
__python_segment() {
    local py ver
    if command -v python3 >/dev/null 2>&1; then
        py="python3"
    elif command -v python >/dev/null 2>&1; then
        py="python"
    else
        return
    fi
    ver=$($py -V 2>&1 | awk '{print $2}')
    printf "%b" "${FG_CORNER}${SEP_L}${BG_PY}${FG_PY_TEXT} ${ICON_PY} ${ver} ${RESET}${FG_CORNER}${SEP_R}${RESET}"
}

# --------------------------------------------------------
# Java capsule
# --------------------------------------------------------
__java_segment() {
    command -v java >/dev/null 2>&1 || return
    local ver
    ver=$(java -version 2>&1 | awk -F '"' '/version/ {print $2; exit}')
    printf "%b" "${FG_CORNER}${SEP_L}${BG_JAVA}${FG_JAVA_TEXT} ${ICON_JAVA} ${ver} ${RESET}${FG_CORNER}${SEP_R}${RESET}"
}

# --------------------------------------------------------
# RAM capsule (WMIC, fully safe)
# --------------------------------------------------------
__ram_segment() {
    command -v wmic >/dev/null 2>&1 || return

    local info total_kb free_kb used_kb used_gb total_gb percent

    # Capture stdout, silence stderr
    info=$(wmic OS get FreePhysicalMemory,TotalVisibleMemorySize /Value 2>/dev/null | tr -d '\r')

    total_kb=$(echo "$info" | awk -F= '/TotalVisibleMemorySize/ {print $2}')
    free_kb=$(echo  "$info" | awk -F= '/FreePhysicalMemory/ {print $2}')

    # Ensure numeric
    if ! [[ "$total_kb" =~ ^[0-9]+$ ]] || ! [[ "$free_kb" =~ ^[0-9]+$ ]]; then
        return
    fi

    # Avoid division by zero
    if [ "$total_kb" -eq 0 ]; then
        return
    fi

    used_kb=$(( total_kb - free_kb ))
    used_gb=$(( used_kb / 1048576 ))
    total_gb=$(( total_kb / 1048576 ))
    percent=$(( used_kb * 100 / total_kb ))

    printf "%b" "${FG_CORNER}${SEP_L}${BG_RAM}${FG_RAM_TEXT} ${ICON_RAM} ${used_gb}/${total_gb} GB (${percent}%%) ${RESET}${FG_CORNER}${SEP_R}${RESET}"
}

# --------------------------------------------------------
# Time capsule
# --------------------------------------------------------
__time_segment() {
    local t
    t=$(date "+%d,%H:%M")
    printf "%b" "${FG_CORNER}${SEP_L}${BG_TIME}${FG_TIME_TEXT} ${ICON_TIME} ${t} ${RESET}${FG_CORNER}${SEP_R}${RESET}"
}

# --------------------------------------------------------
# Exec-time capsule
# --------------------------------------------------------
__timer_start=${SECONDS:-0}
__last_cmd=""

__update_exec_time() {
    local now diff
    now=$SECONDS
    diff=$(( now - __timer_start ))
    if [ "$diff" -gt 0 ]; then
        __last_cmd="${diff}s"
    else
        __last_cmd=""
    fi
    __timer_start=$SECONDS
}

__exec_segment() {
    [ -z "$__last_cmd" ] && return
    printf "%b" "${FG_CORNER}${SEP_L}${BG_EXEC}${FG_EXEC_TEXT} ${ICON_EXEC} ${__last_cmd} ${RESET}${FG_CORNER}${SEP_R}${RESET}"
}

# --------------------------------------------------------
# Build the prompt
# --------------------------------------------------------
__build_prompt() {
    local exit="$1"
    __update_exec_time

    local LINE=""
    LINE="$(__primary_segment)"
    LINE+="${SEP_BETWEEN}$(__node_segment)"
    LINE+="${SEP_BETWEEN}$(__python_segment)"
    LINE+="${SEP_BETWEEN}$(__java_segment)"
    LINE+="${SEP_BETWEEN}$(__time_segment)"
    LINE+="${SEP_BETWEEN}$(__exec_segment)"

    local status_symbol
    if [ "$exit" -eq 0 ]; then
        status_symbol="${FG_STATUS_OK}❯${RESET}"
    else
        status_symbol="${FG_STATUS_ERR}❯ (${exit})${RESET}"
    fi

    # First line = design, second line = where you type
    PS1="${LINE}\n${status_symbol} "
}

PROMPT_COMMAND='__build_prompt $?'

# ===============================
#        GIT ALIASES (Shyam)
# ===============================

alias g='git'
alias ga='git add'
alias gaa='git add --all'
alias gam='git am'
alias gama='git am --abort'
alias gamc='git am --continue'
alias gams='git am --skip'
alias gamscp='git am --show-current-patch'
alias gap='git apply'
alias gapa='git add --patch'
alias gapt='git apply --3way'
alias gau='git add --update'
alias gav='git add --verbose'
alias gb='git branch'
alias gbD='git branch --delete --force'
alias gba='git branch --all'
alias gbd='git branch --delete'
alias gbg='LANG=C git branch -vv | grep ": gone\]"'
alias gbgD='LANG=C git branch --no-color -vv | grep ": gone\]" | cut -c 3- | awk '\''{print $1}'\'' | xargs git branch -D'
alias gbgd='LANG=C git branch --no-color -vv | grep ": gone\]" | cut -c 3- | awk '\''{print $1}'\'' | xargs git branch -d'
alias gbl='git blame -w'
alias gbm='git branch --move'
alias gbnm='git branch --no-merged'
alias gbr='git branch --remote'
alias gbs='git bisect'
alias gbsb='git bisect bad'
alias gbsg='git bisect good'
alias gbsn='git bisect new'
alias gbso='git bisect old'
alias gbsr='git bisect reset'
alias gbss='git bisect start'
alias gc='git commit --verbose'
alias gcB='git checkout -B'
alias gca='git commit --verbose --all'
alias gcam='git commit --all --message'
alias gcas='git commit --all --signoff'
alias gcasm='git commit --all --signoff --message'
alias gcb='git checkout -b'
alias gcf='git config --list'
alias gcfu='git commit --fixup'
alias gcl='git clone --recurse-submodules'
alias gclean='git clean --interactive -d'
alias gclf='git clone --recursive --shallow-submodules --filter=blob:none --also-filter-submodules'
alias gcm='git checkout $(git_main_branch)'
alias gcmsg='git commit --message'
alias gcn='git commit --verbose --no-edit'
alias gco='git checkout'
alias gcor='git checkout --recurse-submodules'
alias gcount='git shortlog --summary --numbered'
alias gcp='git cherry-pick'
alias gcpa='git cherry-pick --abort'
alias gcpc='git cherry-pick --continue'
alias gcs='git commit --gpg-sign'
alias gcsm='git commit --signoff --message'
alias gcss='git commit --gpg-sign --signoff'
alias gcssm='git commit --gpg-sign --signoff --message'
alias gd='git diff'
alias gdca='git diff --cached'
alias gdct='git describe --tags $(git rev-list --tags --max-count=1)'
alias gdcw='git diff --cached --word-diff'
alias gds='git diff --staged'
alias gdt='git diff-tree --no-commit-id --name-only -r'
alias gdup='git diff @{upstream}'
alias gdw='git diff --word-diff'
alias gf='git fetch'
alias gfa='git fetch --all --tags --prune --jobs=10'
alias gfg='git ls-files | grep'
alias gfo='git fetch origin'
alias gg='git gui citool'
alias gga='git gui citool --amend'
alias ggpull='git pull origin "$(git_current_branch)"'
alias ggpush='git push origin "$(git_current_branch)"'
alias ggsup='git branch --set-upstream-to=origin/$(git_current_branch)'
alias ghh='git help'
alias gignore='git update-index --assume-unchanged'
alias gignored='git ls-files -v | grep "^[[:lower:]]"'
alias gk='\gitk --all --branches &!'
alias gke='\gitk --all $(git log --walk-reflogs --pretty=%h) &!'
alias gl='git pull'
alias glg='git log --stat'
alias glgg='git log --graph'
alias glgga='git log --graph --decorate --all'
alias glgm='git log --graph --max-count=10'
alias glgp='git log --stat --patch'
alias glo='git log --oneline --decorate'
alias glod='git log --graph --pretty="%Cred%h%Creset -%C(auto)%d%Creset %s %Cgreen(%ad) %C(bold blue)<%an>%Creset"'
alias glods='git log --graph --pretty="%Cred%h%Creset -%C(auto)%d%Creset %s %Cgreen(%ad) %C(bold blue)<%an>%Creset" --date=short'
alias glog='git log --oneline --decorate --graph'
alias gloga='git log --oneline --decorate --graph --all'
alias glol='git log --graph --pretty="%Cred%h%Creset -%C(auto)%d%Creset %s %Cgreen(%ar) %C(bold blue)<%an>%Creset"'
alias glola='git log --graph --pretty="%Cred%h%Creset -%C(auto)%d%Creset %s %Cgreen(%ar) %C(bold blue)<%an>%Creset" --all'
alias glols='git log --graph --pretty="%Cred%h%Creset -%C(auto)%d%Creset %s %Cgreen(%ar) %C(bold blue)<%an>%Creset" --stat'
alias glp='_git_log_prettily'
alias gluc='git pull upstream $(git_current_branch)'
alias glum='git pull upstream $(git_main_branch)'
alias gm='git merge'
alias gma='git merge --abort'
alias gmc='git merge --continue'
alias gmff='git merge --ff-only'
alias gmom='git merge origin/$(git_main_branch)'
alias gms='git merge --squash'
alias gmtl='git mergetool --no-prompt'
alias gmtlvim='git mergetool --no-prompt --tool=vimdiff'
alias gmum='git merge upstream/$(git_main_branch)'
alias gp='git push'
alias gpd='git push --dry-run'
alias gpf='git push --force-with-lease --force-if-includes'
alias gpoat='git push origin --all && git push origin --tags'
alias gpod='git push origin --delete'
alias gpr='git pull --rebase'
alias gpra='git pull --rebase --autostash'
alias gprav='git pull --rebase --autostash -v'
alias gpristine='git reset --hard && git clean --force -dfx'
alias gprom='git pull --rebase origin $(git_main_branch)'
alias gpromi='git pull --rebase=interactive origin $(git_main_branch)'
alias gprum='git pull --rebase upstream $(git_main_branch)'
alias gprumi='git pull --rebase=interactive upstream $(git_main_branch)'
alias gprv='git pull --rebase -v'
alias gpsup='git push --set-upstream origin $(git_current_branch)'
alias gpsupf='git push --set-upstream origin $(git_current_branch) --force-with-lease --force-if-includes'
alias gpu='git push upstream'
alias gpv='git push --verbose'
alias gr='git remote'
alias gra='git remote add'
alias grb='git rebase'
alias grba='git rebase --abort'
alias grbc='git rebase --continue'
alias grbd='git rebase $(git_develop_branch)'
alias grbi='git rebase --interactive'
alias grbm='git rebase $(git_main_branch)'
alias grbo='git rebase --onto'
alias grbom='git rebase origin/$(git_main_branch)'
alias grbs='git rebase --skip'
alias grbum='git rebase upstream/$(git_main_branch)'
alias grev='git revert'
alias greva='git revert --abort'
alias grevc='git revert --continue'
alias grf='git reflog'
alias grh='git reset'
alias grhh='git reset --hard'
alias grhk='git reset --keep'
alias grhs='git reset --soft'
alias grm='git rm'
alias grmc='git rm --cached'
alias grmv='git remote rename'
alias groh='git reset origin/$(git_current_branch) --hard'
alias grrm='git remote remove'
alias grs='git restore'
alias grset='git remote set-url'
alias grss='git restore --source'
alias grst='git restore --staged'
alias grt='cd "$(git rev-parse --show-toplevel || echo .)"'
alias gru='git reset --'
alias grup='git remote update'
alias grv='git remote --verbose'
alias gsb='git status --short --branch'
alias gsd='git svn dcommit'
alias gsh='git show'
alias gsi='git submodule init'
alias gsps='git show --pretty=short --show-signature'
alias gsr='git svn rebase'
alias gss='git status --short'
alias gst='git status'
alias gsta='git stash push'
alias gstaa='git stash apply'
alias gstall='git stash --all'
alias gstc='git stash clear'
alias gstd='git stash drop'
alias gstl='git stash list'
alias gstp='git stash pop'
alias gsts='git stash show --patch'
alias gsu='git submodule update'
alias gsw='git switch'
alias gswc='git switch --create'
alias gswd='git switch $(git_develop_branch)'
alias gswm='git switch $(git_main_branch)'
alias gta='git tag --annotate'
alias gtl='gtl(){ git tag --sort=-v:refname -n --list "${1}*" }; noglob gtl'
alias gts='git tag --sign'
alias gtv='git tag | sort -V'
alias gunignore='git update-index --no-assume-unchanged'
alias gunwip='git rev-list --max-count=1 --format="%s" HEAD | grep -q "\--wip--" && git reset HEAD~1'
alias gwch='git log --patch --abbrev-commit --pretty=medium --raw'
alias gwip='git add -A; git rm $(git ls-files --deleted) 2>/dev/null; git commit --no-verify --no-gpg-sign --message "--wip-- [skip ci]"'
alias gwipe='git reset --hard && git clean --force -df'
alias gwt='git worktree'
alias gwta='git worktree add'
alias gwtls='git worktree list'
alias gwtmv='git worktree move'
alias gwtrm='git worktree remove'

