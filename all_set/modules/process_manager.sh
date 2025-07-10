#!/bin/bash
source "$(dirname "$BASH_SOURCE")/colors.sh"

process_manager() {
    show_process_menu() {
        clear
        echo -e "${BLUE}═══════════════════════════════════════════════════${NC}"
        echo -e "${CYAN}             УПРАВЛЕНИЕ ПРОЦЕССАМИ               ${NC}"
        echo -e "${BLUE}═══════════════════════════════════════════════════${NC}"
        echo -e "1. Список процессов"
        echo -e "2. Поиск по имени"
        echo -e "3. Поиск по PID"
        echo -e "4. Завершить процесс"
        echo -e "5. Изменить приоритет"
        echo -e "6. Реальный мониторинг"
        echo -e "7. Вернуться в главное меню"
        read -p "Выберите опцию [1-7]: " proc_choice
    }

    while true; do
        show_process_menu
        case $proc_choice in
            1)
                ps aux --sort=-%mem | awk 'NR<=20 {printf "%-10s %-15s %-10s %-10s %-12s %s\n", $2, $1, $3, $4, $9, $11}'
                read -p "Нажмите Enter для продолжения..." ;;
            2)
                read -p "Введите имя процесса: " pname
                pgrep -l "$pname"
                read -p "Нажмите Enter для продолжения..." ;;
            3)
                read -p "Введите PID процесса: " pid
                ps -p "$pid" -o pid,ppid,user,%cpu,%mem,cmd
                read -p "Нажмите Enter для продолжения..." ;;
            4)
                read -p "Введите PID для завершения: " pid
                if ps -p "$pid" > /dev/null; then
                    kill -9 "$pid" 2>/dev/null
                    echo -e "${GREEN}Процесс $pid завершен${NC}"
                else
                    echo -e "${RED}Процесс не найден!${NC}"
                fi
                sleep 2 ;;
            5)
                read -p "Введите PID процесса: " pid
                read -p "Введите новый приоритет (-20 до 19): " priority
                if renice "$priority" -p "$pid" &>/dev/null; then
                    echo -e "${GREEN}Приоритет изменен${NC}"
                else
                    echo -e "${RED}Ошибка изменения приоритета${NC}"
                fi
                sleep 2 ;;
            6) htop ;;
            7) return ;;
            *) echo -e "${RED}Неверный выбор!${NC}"; sleep 1 ;;
        esac
    done
} 