#!/bin/bash
source "$(dirname \"$BASH_SOURCE\")/colors.sh"
source "$(dirname \"$BASH_SOURCE\")/root_check.sh"
source "$(dirname \"$BASH_SOURCE\")/utils.sh"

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
        echo -e "5. Мониторинг сетевого трафика"
        echo -e "6. Проверить соединение"
        echo -e "7. Netstat"
        echo -e "8. VPN"
        echo -e "9. Вернуться в главное меню"
        read -p "Выберите опцию [1-9]: " net_choice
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

    traffic_menu() {
        clear
        echo -e "${BLUE}═══════════════════════════════════════════════════${NC}"
        echo -e "${CYAN}        МОНИТОРИНГ СЕТЕВОГО ТРАФИКА             ${NC}"
        echo -e "${BLUE}═══════════════════════════════════════════════════${NC}"
        echo -e "1. cbm"
        echo -e "2. bmon"
        echo -e "3. Назад"
        read -p "Выберите опцию [1-3]: " traffic_choice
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
                while true; do
                    traffic_menu
                    case $traffic_choice in
                        1)
                            timeout 2 cbm
                            #read -p "Нажмите Enter для продолжения..." ;;
                        2)
                            timeout 2 bmon -p
                            #read -p "Нажмите Enter для продолжения..." ;;
                        3)
                            break ;;
                        *)
                            echo -e "${RED}Неверный выбор!${NC}"; sleep 1 ;;
                    esac
                done ;;
            6)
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
            7) echo -e "Netstat(ss)"
                echo -e "\n1. Маршруты"
                echo -e "2. Занятые порты"
                read -p "Выберите действие [1-2]: " netstat
            case $netstat in
                1)  ss -rn ;;
                2)  ss -tulpn ;;
                *) echo -e "${RED}Неверный выбор!${NC}" ;;
            esac
            read -p "Нажмите Enter для продолжения..." ;;

            8)  echo -e "\n1.Wireguard"
                echo -e "2.ShadowSocks"
                echo -e "3.L2tp"
                read -p "Выберите протокол [1-3]: " vpn
            case $vpn in
                1) wg show ;;
                2) echo -e "пока в разработке" ;;
                3) echo -e "пока в разработке" ;;
            esac
            read -p "Нажмите Enter для продолжения..." ;;

            9) return ;;
            *) echo -e "${RED}Неверный выбор!${NC}"; sleep 1 ;;
        esac
    done
} 