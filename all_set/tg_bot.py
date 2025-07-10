import subprocess
import os
import json
import asyncio
from aiogram import Bot, Dispatcher, F
from aiogram.filters import Command
from aiogram.types import Message, ReplyKeyboardMarkup, KeyboardButton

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
        [KeyboardButton(text="⬅️ Назад")]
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
    await message.answer(f"<pre>{output}</pre>", parse_mode='HTML')

@dp.message(F.text == "Аппаратные характеристики")
async def sysinfo_hw(message: Message):
    if message.chat.id != ALLOWED_CHAT_ID:
        return
    out1 = subprocess.run(['sudo', 'dmidecode', '-t', 'system'], capture_output=True, text=True).stdout.strip()
    out2 = subprocess.run(['sudo', 'lshw', '-short'], capture_output=True, text=True).stdout.strip()
    output = out1 + '\n' + out2
    await message.answer(f"<pre>{output[-3900:]}</pre>", parse_mode='HTML')

@dp.message(F.text == "Информация о дисках")
async def sysinfo_disks(message: Message):
    if message.chat.id != ALLOWED_CHAT_ID:
        return
    out1 = subprocess.run(['lsblk', '-o', 'NAME,MODEL,SIZE,TYPE,MOUNTPOINT'], capture_output=True, text=True).stdout.strip()
    out2 = subprocess.run(['df', '-hT'], capture_output=True, text=True).stdout.strip()
    output = out1 + '\n' + out2
    await message.answer(f"<pre>{output[-3900:]}</pre>", parse_mode='HTML')

@dp.message(F.text == "Информация о USB-устройствах")
async def sysinfo_usb(message: Message):
    if message.chat.id != ALLOWED_CHAT_ID:
        return
    output = subprocess.run(['lsusb'], capture_output=True, text=True).stdout.strip()
    await message.answer(f"<pre>{output}</pre>", parse_mode='HTML')

@dp.message(F.text == "Температура компонентов")
async def sysinfo_temp(message: Message):
    if message.chat.id != ALLOWED_CHAT_ID:
        return
    output = subprocess.run(['sensors'], capture_output=True, text=True).stdout.strip()
    if not output:
        output = "Не удалось получить данные"
    await message.answer(f"<pre>{output}</pre>", parse_mode='HTML')

@dp.message(F.text == "⬅️ Назад")
async def back_to_main(message: Message):
    if message.chat.id != ALLOWED_CHAT_ID:
        return
    await message.answer("Главное меню:", reply_markup=main_menu_kb)

# --- Главное меню ---
@dp.message(F.text == "🛠️ Управление процессами")
async def processes_btn(message: Message):
    if message.chat.id != ALLOWED_CHAT_ID:
        return
    output = run_script('processes')
    await message.answer(f"<pre>{output}</pre>", parse_mode='HTML')

@dp.message(F.text == "🌐 Сеть и фаервол")
async def network_btn(message: Message):
    if message.chat.id != ALLOWED_CHAT_ID:
        return
    output = run_script('network')
    await message.answer(f"<pre>{output}</pre>", parse_mode='HTML')

@dp.message(F.text == "📊 Мониторинг ресурсов")
async def monitor_btn(message: Message):
    if message.chat.id != ALLOWED_CHAT_ID:
        return
    output = run_script('monitor')
    await message.answer(f"<pre>{output}</pre>", parse_mode='HTML')

@dp.message(F.text == "Сервисы")
async def services_btn(message: Message):
    if message.chat.id != ALLOWED_CHAT_ID:
        return
    output = run_script('services')
    await message.answer(f"<pre>{output}</pre>", parse_mode='HTML')

@dp.message(F.text == "📁 Сохранить отчет")
async def report_btn(message: Message):
    if message.chat.id != ALLOWED_CHAT_ID:
        return
    output = run_script('report')
    await message.answer(f"<pre>{output}</pre>", parse_mode='HTML')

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
    await message.answer(f"<pre>{output}</pre>", parse_mode='HTML')

@dp.message(Command('processes'))
async def processes(message: Message):
    if message.chat.id != ALLOWED_CHAT_ID:
        return
    output = run_script('processes')
    await message.answer(f"<pre>{output}</pre>", parse_mode='HTML')

@dp.message(Command('network'))
async def network(message: Message):
    if message.chat.id != ALLOWED_CHAT_ID:
        return
    output = run_script('network')
    await message.answer(f"<pre>{output}</pre>", parse_mode='HTML')

@dp.message(Command('report'))
async def report(message: Message):
    if message.chat.id != ALLOWED_CHAT_ID:
        return
    output = run_script('report')
    await message.answer(f"<pre>{output}</pre>", parse_mode='HTML')

async def main():
    await dp.start_polling(bot)

if __name__ == '__main__':
    asyncio.run(main()) 