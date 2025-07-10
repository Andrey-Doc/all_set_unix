import subprocess
import os
import json
import asyncio
from aiogram import Bot, Dispatcher
from aiogram.filters import Command
from aiogram.types import Message

# Загружаем секреты из bot_secrets.json
with open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'bot_secrets.json')) as f:
    secrets = json.load(f)
API_TOKEN = secrets['api_token']
ALLOWED_CHAT_ID = secrets['allowed_chat_id']

bot = Bot(token=API_TOKEN)
dp = Dispatcher()

WORKDIR = os.path.dirname(os.path.abspath(__file__))

def run_script(arg):
    try:
        result = subprocess.run(['bash', os.path.join(WORKDIR, 'all_set.sh'), arg], capture_output=True, text=True, timeout=60)
        output = result.stdout.strip()
        if len(output) > 3900:
            output = output[-3900:]
        return output or 'Нет данных.'
    except Exception as e:
        return f'Ошибка запуска: {e}'

@dp.message(Command('start', 'help'))
async def send_welcome(message: Message):
    if message.chat.id != ALLOWED_CHAT_ID:
        return
    await message.answer("Доступные команды:\n/info — Системная информация\n/processes — Процессы\n/network — Сеть\n/report — Отчёт")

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