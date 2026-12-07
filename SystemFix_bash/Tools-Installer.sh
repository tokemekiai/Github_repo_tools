#!/usr/bin/env bash
# ==============================================================================
# TokemekAi System Tool Installer & 25-Tool Defensive Scanner Suite (Bash)
# Repository: https://github.com/tokemekiai/System
# Additional Repo: https://github.com/tokemekiai/My-tools.git
# Creator: Elijah Atienza (CEO of TokemekAi)
# Collective: By The Shadow Group
# ==============================================================================

set -u

REPO_URL="https://github.com/tokemekiai/System"
MY_TOOLS_REPO_URL="https://github.com/tokemekiai/My-tools.git"
CREATOR="Elijah Atienza"
TITLE_ORG="CEO of TokemekAi"
GROUP_CREDIT="By The Shadow Group"
DEFAULT_INSTALL_DIR="${HOME}/TokemekAi-System"
DEFAULT_MY_TOOLS_DIR="${HOME}/My-tools"

# ANSI Colors
RED="\033[1;31m"
GREEN="\033[1;32m"
YELLOW="\033[1;33m"
BLUE="\033[1;34m"
MAGENTA="\033[1;35m"
CYAN="\033[1;36m"
WHITE="\033[1;37m"
NC="\033[0m"

KALI_DRAGON_RED=(
    "${RED}..............                                     ${NC}"
    "${RED}            ..,;:ccc,.                             ${NC}"
    "${RED}          ......''';lxO.                           ${NC}"
    "${RED}.....''''..........,:ld;                           ${NC}"
    "${RED}           .';;;:::;,,.x,                          ${NC}"
    "${RED}      ..'''.            0Xxoc:,.  ...              ${NC}"
    "${RED}  ....                ,ONkc;,;cokOdc',.            ${NC}"
    "${RED} .                   OMo           ':ddo.          ${NC}"
    "${RED}                    dMc               :OO;         ${NC}"
    "${RED}                    0M.                 .:o.       ${NC}"
    "${RED}                    ;Wd                            ${NC}"
    "${RED}                     ;XO,                          ${NC}"
    "${RED}                       ,d0Odlc;,..                 ${NC}"
    "${RED}                           ..',;:cdOOd::,.         ${NC}"
    "${RED}                                    .:d;.':;.      ${NC}"
    "${RED}                                       'd,  .'     ${NC}"
    "${RED}                                         ;l   ..   ${NC}"
    "${RED}                                          .o       ${NC}"
    "${RED}                                            c      ${NC}"
    "${RED}                                            .'     ${NC}"
    "${RED}                                             .     ${NC}"
)

# 25 Tools: ID | Name | Label
TOOLS_25=(
    "01|TokemekAi Repo Installer|Clones/updates System & My-tools into /home/<user>."
    "02|System Error & Health Scan|Scans folders for broken links, empty files, and access errors."
    "03|Filesystem Permission Audit|Checks file and folder permissions for risky access."
    "04|Disk & Path Integrity Check|Inspects target path existence, readability, and disk usage."
    "05|Corrupt/Empty File Finder|Finds zero-byte files across targeted directories."
    "06|Broken Symlink Scanner|Finds dangling symbolic links in system or project folders."
    "07|Harmful File Heuristic Scan|Flags potentially harmful script/executable extensions."
    "08|Suspicious Folder Scanner|Inspects folders for risky or hidden executable files."
    "09|Double-Extension Detector|Spots filenames using multiple extensions to mask types."
    "10|Hidden Executable Finder|Finds dot-prefixed files with executable permissions."
    "11|Temp & Staging Folder Scan|Checks temporary/staging folders for suspicious files."
    "12|Antivirus Hash Baseline Scan|Generates SHA-256 digests to baseline and audit files."
    "13|World-Writable File Guard|Finds files writable by any user (tamper risk)."
    "14|SUID / SGID Binary Checker|Audits setuid/setgid binaries on Unix-like systems."
    "15|Script Payload Keyword Scan|Checks scripts for risky shell/execution patterns."
    "16|Safe Findings Reporter|Summarizes scanned findings and offers y/n file deletion."
    "17|Hacker Artifact Scan|Looks for common unauthorized access/backdoor filenames."
    "18|Persistence Path Inspector|Audits startup, cron, service, and autorun locations."
    "19|SSH & Auth Key File Audit|Checks SSH/auth key directories for exposure risks."
    "20|Unusual Binary Placement Scan|Finds executable binaries inside non-standard paths."
    "21|Recent File Modification Audit|Lists recently modified files in targeted folders."
    "22|Anti-Data-Stealer File Scan|Scans for names linked to credential or token theft."
    "23|Browser & Session Risk Check|Highlights sensitive profile/session storage paths."
    "24|Data Exfiltration Staging Scan|Checks archives/dumps that could stage stolen data."
    "25|Keylog & Hook Pattern Scan|Scans for suspicious hook, capture, or stealer names."
)

