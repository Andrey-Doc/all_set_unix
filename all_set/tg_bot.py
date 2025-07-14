import subprocess
import os
import json
import asyncio
import html
import re
from aiogram import Bot, Dispatcher, F
from aiogram.filters import Command
from aiogram.types import Message, ReplyKeyboardMarkup, KeyboardButton, FSInputFile

MAX_TG_MSG = 3900

# Загружаем секреты из bot_secrets.json
with open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'bot_secrets.json')) as f:
    secrets = json.load(f)
API_TOKEN = secrets['api_token']
ALLOWED_CHAT_ID = secrets['allowed_chat_id']

bot = Bot(token=API_TOKEN)
dp = Dispatcher()

WORKDIR = os.path.dirname(os.path.abspath(__file__))

# Главное меню, как в bash-скрипте
main_menu_kb = ReplyKeyboardMarkup(
    keyboard=[
        [KeyboardButton(text="🖥️ Системная информация")],
        [KeyboardButton(text="🛠️ Управление процессами")],
        [KeyboardButton(text="🌐 Сеть и фаервол")],
        [KeyboardButton(text="📊 Мониторинг ресурсов")],
        [KeyboardButton(text="Сервисы")],
        [KeyboardButton(text="📁 Сохранить отчет")],
        [KeyboardButton(text="🚪 Выход")]
    ],
    resize_keyboard=True
)

# Вложенное меню для системной информации
system_info_kb = ReplyKeyboardMarkup(
    keyboard=[
        [KeyboardButton(text="Общая информация")],
        [KeyboardButton(text="Аппаратные характеристики")],
        [KeyboardButton(text="Информация о дисках")],
        [KeyboardButton(text="Информация о USB-устройствах")],
        [KeyboardButton(text="Температура компонентов")],
        [KeyboardButton(text="⬅️ Назад (инфо)")]
    ],
    resize_keyboard=True
)

# Вложенное меню для управления процессами
process_menu_kb = ReplyKeyboardMarkup(
    keyboard=[
        [KeyboardButton(text="Список процессов")],
        [KeyboardButton(text="Поиск по имени")],
        [KeyboardButton(text="Поиск по PID")],
        [KeyboardButton(text="Завершить процесс")],
        [KeyboardButton(text="Изменить приоритет")],
        [KeyboardButton(text="Реальный мониторинг")],
        [KeyboardButton(text="⬅️ Назад (процессы)")]
    ],
    resize_keyboard=True
)

# Вложенное меню для сети и фаервола
network_menu_kb = ReplyKeyboardMarkup(
    keyboard=[
        [KeyboardButton(text="Сетевые интерфейсы")],
        [KeyboardButton(text="Настройка фаервола")],
        [KeyboardButton(text="Управление NAT")],
        [KeyboardButton(text="Сетевая статистика")],
        [KeyboardButton(text="Мониторинг сетевого трафика")],
        [KeyboardButton(text="Проверить соединение")],
        [KeyboardButton(text="Netstat")],
        [KeyboardButton(text="VPN")],
        [KeyboardButton(text="⬅️ Назад (сеть)")]
    ],
    resize_keyboard=True
)

traffic_menu_kb = ReplyKeyboardMarkup(
    keyboard=[
        [KeyboardButton(text="cbm")],
        [KeyboardButton(text="bmon")],
        [KeyboardButton(text="⬅️ Назад (трафик)")]
    ],
    resize_keyboard=True
)

# Вложенное меню для проверки соединения
check_menu_kb = ReplyKeyboardMarkup(
    keyboard=[
        [KeyboardButton(text="Обычная проверка (ping)")],
        [KeyboardButton(text="Трассировка маршрута (mtr)")],
        [KeyboardButton(text="Трассировка маршрута (traceroute)")],
        [KeyboardButton(text="Скорость соединения (iperf)")],
        [KeyboardButton(text="Проверка диапазона (fping)")],
        [KeyboardButton(text="Проверка диапазона (nmap)")],
        [KeyboardButton(text="⬅️ Назад (проверка)")]
    ],
    resize_keyboard=True
)

