from pathlib import Path
import json
import re
from uuid import uuid4
from flask import Flask, jsonify, request, send_from_directory

ROOT = Path(__file__).resolve().parent
SERVICES = {item['id']: item for item in json.loads((ROOT / 'services.json').read_text(encoding='utf-8-sig'))}
app = Flask(__name__)

@app.get('/')
def index():
    return send_from_directory(ROOT, 'index.html')

@app.get('/<filename>')
def asset(filename):
    if filename not in {'styles.css', 'script.js', 'services.json'}:
        return jsonify(error='Ресурс не найден'), 404
    return send_from_directory(ROOT, filename)

@app.post('/api/requests')
def create_request():
    data = request.get_json(silent=True)
    if not isinstance(data, dict):
        return jsonify(error='Ожидается объект JSON'), 400
    name = data.get('name')
    contact = data.get('contact')
    message = data.get('message')
    ids = data.get('service_ids')
    if not isinstance(name, str) or not 2 <= len(name.strip()) <= 120:
        return jsonify(error='Введите имя длиной от 2 до 120 символов'), 400
    if not isinstance(contact, str) or not 5 <= len(contact.strip()) <= 160 or not (re.fullmatch(r'[^\s@]+@[^\s@]+\.[^\s@]+', contact.strip()) or re.fullmatch(r'[+\d\s()\-]{7,25}', contact.strip()) and len(re.sub(r'\D','',contact)) >= 7):
        return jsonify(error='Введите корректный телефон или электронную почту'), 400
    if not isinstance(message, str) or not 10 <= len(message.strip()) <= 2000:
        return jsonify(error='Укажите задачу длиной от 10 до 2000 символов'), 400
    if not isinstance(ids, list) or not ids or any(type(i) is not int or i not in SERVICES for i in ids) or len(set(ids)) != len(ids):
        return jsonify(error='Выберите услуги из каталога без повторений'), 400
    return jsonify(request_id=str(uuid4()), service_count=len(ids), services=[SERVICES[i] for i in ids], status='validated', stored=False), 200

if __name__ == '__main__':
    app.run(host='127.0.0.1', port=5000, debug=False)
