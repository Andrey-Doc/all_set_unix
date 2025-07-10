#!/bin/bash
source "$(dirname "$BASH_SOURCE")/colors.sh"

system_info() {
    while true; do
        clear
        echo -e "${BLUE}═══════════════════════════════════════════════════${NC}"
        echo -e "${CYAN}              СИСТЕМНАЯ ИНФОРМАЦИЯ               ${NC}"
        echo -e "${BLUE}═══════════════════════════════════════════════════${NC}"
        echo -e "1. Общая информация"
        echo -e "2. Аппаратные характеристики"
        echo -e "3. Информация о дисках"
        echo -e "4. Информация о USB-устройствах"
        echo -e "5. Температура компонентов"
        echo -e "6. Вернуться в главное меню"
        read -p "Выберите опцию [1-6]: " sys_choice

        case $sys_choice in
            1)
                echo -e "\n${GREEN}Общая информация:${NC}"
                inxi -SMCGxx
                read -p "Нажмите Enter для продолжения..." ;;
            2)
                echo -e "\n${GREEN}Аппаратные характеристики:${NC}"
                sudo dmidecode -t system
                sudo lshw -short
                read -p "Нажмите Enter для продолжения..." ;;
            3)
                echo -e "\n${GREEN}Информация о дисках:${NC}"
                lsblk -o NAME,MODEL,SIZE,TYPE,MOUNTPOINT
                echo -e "\n${YELLOW}Использование дисков:${NC}"
                df -hT
                read -p "Нажмите Enter для продолжения..." ;;
            4)
                echo -e "\n${GREEN}USB-устройства:${NC}"
                lsusb
                read -p "Нажмите Enter для продолжения..." ;;
            5)
                echo -e "\n${GREEN}Температура:${NC}"
                sensors 2>/dev/null || echo "Не удалось получить данные"
                read -p "Нажмите Enter для продолжения..." ;;
            6) return ;;
            *) echo -e "${RED}Неверный выбор!${NC}"; sleep 1 ;;
        esac
    done
} 