services_menu_kb = ReplyKeyboardMarkup(
    keyboard=[
        [KeyboardButton(text="Анализ общего времени загрузки")],
        [KeyboardButton(text="Поиск медленных сервисов")],
        [KeyboardButton(text="Граф зависимостей сервисов")],
        [KeyboardButton(text="⬅️ Назад (сервисы)")]
    ],
    resize_keyboard=True
)

def run_script(arg):
    try:
        result = subprocess.run(['bash', os.path.join(WORKDIR, 'all_set.sh'), arg], capture_output=True, text=True, timeout=60)
        output = result.stdout.strip()
        if len(output) > 3900:
            output = output[-3900:]
        return output or 'Нет данных.'
    except Exception as e:
        return f'Ошибка запуска: {e}'

def clean_output(output):
    # Удаляем ANSI escape-последовательности (цвета)
    ansi_escape = re.compile(r'\x1B[@-_][0-?]*[ -/]*[@-~]')
    output = ansi_escape.sub('', output)
    # Заменяем табуляцию на 4 пробела
    output = output.replace('\t', '    ')
    # Приводим к нормальным строкам
    output = output.replace('\r\n', '\n').replace('\r', '\n')
    output = '\n'.join(line.rstrip() for line in output.split('\n'))
    return output

def highlight_ips(text):
    # IPv4 и IPv6 с маской
    ip_pattern = re.compile(r'((?:[0-9]{1,3}\.){3}[0-9]{1,3}/[0-9]{1,2}|[a-fA-F0-9:]+/[0-9]{1,3})')
    return ip_pattern.sub(r'[IP: \1]', text)

async def send_output(output, message, filename="output.txt"):
    output = clean_output(output)
    safe_output = html.escape(output)
    if not safe_output.strip():
        await message.answer("Нет данных для отображения или утилита не поддерживает неинтерактивный режим.")
        return
    if len(safe_output) > MAX_TG_MSG:
        filepath = os.path.join(WORKDIR, filename)
        with open(filepath, "w", encoding="utf-8") as f:
            f.write(output)
        await message.answer_document(FSInputFile(filepath), caption="Вывод слишком длинный, отправлен файлом.")
        safe_output = safe_output[:MAX_TG_MSG] + '\n... (output truncated, see file)'
    await message.answer(f"<pre>{safe_output}</pre>", parse_mode='HTML')

@dp.message(Command('start', 'help', 'menu'))
async def send_welcome(message: Message):
    if message.chat.id != ALLOWED_CHAT_ID:
        return
    await message.answer(
        "Выберите действие:",
        reply_markup=main_menu_kb
    )

# --- Вложенное меню: Системная информация ---
@dp.message(F.text == "🖥️ Системная информация")
async def system_info_menu(message: Message):
    if message.chat.id != ALLOWED_CHAT_ID:
        return
    await message.answer("Выберите раздел:", reply_markup=system_info_kb)

@dp.message(F.text == "Общая информация")
async def sysinfo_overview(message: Message):
    if message.chat.id != ALLOWED_CHAT_ID:
        return
    # Только общая информация (аналогично пункту 1 в bash-скрипте)
    output = subprocess.run(['inxi', '-SMCGxx'], capture_output=True, text=True).stdout.strip()
    await send_output(output, message)

@dp.message(F.text == "Аппаратные характеристики")
async def sysinfo_hw(message: Message):
    if message.chat.id != ALLOWED_CHAT_ID:
        return
    out1 = subprocess.run(['sudo', 'dmidecode', '-t', 'system'], capture_output=True, text=True).stdout.strip()
    out2 = subprocess.run(['sudo', 'lshw', '-short'], capture_output=True, text=True).stdout.strip()
    output = out1 + '\n' + out2
    await send_output(output, message)

@dp.message(F.text == "Информация о дисках")
async def sysinfo_disks(message: Message):
    if message.chat.id != ALLOWED_CHAT_ID:
        return
    out1 = subprocess.run(['lsblk', '-o', 'NAME,MODEL,SIZE,TYPE,MOUNTPOINT'], capture_output=True, text=True).stdout.strip()
    out2 = subprocess.run(['df', '-hT'], capture_output=True, text=True).stdout.strip()
    output = out1 + '\n' + out2
    await send_output(output, message)

@dp.message(F.text == "Информация о USB-устройствах")
async def sysinfo_usb(message: Message):
    if message.chat.id != ALLOWED_CHAT_ID:
        return
    output = subprocess.run(['lsusb'], capture_output=True, text=True).stdout.strip()
    await send_output(output, message)