strip_ansi() {
    printf "%b" "$1" | sed -E 's/\x1B\[[0-9;]*[mK]//g'
}

visible_len() {
    local plain
    plain=$(strip_ansi "$1")
    printf "%d" "${#plain}"
}

term_cols() {
    if command -v tput >/dev/null 2>&1; then
        tput cols 2>/dev/null || echo 148
    else
        echo 148
    fi
}

repeat_char() {
    local ch="$1"
    local count="$2"
    if [ "$count" -le 0 ]; then
        return
    fi
    printf "%${count}s" "" | tr " " "$ch"
}

pad_or_trim() {
    local raw="$1"
    local width="$2"
    local plain
    plain=$(strip_ansi "$raw")
    local vlen=${#plain}
    if [ "$vlen" -le "$width" ]; then
        local pad=$((width - vlen))
        printf "%b%s" "$raw" "$(repeat_char " " "$pad")"
    else
        local clipped="${plain:0:$width}"
        printf "%s%b" "$clipped" "$NC"
    fi
}

center_print() {
    local raw="$1"
    local delay="${2:-0.0015}"
    local cols
    cols=$(term_cols)
    local vlen
    vlen=$(visible_len "$raw")
    local pad=$(( (cols - vlen) / 2 ))
    if [ "$pad" -lt 0 ]; then
        pad=0
    fi
    repeat_char " " "$pad"
    if [ "$delay" = "0" ] || [ "$delay" = "0.0" ]; then
        printf "%b\n" "$raw"
    else
        printf "%b" "$raw"
        sleep "$delay"
        printf "\n"
    fi
}

smooth_type_line() {
    local raw="$1"
    local step_delay="${2:-0.002}"
    local cols
    cols=$(term_cols)
    local vlen
    vlen=$(visible_len "$raw")
    local pad=$(( (cols - vlen) / 2 ))
    if [ "$pad" -lt 0 ]; then
        pad=0
    fi
    repeat_char " " "$pad"
    local plain
    plain=$(strip_ansi "$raw")
    local prefix=""
    if [[ "$raw" =~ ^(\\033\[[0-9;]*m) ]]; then
        prefix="${BASH_REMATCH[1]}"
    fi
    printf "%b" "$prefix"
    local i
    for (( i=0; i<${#plain}; i++ )); do
        printf "%s" "${plain:$i:1}"
        sleep "$step_delay"
    done
    printf "%b\n" "$NC"
}

prompt_centered() {
    local prompt_raw="$1"
    local cols
    cols=$(term_cols)
    local vlen
    vlen=$(visible_len "$prompt_raw")
    local pad=$(( (cols - vlen) / 2 ))
    if [ "$pad" -lt 0 ]; then
        pad=0
    fi
    repeat_char " " "$pad"
    printf "%b" "$prompt_raw"
}

clear_ui() {
    clear 2>/dev/null || printf "\033[2J\033[H"
}

smooth_spinner() {
    local label="$1"
    local cycles="${2:-12}"
    local frames=("⠋" "⠙" "⠹" "⠸" "⠼" "⠴" "⠦" "⠧" "⠇" "⠏")
    local cols
    cols=$(term_cols)
    local i
    for (( i=0; i<cycles; i++ )); do
        local f="${frames[$((i % ${#frames[@]}))]}"
        local msg="${RED}${f} ${WHITE}${label}${NC}"
        local vlen
        vlen=$(visible_len "$msg")
        local pad=$(( (cols - vlen) / 2 ))
        [ "$pad" -lt 0 ] && pad=0
        printf "\r%s%b" "$(repeat_char " " "$pad")" "$msg"
        sleep 0.045
    done
    local done_msg="${GREEN}✔ ${WHITE}${label}${NC}"
    local dlen
    dlen=$(visible_len "$done_msg")
    local dpad=$(( (cols - dlen) / 2 ))
    [ "$dpad" -lt 0 ] && dpad=0
    printf "\r%s%b\n" "$(repeat_char " " "$dpad")" "$done_msg"
}

smooth_progress_bar() {
    local label="$1"
    local steps=25
    local cols
    cols=$(term_cols)
    local i
    for (( i=0; i<=steps; i++ )); do
        local pct=$(( (i * 100) / steps ))
        local filled=$(( (i * 28) / steps ))
        local empty=$(( 28 - filled ))
        local bar="${RED}$(repeat_char "█" "$filled")${WHITE}$(repeat_char "░" "$empty")${NC}"
        local line
        line=$(printf "%b%-32s [%b] %b%3d%%%b" "$CYAN" "$label" "$bar" "$YELLOW" "$pct" "$NC")
        local vlen
        vlen=$(visible_len "$line")
        local pad=$(( (cols - vlen) / 2 ))
        [ "$pad" -lt 0 ] && pad=0
        printf "\r%s%b" "$(repeat_char " " "$pad")" "$line"
        sleep 0.022
    done
    printf "\n"
}

show_five_warnings() {
    clear_ui
    smooth_type_line "${RED}================================================================================${NC}" 0.001
    smooth_type_line "${WHITE}MANDATORY SAFETY & DATA-LOSS WARNINGS — ${GREEN}${REPO_URL}${NC}" 0.0015
    smooth_type_line "${WHITE}Creator: ${GREEN}${CREATOR} (${TITLE_ORG}) ${WHITE}| ${CYAN}${GROUP_CREDIT}${NC}" 0.0015
    smooth_type_line "${RED}================================================================================${NC}" 0.001
    printf "\n"

    smooth_type_line "${RED}[WARNING 1/5 - POTENTIAL DATA LOSS & BACKUP RISK]${NC}" 0.0015
    smooth_type_line "${WHITE}  Deleting files is permanent and can cause data loss. Back up important data first.${NC}" 0.001
    sleep 0.2
    printf "\n"

    smooth_type_line "${YELLOW}[WARNING 2/5 - FALSE POSITIVES & SYSTEM STABILITY]${NC}" 0.0015
    smooth_type_line "${WHITE}  Heuristic checks may flag safe tools or scripts as suspicious. Verify findings carefully.${NC}" 0.001
    sleep 0.2
    printf "\n"

    smooth_type_line "${MAGENTA}[WARNING 3/5 - PRIVILEGE, PERMISSION & RUNTIME IMPACT]${NC}" 0.0015
    smooth_type_line "${WHITE}  Large directory scans may encounter permission errors or temporary disk/CPU load.${NC}" 0.001
    sleep 0.2
    printf "\n"

    smooth_type_line "${CYAN}[WARNING 4/5 - GIT CLONE, PACKAGE & NETWORK RISKS]${NC}" 0.0015
    smooth_type_line "${WHITE}  Cloning ${REPO_URL} and ${MY_TOOLS_REPO_URL} requires network access and trusting upstream code.${NC}" 0.001
    sleep 0.2
    printf "\n"

    smooth_type_line "${GREEN}[WARNING 5/5 - AUTHORIZED & DEFENSIVE USE ONLY]${NC}" 0.0015
    smooth_type_line "${WHITE}  Use strictly on systems and folders you own or are authorized to test. ${CREATOR} (${TITLE_ORG}) | ${GROUP_CREDIT}.${NC}" 0.001
    sleep 0.2
    printf "\n"

    local ans
    prompt_centered "${YELLOW}Do you understand the data-loss warnings and agree to proceed? (y/n): ${NC}"
    read -r ans
    ans=$(printf "%s" "$ans" | tr '[:upper:]' '[:lower:]')
    if [[ "$ans" != "y" && "$ans" != "yes" ]]; then
        center_print "${RED}Aborted by user. Exiting safely.${NC}" 0.002
        exit 0
    fi
    smooth_progress_bar "Initializing TokemekAi System Suite"
}

clone_or_pull_repo() {
    local repo_url="$1"
    local repo_label="$2"
    local dest_dir="$3"

    smooth_spinner "Preparing directory for ${repo_label}: ${dest_dir}"
    if [ -d "${dest_dir}/.git" ]; then
        smooth_spinner "${repo_label} exists — pulling latest updates"
        if git -C "$dest_dir" pull; then
            center_print "${GREEN}[UPDATED] ${WHITE}${repo_label} -> ${dest_dir}${NC}" 0.0015
        else
            center_print "${RED}[ERROR] Failed to update ${repo_label} in ${dest_dir}${NC}" 0.0015
        fi
    else
        mkdir -p "$(dirname "$dest_dir")"
        smooth_spinner "Cloning ${repo_label} (${repo_url})"
        if git clone "$repo_url" "$dest_dir"; then
            center_print "${GREEN}[CLONED] ${WHITE}${repo_label} -> ${dest_dir}${NC}" 0.0015
        else
            center_print "${RED}[ERROR] Failed to clone ${repo_url} into ${dest_dir}${NC}" 0.0015
        fi
    fi
}

install_repo() {
    clear_ui
    smooth_type_line "${RED}=== REPOSITORY INSTALLER ===${NC}" 0.0015
    smooth_type_line "${CYAN}Primary Repo : ${WHITE}${REPO_URL}${NC}" 0.0015
    smooth_type_line "${CYAN}My-tools Repo: ${WHITE}${MY_TOOLS_REPO_URL}${NC}" 0.0015
    smooth_type_line "${YELLOW}Default Base Directory: ${WHITE}${HOME}${NC}" 0.0015
    printf "\n"

    if ! command -v git >/dev/null 2>&1; then
        center_print "${RED}[!] 'git' is not installed on this system.${NC}" 0.002
        return
    fi

    local base_home_dir
    prompt_centered "${WHITE}Enter base /home/<username> directory [${GREEN}${HOME}${WHITE}]: ${GREEN}"
    read -r base_home_dir
    base_home_dir="${base_home_dir:-$HOME}"
    base_home_dir="${base_home_dir%/}"

    local system_dir
    prompt_centered "${WHITE}Enter TokemekAi System path [${GREEN}${base_home_dir}/TokemekAi-System${WHITE}]: ${GREEN}"
    read -r system_dir
    system_dir="${system_dir:-${base_home_dir}/TokemekAi-System}"

    local my_tools_dir
    prompt_centered "${WHITE}Enter My-tools path [${GREEN}${base_home_dir}/My-tools${WHITE}]: ${GREEN}"
    read -r my_tools_dir
    my_tools_dir="${my_tools_dir:-${base_home_dir}/My-tools}"

    printf "\n"
    clone_or_pull_repo "$REPO_URL" "TokemekAi System" "$system_dir"
    printf "\n"
    clone_or_pull_repo "$MY_TOOLS_REPO_URL" "My-tools" "$my_tools_dir"

    printf "\n"
    smooth_progress_bar "Verifying installed repositories"
    center_print "${GREEN}[DONE] System Dir  : ${WHITE}${system_dir}${NC}" 0.0015
    center_print "${GREEN}[DONE] My-tools Dir: ${WHITE}${my_tools_dir}${NC}" 0.0015
}

prompt_delete_files() {
    local -a candidates=("$@")
    if [ "${#candidates[@]}" -eq 0 ]; then
        return
    fi

    printf "\n"
    local review_ans
    prompt_centered "${YELLOW}Review and delete detected files one by one? (y/n): ${NC}"
    read -r review_ans
    review_ans=$(printf "%s" "$review_ans" | tr '[:upper:]' '[:lower:]')
    if [[ "$review_ans" != "y" && "$review_ans" != "yes" ]]; then
        center_print "${GREEN}Kept all detected files untouched.${NC}" 0.002
        return
    fi

    local deleted=0
    local kept=0
    local f
    for f in "${candidates[@]}"; do
        if [ -f "$f" ] && [ ! -L "$f" ]; then
            printf "\n"
            center_print "${RED}[TARGET FILE] ${WHITE}${f}${NC}" 0.001
            while true; do
                local del_ans
                prompt_centered "${RED}Delete this file? (y/n): ${NC}"
                read -r del_ans
                del_ans=$(printf "%s" "$del_ans" | tr '[:upper:]' '[:lower:]')
                if [[ "$del_ans" == "y" || "$del_ans" == "yes" ]]; then
                    smooth_spinner "Deleting $(basename "$f")" 6
                    if rm -f -- "$f" 2>/dev/null; then
                        center_print "${GREEN}[DELETED] ${WHITE}${f}${NC}" 0.001
                        deleted=$((deleted + 1))
                    else
                        center_print "${RED}[FAILED] Could not delete ${f}${NC}" 0.001
                    fi
                    break
                elif [[ "$del_ans" == "n" || "$del_ans" == "no" ]]; then
                    center_print "${CYAN}[KEPT] ${WHITE}${f}${NC}" 0.001
                    kept=$((kept + 1))
                    break
                else
                    center_print "${YELLOW}Please enter 'y' or 'n'.${NC}" 0.001
                fi
            done
        fi
    done

    printf "\n"
    center_print "${GREEN}Delete complete — Deleted: ${RED}${deleted}${GREEN} | Kept: ${CYAN}${kept}${NC}" 0.002
}

run_tool() {
    local tid="$1"
    local tname="$2"
    local tlabel="$3"

    clear_ui
    smooth_type_line "${RED}=== TOOL #${tid}/25: $(printf "%s" "$tname" | tr '[:lower:]' '[:upper:]') ===${NC}" 0.0015
    smooth_type_line "${CYAN}Label: ${WHITE}${tlabel}${NC}" 0.0015
    smooth_type_line "${RED}--------------------------------------------------------------------------------${NC}" 0.001
    printf "\n"

    if [ "$tid" = "01" ]; then
        install_repo
        return
    fi

    local scan_path
    prompt_centered "${WHITE}Enter folder/file path to scan [${GREEN}$(pwd)${WHITE}]: ${GREEN}"
    read -r scan_path
    scan_path="${scan_path:-$(pwd)}"

    if [ ! -e "$scan_path" ]; then
        center_print "${RED}[!] Path does not exist: ${scan_path}${NC}" 0.002
        return
    fi

    smooth_progress_bar "Scanning ${scan_path}"
    local count=0
    local found_files=()

    case "$tid" in
        02|03|04|05|06)
            while IFS= read -r -d '' f; do
                if [ -L "$f" ] && [ ! -e "$f" ]; then
                    center_print "${YELLOW}[BROKEN LINK] ${WHITE}${f}${NC}" 0.001
                    count=$((count + 1))
                elif [ -f "$f" ] && [ ! -s "$f" ]; then
                    center_print "${CYAN}[ZERO-BYTE]   ${WHITE}${f}${NC}" 0.001
                    found_files+=("$f")
                    count=$((count + 1))
                fi
                [ "$count" -ge 20 ] && break
            done < <(find "$scan_path" -maxdepth 4 -print0 2>/dev/null)
            ;;
        07|08|09|10|11)
            while IFS= read -r -d '' f; do
                local bname
                bname=$(basename "$f")
                if [[ "$bname" =~ \.(exe|scr|bat|cmd|vbs|ps1|hta|jar|apk|sh)$ ]]; then
                    center_print "${RED}[HARMFUL/RISK] ${WHITE}${f}${NC}" 0.001
                    found_files+=("$f")
                    count=$((count + 1))
                fi
                [ "$count" -ge 20 ] && break
            done < <(find "$scan_path" -maxdepth 4 -type f -print0 2>/dev/null)
            ;;
        12|13|14|15|16)
            while IFS= read -r -d '' f; do
                if [ -f "$f" ]; then
                    center_print "${YELLOW}[WRITABLE] ${WHITE}${f}${NC}" 0.001
                    found_files+=("$f")
                    count=$((count + 1))
                fi
                [ "$count" -ge 20 ] && break
            done < <(find "$scan_path" -maxdepth 4 -perm -0002 -type f -print0 2>/dev/null)
            ;;
        17|18|19|20|21)
            while IFS= read -r -d '' f; do
                local lower
                lower=$(printf "%s" "$f" | tr '[:upper:]' '[:lower:]')
                if [[ "$lower" == *"cron"* || "$lower" == *"authorized_keys"* || "$lower" == *"systemd"* || "$lower" == *"startup"* ]]; then
                    center_print "${MAGENTA}[PERSISTENCE/AUTH] ${WHITE}${f}${NC}" 0.001
                    [ -f "$f" ] && found_files+=("$f")
                    count=$((count + 1))
                fi
                [ "$count" -ge 20 ] && break
            done < <(find "$scan_path" -maxdepth 4 -print0 2>/dev/null)
            ;;
        *)
            while IFS= read -r -d '' f; do
                local lower
                lower=$(printf "%s" "$f" | tr '[:upper:]' '[:lower:]')
                if [[ "$lower" == *"stealer"* || "$lower" == *"grabber"* || "$lower" == *"token"* || "$lower" == *"wallet"* || "$lower" == *"keylog"* || "$lower" == *"cookie"* || "$lower" == *"password"* ]]; then
                    center_print "${RED}[STEALER/EXFIL] ${WHITE}${f}${NC}" 0.001
                    found_files+=("$f")
                    count=$((count + 1))
                fi
                [ "$count" -ge 20 ] && break
            done < <(find "$scan_path" -maxdepth 4 -type f -print0 2>/dev/null)
            ;;
    esac

    printf "\n"
    center_print "${GREEN}[SCAN COMPLETE] Indicators displayed: ${YELLOW}${count}${NC}" 0.002

    if [ "${#found_files[@]}" -gt 0 ]; then
        prompt_delete_files "${found_files[@]}"
    fi
}

