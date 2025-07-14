#!/bin/bash
source "$(dirname "$BASH_SOURCE")/colors.sh"

check_dependencies() {
    local deps=("inxi" "dmidecode" "lshw" "iptables" "ip" "ss" "btop" "pgrep" "uptime" "iperf" "cbm" "bmon")
    local missing=()
    local exit_code=0

    echo -e "${BLUE}Проверка зависимостей...${NC}"

    for dep in "${deps[@]}"; do
        echo -n "Проверка $dep... "
        if ! command -v "$dep" &>/dev/null; then
            echo -e "${RED}отсутствует${NC}"
            missing+=("$dep")
            exit_code=1
        else
            echo -e "${GREEN}установлен${NC}"
        fi
    done

    if [ ${#missing[@]} -gt 0 ]; then
        echo -e "\n${RED}Ошибка: Отсутствуют следующие зависимости:${NC}"
        printf '%s\n' "${missing[@]}"
        echo -e "\nУстановите их с помощью команды:"
        echo -e "${YELLOW}Debian/Ubuntu:${NC} sudo apt install ${missing[*]}"
        echo -e "${YELLOW}Fedora/CentOS:${NC} sudo dnf install ${missing[*]}"
        exit $exit_code
    fi

    echo -e "${GREEN}Все зависимости установлены!${NC}"
    sleep 1
} 