@dp.message(F.text == "Температура компонентов")
async def sysinfo_temp(message: Message):
    if message.chat.id != ALLOWED_CHAT_ID:
        return
    output = subprocess.run(['sensors'], capture_output=True, text=True).stdout.strip()
    if not output:
        output = "Не удалось получить данные"
    await send_output(output, message)

@dp.message(F.text == "⬅️ Назад (инфо)")
async def back_to_main_from_info(message: Message):
    if message.chat.id != ALLOWED_CHAT_ID:
        return
    await message.answer("Главное меню:", reply_markup=main_menu_kb)

# --- Вложенное меню: Управление процессами ---
@dp.message(F.text == "🛠️ Управление процессами")
async def process_menu(message: Message):
    if message.chat.id != ALLOWED_CHAT_ID:
        return
    await message.answer("Выберите действие:", reply_markup=process_menu_kb)

@dp.message(F.text == "Список процессов")
async def process_list(message: Message):
    if message.chat.id != ALLOWED_CHAT_ID:
        return
    output = subprocess.run(['ps', 'aux', '--sort=-%mem'], capture_output=True, text=True).stdout.strip()
    lines = output.splitlines()
    output = '\n'.join(lines[:21])  # 20 процессов + заголовок
    await send_output(output, message)

@dp.message(F.text == "Поиск по имени")
async def process_search_name(message: Message):
    if message.chat.id != ALLOWED_CHAT_ID:
        return
    await message.answer("Введите имя процесса для поиска:")
    dp.process_search_state = 'name'

@dp.message(F.text == "Поиск по PID")
async def process_search_pid(message: Message):
    if message.chat.id != ALLOWED_CHAT_ID:
        return
    await message.answer("Введите PID процесса для поиска:")
    dp.process_search_state = 'pid'

@dp.message(F.text == "Завершить процесс")
async def process_kill(message: Message):
    if message.chat.id != ALLOWED_CHAT_ID:
        return
    await message.answer("Введите PID процесса для завершения:")
    dp.process_search_state = 'kill'

@dp.message(F.text == "Изменить приоритет")
async def process_renice(message: Message):
    if message.chat.id != ALLOWED_CHAT_ID:
        return
    await message.answer("Введите PID процесса для изменения приоритета:")
    dp.process_search_state = 'renice_pid'

@dp.message(F.text == "Реальный мониторинг")
async def process_htop(message: Message):
    if message.chat.id != ALLOWED_CHAT_ID:
        return
    output = subprocess.run(['top', '-b', '-n', '1'], capture_output=True, text=True).stdout.strip()
    await send_output(output, message)

# Обработка ввода после выбора поиска/kill/renice
@dp.message(lambda message: getattr(dp, 'process_search_state', None) is not None)
async def process_dynamic_input(message: Message):
    if message.chat.id != ALLOWED_CHAT_ID:
        return
    state = getattr(dp, 'process_search_state', None)
    if not state:
        return
    if state == 'name':
        pname = message.text.strip()
        output = subprocess.run(['pgrep', '-l', pname], capture_output=True, text=True).stdout.strip()
        await send_output(output, message)
    elif state == 'pid':
        pid = message.text.strip()
        output = subprocess.run(['ps', '-p', pid, '-o', 'pid,ppid,user,%cpu,%mem,cmd'], capture_output=True, text=True).stdout.strip()
        await send_output(output, message)
    elif state == 'kill':
        pid = message.text.strip()
        result = subprocess.run(['kill', '-9', pid], capture_output=True, text=True)
        if result.returncode == 0:
            await message.answer(f"Процесс {pid} завершён")
        else:
            await message.answer(f"Ошибка завершения процесса {pid}: {result.stderr}")
    elif state == 'renice_pid':
        await message.answer("Введите новый приоритет (-20 до 19):")
        dp.process_search_state = ('renice_priority', message.text.strip())
        return
    elif isinstance(state, tuple) and state[0] == 'renice_priority':
        pid = state[1]
        priority = message.text.strip()
        result = subprocess.run(['renice', priority, '-p', pid], capture_output=True, text=True)
        if result.returncode == 0:
            await message.answer(f"Приоритет процесса {pid} изменён на {priority}")
        else:
            await message.answer(f"Ошибка изменения приоритета: {result.stderr}")
    dp.process_search_state = None

