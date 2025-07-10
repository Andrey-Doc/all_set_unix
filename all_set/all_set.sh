#!/bin/bash

# Подключаем модули
source modules/colors.sh
source modules/dependencies.sh
source modules/root_check.sh
source modules/system_info.sh
source modules/process_manager.sh
source modules/resource_monitor.sh
source modules/services_menu.sh
source modules/save_report.sh
source modules/utils.sh
source modules/network_manager.sh

# Главное меню
main_menu() {
    clear
    echo -e "${BLUE}═══════════════════════════════════════════════════${NC}"
    echo -e "${MAGENTA}     Doc Linux Management Toolkit v4.0     ${NC}"
    echo -e "${BLUE}═══════════════════════════════════════════════════${NC}"
    echo -e "1. 🖥️  Системная информация"
    echo -e "2. 🛠️  Управление процессами"
    echo -e "3. 🌐 Управление сетью и фаерволом"
    echo -e "4. 📊 Мониторинг ресурсов"
    echo -e "5. Сервисы"
    echo -e "6. 📁 Сохранить отчет"
    echo -e "7. 🚪 Выход"
    echo -e "${BLUE}═══════════════════════════════════════════════════${NC}"
    read -p "Выберите раздел [1-7]: " main_choice
}

# CLI режим для Telegram-бота и автоматизации
if [[ -n "$1" ]]; then
    check_dependencies
    case "$1" in
        info)
            system_info_cli=1
            # Выводим только общую инфу (без меню)
            echo -e "${GREEN}Общая информация:${NC}"
            inxi -SMCGxx
            echo -e "\n${GREEN}Аппаратные характеристики:${NC}"
            sudo dmidecode -t system
            sudo lshw -short
            echo -e "\n${GREEN}Информация о дисках:${NC}"
            lsblk -o NAME,MODEL,SIZE,TYPE,MOUNTPOINT
            echo -e "\n${YELLOW}Использование дисков:${NC}"
            df -hT
            echo -e "\n${GREEN}Температура:${NC}"
            sensors 2>/dev/null || echo "Не удалось получить данные"
            exit 0
            ;;
        processes)
            ps aux --sort=-%mem | awk 'NR<=20 {printf "%-10s %-15s %-10s %-10s %-12s %s\n", $2, $1, $3, $4, $9, $11}'
            exit 0
            ;;
        network)
            ip -color addr show
            ss -tulpn
            exit 0
            ;;
        report)
            save_report
            exit 0
            ;;
        monitor)
            btop 2>/dev/null | head -n 40 || top -b -n 1 | head -n 40
            exit 0
            ;;
        services)
            systemd-analyze blame 2>/dev/null || echo "systemd-analyze недоступен"
            exit 0
            ;;
        *)
            echo "Неизвестная команда. Доступно: info, processes, network, report, monitor, services"
            exit 1
            ;;
    esac
fi

# Интерактивный режим
check_dependencies
while true; do
    main_menu
    case $main_choice in
        1) system_info ;;
        2) process_manager ;;
        3) check_root && network_manager ;;
        4) resource_monitor ;;
        5) services_menu ;;
        6) save_report ;;
        7) echo -e "${GREEN}Выход...${NC}"; exit 0 ;;
        *) echo -e "${RED}Неверный выбор!${NC}"; sleep 1 ;;
    esac
done