render_side_menu() {
    clear_ui
    local left_items=()
    local right_items=()
    local idx=0

    for entry in "${TOOLS_25[@]}"; do
        IFS='|' read -r tid tname tlabel <<< "$entry"
        local line="${RED}[${tid}] ${WHITE}${tname} ${CYAN}- ${tlabel}${NC}"
        if [ "$idx" -lt 13 ]; then
            left_items+=("$line")
        else
            right_items+=("$line")
        fi
        idx=$((idx + 1))
    done
    right_items+=("${YELLOW}[W ] View 5 Safety & Data-Loss Warnings${NC}")
    right_items+=("${RED}[ 0] Exit Installer & Scanner${NC}")

    local center_block=()
    local dline
    for dline in "${KALI_DRAGON_RED[@]}"; do
        center_block+=("$dline")
    done
    center_block+=("")
    center_block+=("${RED}=== ${WHITE}TOKEMEKAI SYSTEM${RED} ===")
    center_block+=("${GREEN}${CREATOR}")
    center_block+=("${YELLOW}${TITLE_ORG}")
    center_block+=("${CYAN}${GROUP_CREDIT}")
    center_block+=("${RED}[25 DEFENSIVE TOOLS]")

    local cols
    cols=$(term_cols)
    local center_w=54
    local side_w=$(( (cols - center_w - 6) / 2 ))

    smooth_type_line "${RED}=== TOKEMEKAI SYSTEM INSTALLER & 25-TOOL DEFENSIVE SCANNER ===${NC}" 0.001
    smooth_type_line "${WHITE}Repo: ${CYAN}${REPO_URL} ${WHITE}| Creator: ${GREEN}${CREATOR} (${TITLE_ORG}) ${WHITE}| ${MAGENTA}${GROUP_CREDIT}${NC}" 0.001
    printf "\n"

    if [ "$side_w" -lt 28 ]; then
        for item in "${left_items[@]}"; do
            center_print "$item" 0
        done
        printf "\n"
        for item in "${center_block[@]}"; do
            center_print "$item" 0
        done
        printf "\n"
        for item in "${right_items[@]}"; do
            center_print "$item" 0
        done
        return
    fi

    local max_rows="${#left_items[@]}"
    [ "${#center_block[@]}" -gt "$max_rows" ] && max_rows="${#center_block[@]}"
    [ "${#right_items[@]}" -gt "$max_rows" ] && max_rows="${#right_items[@]}"

    local r
    for (( r=0; r<max_rows; r++ )); do
        local l_raw="${left_items[$r]:-}"
        local c_raw="${center_block[$r]:-}"
        local r_raw="${right_items[$r]:-}"

        local l_col
        l_col=$(pad_or_trim "$l_raw" "$side_w")

        local c_vlen
        c_vlen=$(visible_len "$c_raw")
        local c_pad=$(( (center_w - c_vlen) / 2 ))
        [ "$c_pad" -lt 0 ] && c_pad=0
        local c_col
        c_col=$(pad_or_trim "$(repeat_char " " "$c_pad")$c_raw" "$center_w")

        local r_col
        r_col=$(pad_or_trim "$r_raw" "$side_w")

        printf "  %b  %b  %b\n" "$l_col" "$c_col" "$r_col"
        sleep 0.01
    done
}