@dp.message(F.text == "⬅️ Назад (процессы)")
async def back_to_main_from_process(message: Message):
    if message.chat.id != ALLOWED_CHAT_ID:
        return
    await message.answer("Главное меню:", reply_markup=main_menu_kb)

# --- Вложенное меню: Сеть и фаервол ---
@dp.message(F.text == "🌐 Сеть и фаервол")
async def network_menu(message: Message):
    if message.chat.id != ALLOWED_CHAT_ID:
        return
    await message.answer("Выберите действие:", reply_markup=network_menu_kb)

@dp.message(F.text == "Сетевые интерфейсы")
async def network_interfaces(message: Message):
    if message.chat.id != ALLOWED_CHAT_ID:
        return
    output = subprocess.run(['ip', 'addr', 'show'], capture_output=True, text=True).stdout.strip()
    # Для файла — подсветка IP
    file_output = highlight_ips(clean_output(output))
    safe_output = html.escape(clean_output(output))
    if len(safe_output) > MAX_TG_MSG:
        filepath = os.path.join(WORKDIR, "output.txt")
        with open(filepath, "w", encoding="utf-8") as f:
            f.write(file_output)
        await message.answer_document(FSInputFile(filepath), caption="Вывод слишком длинный, отправлен файлом.")
        safe_output = safe_output[:MAX_TG_MSG] + '\n... (output truncated, see file)'
    await message.answer(f"<pre>{safe_output}</pre>", parse_mode='HTML')

@dp.message(F.text == "Настройка фаервола")
async def network_firewall(message: Message):
    if message.chat.id != ALLOWED_CHAT_ID:
        return
    output = subprocess.run(['sudo', 'iptables', '-L', '-n', '-v', '--line-numbers'], capture_output=True, text=True).stdout.strip()
    await send_output(output, message)

@dp.message(F.text == "Управление NAT")
async def network_nat(message: Message):
    if message.chat.id != ALLOWED_CHAT_ID:
        return
    output = subprocess.run(['sudo', 'iptables', '-t', 'nat', '-L', '-n', '-v', '--line-numbers'], capture_output=True, text=True).stdout.strip()
    await send_output(output, message)

@dp.message(F.text == "Сетевая статистика")
async def network_stats(message: Message):
    if message.chat.id != ALLOWED_CHAT_ID:
        return
    output = subprocess.run(['ss', '-tulpn'], capture_output=True, text=True).stdout.strip()
    await send_output(output, message)

@dp.message(F.text == "Мониторинг сетевого трафика")
async def traffic_menu(message: Message):
    if message.chat.id != ALLOWED_CHAT_ID:
        return
    await message.answer("Выберите утилиту для мониторинга трафика:", reply_markup=traffic_menu_kb)

@dp.message(F.text == "cbm")
async def traffic_cbm(message: Message):
    if message.chat.id != ALLOWED_CHAT_ID:
        return
    await message.answer("Отчет будет отправлен через 60 секунд... Идёт сбор данных")
    await asyncio.sleep(1)  # чтобы сообщение появилось сразу
    output = subprocess.run(['timeout', '60', 'cbm'], capture_output=True, text=True).stdout.strip()
    await send_output(output, message)

@dp.message(F.text == "bmon")
async def traffic_bmon(message: Message):
    if message.chat.id != ALLOWED_CHAT_ID:
        return
    await message.answer("Отчет будет отправлен через 60 секунд...Идёт сбор данных")
    await asyncio.sleep(1)
    output = subprocess.run(['timeout', '60', 'bmon'], capture_output=True, text=True).stdout.strip()
    await send_output(output, message)

@dp.message(F.text == "Проверить соединение")
async def check_menu(message: Message):
    if message.chat.id != ALLOWED_CHAT_ID:
        return
    await message.answer("Выберите метод:", reply_markup=check_menu_kb)
    dp.check_state = None

@dp.message(F.text == "Обычная проверка (ping)")
async def check_ping_prompt(message: Message):
    if message.chat.id != ALLOWED_CHAT_ID:
        return
    await message.answer("Введите адрес для ping:")
    dp.check_state = 'ping'

