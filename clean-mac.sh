#!/bin/bash

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m'

BOX_TOP="┌─────────────────────────────────────────────────────────┐"
BOX_BOTTOM="└─────────────────────────────────────────────────────────┘"

print_header() {
    echo -e "${CYAN}${BOX_TOP}${NC}"
    printf "${CYAN}│${NC} ${BOLD}%s${NC}%*s${CYAN}│${NC}\n" "$1" $((48 - ${#1})) ""
    echo -e "${CYAN}${BOX_BOTTOM}${NC}"
}

print_box() {
    printf "${CYAN}│${NC} %-47s ${CYAN}│${NC}\n" "$1"
}

print_submenu() {
    printf "  ${BLUE}▸${NC} %-40s ${YELLOW}%10s${NC}\n" "$1" "$2"
}

hr() {
    echo -e "${CYAN}├─────────────────────────────────────────────────────────┤${NC}"
}

box_line() {
    printf "${CYAN}│${NC} %-47s ${CYAN}│${NC}\n" "$1"
}

get_disk_space() {
    df -h "$HOME" | awk 'NR==2 {print $4}'
}

get_size() {
    local path="$1"
    if [ -d "$path" ]; then
        du -sh "$path" 2>/dev/null | awk '{print $1}' || echo "0B"
    else
        echo "0B"
    fi
}

analyze_caches() {
    local size
    size=$(du -sh ~/Library/Caches 2>/dev/null | awk '{print $1}')
    [ -z "$size" ] && size="0B"
    echo "$size"
}

analyze_logs() {
    local size
    size=$(du -sh ~/Library/Logs 2>/dev/null | awk '{print $1}')
    [ -z "$size" ] && size="0B"
    echo "$size"
}

analyze_temp() {
    local size
    size=$(du -sh /tmp ~/tmp 2>/dev/null | tail -1 | awk '{print $1}')
    [ -z "$size" ] && size="0B"
    echo "$size"
}

analyze_trash() {
    local size
    size=$(du -sh ~/.Trash 2>/dev/null | awk '{print $1}')
    [ -z "$size" ] && size="0B"
    echo "$size"
}

analyze_downloads() {
    local size
    size=$(find ~/Downloads -type f -mtime +30 -exec du -ch {} + 2>/dev/null | tail -1 | awk '{print $1}')
    [ -z "$size" ] && size="0B"
    echo "$size"
}

analyze_podman() {
    if ! command -v podman &> /dev/null; then
        echo "N/A"
        return
    fi
    local size
    size=$(podman system df 2>/dev/null | grep "Total" | awk '{print $2}' || echo "0B")
    [ -z "$size" ] && size="0B"
    echo "$size"
}

analyze_ollama() {
    if ! command -v ollama &> /dev/null; then
        echo "N/A"
        return
    fi
    local size
    size=$(ollama list 2>/dev/null | tail -n +2 | awk '{sum += $3} END {print sum "M"}')
    [ -z "$size" ] || [[ "$size" == "M" ]] && size="0M"
    echo "$size"
}

show_disk_space() {
    clear
    print_header "🧹 Mac Cleaner"
    echo ""
    
    local available
    available=$(get_disk_space)
    echo -e "  ${BOLD}Available disk space:${NC} ${GREEN}$available${NC}"
    echo ""
    
    echo -e "${CYAN}Potential space to reclaim:${NC}"
    echo ""
    print_submenu "Caches" "$(analyze_caches)"
    print_submenu "Logs" "$(analyze_logs)"
    print_submenu "Temp files" "$(analyze_temp)"
    print_submenu "Trash" "$(analyze_trash)"
    print_submenu "Old Downloads (30+ days)" "$(analyze_downloads)"
    print_submenu "Podman" "$(analyze_podman)"
    print_submenu "Ollama models" "$(analyze_ollama)"
    echo ""
    hr
    echo ""
}

show_menu() {
    echo -e "  ${BOLD}Select what to clean:${NC}"
    echo ""
    print_box "  1) Caches"
    print_box "  2) Logs"
    print_box "  3) Temp files"
    print_box "  4) Trash"
    print_box "  5) Old Downloads (30+ days)"
    print_box "  6) Podman"
    print_box "  7) Ollama models"
    print_box "  8) All of the above"
    print_box "  0) Exit"
    echo ""
    read -p "  Enter your choice [0-8]: " choice
    echo ""
}

module_caches() {
    print_box "Cleaning caches..."
    rm -rf ~/Library/Caches/*
    rm -rf ~/.cache/*
    print_box "${GREEN}✓ Caches cleaned${NC}"
}

module_logs() {
    print_box "Cleaning logs..."
    rm -rf ~/Library/Logs/*
    print_box "${GREEN}✓ Logs cleaned${NC}"
}

module_temp() {
    print_box "Cleaning temp files..."
    rm -rf /tmp/*
    rm -rf ~/tmp/*
    print_box "${GREEN}✓ Temp files cleaned${NC}"
}

module_trash() {
    print_box "Emptying Trash..."
    rm -rf ~/.Trash/*
    print_box "${GREEN}✓ Trash emptied${NC}"
}

module_downloads() {
    print_box "Cleaning old Downloads..."
    find ~/Downloads -type f -mtime +30 -delete 2>/dev/null || true
    print_box "${GREEN}✓ Old Downloads cleaned${NC}"
}

module_podman() {
    if ! command -v podman &> /dev/null; then
        print_box "${YELLOW}⚠ Podman not installed, skipping...${NC}"
        return
    fi
    print_box "Cleaning Podman..."
    podman system reset -f 2>/dev/null || true
    print_box "${GREEN}✓ Podman cleaned${NC}"
}

module_ollama() {
    if ! command -v ollama &> /dev/null; then
        print_box "${YELLOW}⚠ Ollama not installed, skipping...${NC}"
        return
    fi
    print_box "Removing Ollama models..."
    ollama list 2>/dev/null | tail -n +2 | awk '{print $1}' | while read model; do
        [ -n "$model" ] && ollama rm "$model" 2>/dev/null || true
    done
    print_box "${GREEN}✓ Ollama models removed${NC}"
}

run_cleanup() {
    local choice="$1"
    case "$choice" in
        1) module_caches ;;
        2) module_logs ;;
        3) module_temp ;;
        4) module_trash ;;
        5) module_downloads ;;
        6) module_podman ;;
        7) module_ollama ;;
        8) 
            module_caches
            module_logs
            module_temp
            module_trash
            module_downloads
            module_podman
            module_ollama
            ;;
        0) 
            print_box "Exiting..."
            exit 0
            ;;
        *) 
            print_box "${RED}Invalid choice${NC}"
            exit 1
            ;;
    esac
}

show_help() {
    echo "Usage: $0 [option]"
    echo ""
    echo "Options:"
    echo "  (none)       Show interactive menu"
    echo "  caches       Clean system caches"
    echo "  logs         Clean old logs"
    echo "  temp         Clean temp files"
    echo "  trash        Empty Trash"
    echo "  downloads    Clean old Downloads"
    echo "  podman       Clean Podman (containers, images, volumes)"
    echo "  ollama       Remove all Ollama models"
    echo "  help         Show this help message"
}

main() {
    case "${1:-menu}" in
        menu)
            show_disk_space
            show_menu
            run_cleanup "$choice"
            echo ""
            print_header "✅ Cleanup completed!"
            ;;
        caches) module_caches ;;
        logs) module_logs ;;
        temp) module_temp ;;
        trash) module_trash ;;
        downloads) module_downloads ;;
        podman) module_podman ;;
        ollama) module_ollama ;;
        help|--help|-h) show_help ;;
    esac
}

main "$@"
