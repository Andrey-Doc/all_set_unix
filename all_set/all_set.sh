#!/bin/bash

# Цвета оформления
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
MAGENTA='\033[0;35m'
NC='\033[0m'

# Проверка зависимостей
check_dependencies() {
    local deps=("inxi" "dmidecode" "lshw" "iptables" "ip" "ss" "btop" "pgrep" "uptime" "iperf")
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

# Проверка прав root
check_root() {
  local silent=${1:-0}
if [ "$(id -u)" -ne 0 ]; then
    [ "$silent" -eq 0 ] && {
        echo -e "${YELLOW}Предупреждение: Этот скрипт требует root-прав.${NC}" >&2
        echo -e "${YELLOW}Используйте: sudo $0${NC}" >&2
    }
    return 1
fi
return 0
}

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

# Модуль 1: Системная информация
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

# Модуль 2: Управление процессами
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

# Вспомогательная функция для проверки IP адреса
validate_ip() {
    local ip=$1
    if [[ $ip =~ ^[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}(/[0-9]{1,2})?$ ]]; then
        return 0
    fi
    return 1
}

# Вспомогательная функция для проверки порта
validate_port() {
    local port=$1
    if [[ $port =~ ^[0-9]+$ ]] && [ "$port" -ge 1 ] && [ "$port" -le 65535 ]; then
        return 0
    fi
    return 1
}

# Модуль 3: Управление сетью и фаерволом
network_manager() {
    if ! check_root 1; then
        echo -e "${RED}Для управления сетью требуются права root!${NC}"
        return 1
    fi

    network_menu() {
        clear
        echo -e "${BLUE}═══════════════════════════════════════════════════${NC}"
        echo -e "${CYAN}           УПРАВЛЕНИЕ СЕТЬЮ И ФАЕРВОЛОМ         ${NC}"
        echo -e "${BLUE}═══════════════════════════════════════════════════${NC}"
        echo -e "1. Сетевые интерфейсы"
        echo -e "2. Настройка фаервола"
        echo -e "3. Управление NAT"
        echo -e "4. Сетевая статистика"
        echo -e "5. Проверить соединение"
        echo -e "6. Netstat"
        echo -e "7. VPN"
        echo -e "8. Вернуться в главное меню"
        read -p "Выберите опцию [1-8]: " net_choice
    }

    firewall_menu() {
        clear
        echo -e "${BLUE}═══════════════════════════════════════════════════${NC}"
        echo -e "${CYAN}           УПРАВЛЕНИЕ ФАЕРВОЛОМ (iptables)      ${NC}"
        echo -e "${BLUE}═══════════════════════════════════════════════════${NC}"
        echo -e "1. Показать правила"
        echo -e "2. Открыть порт"
        echo -e "3. Закрыть порт"
        echo -e "4. Сбросить правила"
        echo -e "5. Сохранить правила"
        echo -e "6. Вернуться назад"
        read -p "Выберите опцию [1-6]: " fw_choice
    }

    nat_menu() {
        clear
        echo -e "${BLUE}═══════════════════════════════════════════════════${NC}"
        echo -e "${CYAN}               УПРАВЛЕНИЕ NAT                  ${NC}"
        echo -e "${BLUE}═══════════════════════════════════════════════════${NC}"
        echo -e "1. Включить IP forwarding"
        echo -e "2. Настроить MASQUERADE"
        echo -e "3. Порт форвардинг"
        echo -e "4. Показать NAT-таблицу"
        echo -e "5. Вернуться назад"
        read -p "Выберите опцию [1-5]: " nat_choice
    }

    while true; do
        network_menu
        case $net_choice in
            1)
                ip -color addr show
                echo -e "\n${YELLOW}1. Включить интерфейс  2. Выключить интерфейс  3. Настроить IP${NC}"
                read -p "Выберите действие: " if_action
                case $if_action in
                    1|2)
                        read -p "Введите имя интерфейса: " iface
                        if ip link show "$iface" &>/dev/null; then
                            [ $if_action -eq 1 ] && sudo ip link set "$iface" up || sudo ip link set "$iface" down
                            echo -e "${GREEN}Операция выполнена успешно${NC}"
                        else
                            echo -e "${RED}Интерфейс $iface не найден${NC}"
                        fi
                        ;;
                    3)
                        read -p "Введите интерфейс: " iface
                        read -p "Введите IP/маску (например 192.168.1.10/24): " ip_addr
                        read -p "Введите шлюз: " gateway

                        if ! ip link show "$iface" &>/dev/null; then
                            echo -e "${RED}Интерфейс $iface не найден${NC}"
                            continue
                        fi

                        if ! validate_ip "$ip_addr"; then
                            echo -e "${RED}Неверный формат IP адреса${NC}"
                            continue
                        fi

                        if ! validate_ip "$gateway"; then
                            echo -e "${RED}Неверный формат шлюза${NC}"
                            continue
                        fi

                        if sudo ip addr flush dev "$iface" && \
                           sudo ip addr add "$ip_addr" dev "$iface" && \
                           sudo ip route add default via "$gateway"; then
                            echo -e "${GREEN}Настройка сети выполнена успешно${NC}"
                        else
                            echo -e "${RED}Ошибка при настройке сети${NC}"
                        fi
                        ;;
                esac
                ;;
            2)
                while true; do
                    firewall_menu
                    case $fw_choice in
                        1)
                            echo -e "${CYAN}Текущие правила iptables:${NC}"
                            sudo iptables -L -n -v --line-numbers
                            ;;
                        2)
                            read -p "Введите порт: " port
                            if ! validate_port "$port"; then
                                echo -e "${RED}Неверный порт! Допустимый диапазон: 1-65535${NC}"
                                continue
                            fi
                            if sudo iptables -C INPUT -p tcp --dport "$port" -j ACCEPT 2>/dev/null; then
                                echo -e "${YELLOW}Порт $port уже открыт${NC}"
                            else
                                sudo iptables -A INPUT -p tcp --dport "$port" -j ACCEPT
                                echo -e "${GREEN}Порт $port открыт${NC}"
                            fi
                            ;;
                        3)
                            read -p "Введите порт: " port
                            sudo iptables -A INPUT -p tcp --dport $port -j DROP
                            echo -e "${RED}Порт $port закрыт${NC}"
                            sleep 1 ;;
                        4)
                            sudo iptables -F
                            sudo iptables -X
                            sudo iptables -t nat -F
                            echo -e "${YELLOW}Правила сброшены${NC}"
                            sleep 1 ;;
                        5)
                            sudo iptables-save > /etc/iptables.rules
                            echo -e "${GREEN}Правила сохранены${NC}"
                            sleep 1 ;;
                        6) break ;;
                        *) echo -e "${RED}Неверный выбор!${NC}"; sleep 1 ;;
                    esac
                done ;;
            3)
                while true; do
                    nat_menu
                    case $nat_choice in
                        1)
                            echo 1 | sudo tee /proc/sys/net/ipv4/ip_forward
                            echo -e "${GREEN}IP forwarding включен${NC}"
                            sleep 1 ;;
                        2)
                            read -p "Введите выходной интерфейс (например eth0): " iface
                            sudo iptables -t nat -A POSTROUTING -o $iface -j MASQUERADE
                            echo -e "${GREEN}MASQUERADE настроен${NC}"
                            sleep 1 ;;
                        3)
                            read -p "Входной интерфейс: " in_iface
                            read -p "Внешний порт: " ext_port
                            read -p "Внутренний IP: " int_ip
                            read -p "Внутренний порт: " int_port
                            sudo iptables -t nat -A PREROUTING -i $in_iface -p tcp --dport $ext_port -j DNAT --to $int_ip:$int_port
                            echo -e "${GREEN}Порт $ext_port перенаправлен на $int_ip:$int_port${NC}"
                            sleep 1 ;;
                        4) sudo iptables -t nat -L -n -v --line-numbers ;;
                        5) break ;;
                        *) echo -e "${RED}Неверный выбор!${NC}"; sleep 1 ;;
                    esac
                done ;;
            4)
                ss -tulpn
                read -p "Нажмите Enter для продолжения..." ;;
            5)
            read -p "Введите адрес для проверки: " host
           echo -e "\n1. Обычная проверка (ping)"
           echo -e "2. Трассировка маршрута (mtr)"
           echo -e "3. Трассировка маршрута (traceroute)"
           echo -e "4. Скорость соединения (iperf)"
           echo -e "5. Проверка диапазона (fping)"
           echo -e "6. Проверка диапазона (nmap)"
           read -p "Выберите метод [1-6]: " net_test_choice
           case $net_test_choice in
               1) ping -c 4 $host ;;
               2) mtr $host ;;
               3) traceroute $host ;;
               4) read -p "Введите порт " port
               iperf -c $host -p $port ;;
               5) read -p "Введите маску (/24)" mask
               fping -g -a $host/$mask -s ;;
               6) read -p "Введите маску (/24)" mask
               OUTPUT="scan_result.csv"
               # Заголовок CSV
               echo "IP,Hostname,Ports" > "$OUTPUT"

               # Сканируем сеть
               nmap -sP "$host/$mask" -oG - | awk '/Up$/{print $2}' | while read ip; do
                 HOST=$(nmap -sL "$ip" | grep "Nmap scan report" | awk '{print $NF}')
                 PORTS=$(nmap -Pn -p- --min-rate=1000 --open "$ip" | awk '/^[0-9]+\/tcp/ {printf "%s; ", $1}')
                 echo "$ip,$HOST,\"$PORTS\"" >> "$OUTPUT"
               done
               cat scan_result.csv ;;

               *) echo -e "${RED}Неверный выбор!${NC}" ;;
           esac
           read -p "Нажмите Enter для продолжения..." ;;
            6) echo -e "Netstat(ss)"
                echo -e "\n1. Маршруты"
                echo -e "2. Занятые порты"
                read -p "Выберите действие [1-2]: " netstat
            case $netstat in
                1)  ss -rn ;;
                2)  ss -tulpn ;;
                *) echo -e "${RED}Неверный выбор!${NC}" ;;
            esac
            read -p "Нажмите Enter для продолжения..." ;;

            7)  echo -e "\n1.Wireguard"
                echo -e "2.ShadowSocks"
                echo -e "3.L2tp"
                read -p "Выберите протокол [1-3]: " vpn
            case $vpn in
                1) wg show ;;
                2) echo -e "пока в разработке" ;;
                3) echo -e "пока в разработке" ;;
            esac
            read -p "Нажмите Enter для продолжения..." ;;

            8) return ;;
            *) echo -e "${RED}Неверный выбор!${NC}"; sleep 1 ;;
        esac
    done
}

# Модуль 4: Мониторинг ресурсов
resource_monitor() {
    clear
    btop 2>/dev/null || top
}

# Модуль 5: Сервисы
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

# Модуль 6: Сохранение отчета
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

# Основной цикл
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