@dp.message(F.text == "Трассировка маршрута (mtr)")
async def check_mtr_prompt(message: Message):
    if message.chat.id != ALLOWED_CHAT_ID:
        return
    await message.answer("Введите адрес для mtr:")
    dp.check_state = 'mtr'

@dp.message(F.text == "Трассировка маршрута (traceroute)")
async def check_traceroute_prompt(message: Message):
    if message.chat.id != ALLOWED_CHAT_ID:
        return
    await message.answer("Введите адрес для traceroute:")
    dp.check_state = 'traceroute'

@dp.message(F.text == "Скорость соединения (iperf)")
async def check_iperf_prompt_host(message: Message):
    if message.chat.id != ALLOWED_CHAT_ID:
        return
    await message.answer("Введите адрес для iperf:")
    dp.check_state = 'iperf_host'

@dp.message(F.text == "Проверка диапазона (fping)")
async def check_fping_prompt(message: Message):
    if message.chat.id != ALLOWED_CHAT_ID:
        return
    await message.answer("Введите адрес сети (например 192.168.1.0):")
    dp.check_state = 'fping_host'

@dp.message(F.text == "Проверка диапазона (nmap)")
async def check_nmap_prompt(message: Message):
    if message.chat.id != ALLOWED_CHAT_ID:
        return
    await message.answer("Введите адрес сети (например 192.168.1.0):")
    dp.check_state = 'nmap_host'

@dp.message(F.text == "⬅️ Назад (проверка)")
async def back_to_network_menu_from_check(message: Message):
    if message.chat.id != ALLOWED_CHAT_ID:
        return
    await message.answer("Меню 'Сеть и фаервол':", reply_markup=network_menu_kb)
    dp.check_state = None

# Обработка параметров для проверки соединения
@dp.message(lambda message: getattr(dp, 'check_state', None) is not None)
async def check_dynamic_input(message: Message):
    if message.chat.id != ALLOWED_CHAT_ID:
        return
    state = getattr(dp, 'check_state', None)
    if not state:
        return
    if state == 'ping':
        host = message.text.strip()
        output = subprocess.run(['ping', '-c', '4', host], capture_output=True, text=True).stdout.strip()
        await send_output(output, message)
        dp.check_state = None
    elif state == 'mtr':
        host = message.text.strip()
        output = subprocess.run(['mtr', '-r', '-c', '10', host], capture_output=True, text=True).stdout.strip()
        await send_output(output, message)
        dp.check_state = None
    elif state == 'traceroute':
        host = message.text.strip()
        output = subprocess.run(['traceroute', host], capture_output=True, text=True).stdout.strip()
        await send_output(output, message)
        dp.check_state = None
    elif state == 'iperf_host':
        host = message.text.strip()
        await message.answer("Введите порт для iperf:")
        dp.check_state = ('iperf_port', host)
    elif isinstance(state, tuple) and state[0] == 'iperf_port':
        host = state[1]
        port = message.text.strip()
        output = subprocess.run(['iperf', '-c', host, '-p', port], capture_output=True, text=True).stdout.strip()
        await send_output(output, message)
        dp.check_state = None
    elif state == 'fping_host':
        host = message.text.strip()
        await message.answer("Введите маску (например 24):")
        dp.check_state = ('fping_mask', host)
    elif isinstance(state, tuple) and state[0] == 'fping_mask':
        host = state[1]
        mask = message.text.strip()
        output = subprocess.run(['fping', '-g', '-a', f'{host}/{mask}', '-s'], capture_output=True, text=True).stdout.strip()
        await send_output(output, message)
        dp.check_state = None
    elif state == 'nmap_host':
        host = message.text.strip()
        await message.answer("Введите маску (например 24):")
        dp.check_state = ('nmap_mask', host)
    elif isinstance(state, tuple) and state[0] == 'nmap_mask':
        host = state[1]
        mask = message.text.strip()
        output = subprocess.run(['nmap', '-sP', f'{host}/{mask}'], capture_output=True, text=True).stdout.strip()
        await send_output(output, message)
        dp.check_state = None

@dp.message(F.text == "Netstat")
async def network_netstat(message: Message):
    if message.chat.id != ALLOWED_CHAT_ID:
        return
    output = subprocess.run(['ss', '-rn'], capture_output=True, text=True).stdout.strip()
    await send_output(output, message)

