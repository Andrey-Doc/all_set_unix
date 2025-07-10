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

# TODO: network_manager вынести в отдельный модуль
# TODO: реализовать подключение network_manager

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
