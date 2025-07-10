import subprocess
import os
import json
from aiogram import Bot, Dispatcher, types, executor

# Загружаем секреты из bot_secrets.json
with open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'bot_secrets.json')) as f:
    secrets = json.load(f)
API_TOKEN = secrets['api_token']
ALLOWED_CHAT_ID = secrets['allowed_chat_id']

bot = Bot(token=API_TOKEN)
dp = Dispatcher(bot)

WORKDIR = os.path.dirname(os.path.abspath(__file__))

# Вспомогательная функция для запуска bash-скрипта
def run_script(arg):
    try:
        result = subprocess.run(['bash', os.path.join(WORKDIR, 'all_set.sh'), arg], capture_output=True, text=True, timeout=60)
        output = result.stdout.strip()
        # Ограничим вывод для Telegram (max 4000 символов)
        if len(output) > 3900:
            output = output[-3900:]
        return output or 'Нет данных.'
    except Exception as e:
        return f'Ошибка запуска: {e}'

@dp.message_handler(commands=['start', 'help'])
async def send_welcome(message: types.Message):
    if message.chat.id != ALLOWED_CHAT_ID:
        return
    await message.reply("Доступные команды:\n/info — Системная информация\n/processes — Процессы\n/network — Сеть\n/report — Отчёт")

@dp.message_handler(commands=['info'])
async def sys_info(message: types.Message):
    if message.chat.id != ALLOWED_CHAT_ID:
        return
    output = run_script('info')
    await message.reply(f"<pre>{output}</pre>", parse_mode='HTML')

@dp.message_handler(commands=['processes'])
async def processes(message: types.Message):
    if message.chat.id != ALLOWED_CHAT_ID:
        return
    output = run_script('processes')
    await message.reply(f"<pre>{output}</pre>", parse_mode='HTML')

@dp.message_handler(commands=['network'])
async def network(message: types.Message):
    if message.chat.id != ALLOWED_CHAT_ID:
        return
    output = run_script('network')
    await message.reply(f"<pre>{output}</pre>", parse_mode='HTML')

@dp.message_handler(commands=['report'])
async def report(message: types.Message):
    if message.chat.id != ALLOWED_CHAT_ID:
        return
    output = run_script('report')
    await message.reply(f"<pre>{output}</pre>", parse_mode='HTML')

if __name__ == '__main__':
    executor.start_polling(dp, skip_updates=True) 