@dp.message(F.text == "VPN")
async def network_vpn(message: Message):
    if message.chat.id != ALLOWED_CHAT_ID:
        return
    output = subprocess.run(['wg', 'show'], capture_output=True, text=True).stdout.strip()
    if not output:
        output = "Wireguard не настроен или отсутствует."
    await send_output(output, message)

@dp.message(F.text == "⬅️ Назад (трафик)")
async def back_to_network_menu_from_traffic(message: Message):
    if message.chat.id != ALLOWED_CHAT_ID:
        return
    await message.answer("Меню 'Сеть и фаервол':", reply_markup=network_menu_kb)

# Обработка ввода адреса для ping
@dp.message(lambda message: getattr(dp, 'network_state', None) is not None)
async def network_dynamic_input(message: Message):
    if message.chat.id != ALLOWED_CHAT_ID:
        return
    state = getattr(dp, 'network_state', None)
    if not state:
        return
    if state == 'ping':
        host = message.text.strip()
        output = subprocess.run(['ping', '-c', '4', host], capture_output=True, text=True).stdout.strip()
        await send_output(output, message)
        dp.network_state = None

@dp.message(F.text == "⬅️ Назад (сеть)")
async def back_to_main_from_network(message: Message):
    if message.chat.id != ALLOWED_CHAT_ID:
        return
    await message.answer("Главное меню:", reply_markup=main_menu_kb)

# --- Главное меню ---
@dp.message(F.text == "📊 Мониторинг ресурсов")
async def monitor_btn(message: Message):
    if message.chat.id != ALLOWED_CHAT_ID:
        return
    output = run_script('monitor')
    await send_output(output, message)

@dp.message(F.text == "Сервисы")
async def services_menu(message: Message):
    if message.chat.id != ALLOWED_CHAT_ID:
        return
    await message.answer("Выберите действие:", reply_markup=services_menu_kb)

@dp.message(F.text == "Анализ общего времени загрузки")
async def services_analyze(message: Message):
    output = subprocess.run(['systemd-analyze'], capture_output=True, text=True).stdout.strip()
    await send_output(output, message)

@dp.message(F.text == "Поиск медленных сервисов")
async def services_blame(message: Message):
    output = subprocess.run(['systemd-analyze', 'blame'], capture_output=True, text=True).stdout.strip()
    await send_output(output, message)

@dp.message(F.text == "Граф зависимостей сервисов")
async def services_chain(message: Message):
    output = subprocess.run(['systemd-analyze', 'critical-chain'], capture_output=True, text=True).stdout.strip()
    await send_output(output, message)

@dp.message(F.text == "⬅️ Назад (сервисы)")
async def back_to_main_from_services(message: Message):
    await message.answer("Главное меню:", reply_markup=main_menu_kb)

@dp.message(F.text == "📁 Сохранить отчет")
async def report_btn(message: Message):
    if message.chat.id != ALLOWED_CHAT_ID:
        return
    output = run_script('report')
    await send_output(output, message)

@dp.message(F.text == "🚪 Выход")
async def exit_btn(message: Message):
    if message.chat.id != ALLOWED_CHAT_ID:
        return
    await message.answer("Меню скрыто. Для возврата отправьте /start или /menu", reply_markup=ReplyKeyboardMarkup(keyboard=[], resize_keyboard=True))

# Старые команды тоже работают
@dp.message(Command('info'))
async def sys_info(message: Message):
    if message.chat.id != ALLOWED_CHAT_ID:
        return
    output = run_script('info')
    await send_output(output, message)

@dp.message(Command('processes'))
async def processes(message: Message):
    if message.chat.id != ALLOWED_CHAT_ID:
        return
    output = run_script('processes')
    await send_output(output, message)

@dp.message(Command('network'))
async def network(message: Message):
    if message.chat.id != ALLOWED_CHAT_ID:
        return
    output = run_script('network')
    await send_output(output, message)

@dp.message(Command('report'))
async def report(message: Message):
    if message.chat.id != ALLOWED_CHAT_ID:
        return
    output = run_script('report')
    await send_output(output, message)

async def main():
    await dp.start_polling(bot)

if __name__ == '__main__':
    asyncio.run(main()) 