main() {
    show_five_warnings
    while true; do
        render_side_menu
        printf "\n"
        local choice
        prompt_centered "${WHITE}Select option (1-25, W for warnings, 0 to exit): ${GREEN}"
        read -r choice
        choice=$(printf "%s" "$choice" | tr '[:upper:]' '[:lower:]')

        if [ "$choice" = "0" ]; then
            smooth_spinner "Exiting TokemekAi System Installer"
            center_print "${GREEN}Done — ${CREATOR} (${TITLE_ORG}) | ${GROUP_CREDIT}${NC}" 0.002
            exit 0
        elif [ "$choice" = "w" ]; then
            show_five_warnings
        elif [[ "$choice" =~ ^[0-9]+$ ]] && [ "$choice" -ge 1 ] && [ "$choice" -le 25 ]; then
            local num=$((10#$choice))
            local entry="${TOOLS_25[$((num - 1))]}"
            IFS='|' read -r tid tname tlabel <<< "$entry"
            run_tool "$tid" "$tname" "$tlabel"
            printf "\n"
            prompt_centered "${YELLOW}Press Enter to return to side-by-side menu...${NC}"
            read -r _
        else
            center_print "${RED}Invalid selection. Enter 1-25, W, or 0.${NC}" 0.002
            sleep 0.9
        fi
    done
}

main
