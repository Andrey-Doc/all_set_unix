#!/bin/bash
source "$(dirname \"$BASH_SOURCE\")/colors.sh"

services_menu() {
    while true; do
        clear
        echo -e "${BLUE}═══════════════════════════════════════════════════${NC}"
        echo -e "${MAGENTA}               Аналитика сервисов               ${NC}"
        echo -e "${BLUE}═══════════════════════════════════════════════════${NC}"
        echo -e "1. Анализ общего времени загрузки"
        echo -e "2. Поиск медленных сервисов"
        echo -e "3. Граф зависимостей сервисов"
        echo -e "4. Вернуться назад"
        read -p "Выберите опцию [1-4]: " services_choice

        case $services_choice in
            1)
                if ! systemd-analyze; then
                    echo -e "${RED}Ошибка при анализе времени загрузки${NC}"
                fi
                read -p "Нажмите Enter для продолжения..." ;;
            2)
                if ! systemd-analyze blame; then
                    echo -e "${RED}Ошибка при анализе медленных сервисов${NC}"
                fi
                read -p "Нажмите Enter для продолжения..." ;;
            3)
                if ! systemd-analyze critical-chain; then
                    echo -e "${RED}Ошибка при построении графа зависимостей${NC}"
                fi
                read -p "Нажмите Enter для продолжения..." ;;
            4) return ;;
            *) echo -e "${RED}Неверный выбор!${NC}"; sleep 1 ;;
        esac
    done
} 