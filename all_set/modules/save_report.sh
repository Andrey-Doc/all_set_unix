#!/bin/bash
source "$(dirname \"$BASH_SOURCE\")/colors.sh"

save_report() {
    local report_dir="reports"
    local report_file="$report_dir/system_report_$(date +%Y-%m-%d_%H-%M-%S).log"

    # Создаем директорию для отчетов, если она не существует
    if ! mkdir -p "$report_dir"; then
        echo -e "${RED}Ошибка: Не удалось создать директорию для отчетов${NC}"
        return 1
    fi

    echo -e "${BLUE}Создание отчета...${NC}"

    {
        echo "=== Отчет о системе ==="
        echo "Дата создания: $(date)"
        echo "Имя хоста: $(hostname)"
        echo "Пользователь: $(whoami)"
        echo -e "\n=== Системная информация ==="
        if ! inxi -Fxxxza 2>/dev/null; then
            echo "Ошибка: Не удалось получить системную информацию"
        fi

        echo -e "\n=== Аппаратные характеристики ==="
        if ! sudo dmidecode -t system 2>/dev/null; then
            echo "Ошибка: Не удалось получить аппаратные характеристики"
        fi

        echo -e "\n=== Сетевые настройки ==="
        if ! ip a 2>/dev/null; then
            echo "Ошибка: Не удалось получить сетевые настройки"
        fi

        echo -e "\n=== Правила фаервола ==="
        if ! sudo iptables -L -n -v 2>/dev/null; then
            echo "Ошибка: Не удалось получить правила фаервола"
        fi

        echo -e "\n=== Активные процессы ==="
        if ! ps aux --sort=-%mem 2>/dev/null; then
            echo "Ошибка: Не удалось получить список процессов"
        fi
    } > "$report_file"

    if [ -f "$report_file" ]; then
        echo -e "${GREEN}Отчет успешно сохранен в:${NC} ${YELLOW}$report_file${NC}"
        echo -e "Размер отчета: $(du -h "$report_file" | cut -f1)"
    else
        echo -e "${RED}Ошибка: Не удалось создать отчет${NC}"
        return 1
    fi

    sleep 2
} 