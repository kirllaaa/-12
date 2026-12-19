const toggle = document.querySelector('#toggle');
const nav = document.querySelector('#nav');
toggle.addEventListener('click', () => nav.classList.toggle('open'));
nav.querySelectorAll('a').forEach(a => a.addEventListener('click', () => nav.classList.remove('open')));
const chosen = new Set();
const list = document.querySelector('#selected-list');
const form = document.querySelector('#form');
const status = document.querySelector('#status');
let services = [];
function render() {
  list.replaceChildren();
  for (const id of chosen) {
    const item = services.find(s => s.id === id);
    const li = document.createElement('li');
    const remove = document.createElement('button');
    remove.type = 'button'; remove.textContent = 'Удалить';
    remove.addEventListener('click', () => { chosen.delete(id); render(); });
    li.append(item.name + ' ', remove); list.append(li);
  }
  if (!chosen.size) list.textContent = 'Услуги пока не выбраны.';
  document.querySelectorAll('[data-service]').forEach(button => {
    button.textContent = chosen.has(Number(button.dataset.service)) ? 'Выбрано ✓' : 'Выбрать услугу';
  });
}
fetch('/services.json').then(r => { if (!r.ok) throw Error(); return r.json(); }).then(data => {
  services = data;
  document.querySelectorAll('#services article').forEach((card, index) => {
    const button = document.createElement('button');
    button.type = 'button'; button.className = 'choose'; button.dataset.service = services[index].id;
    button.addEventListener('click', () => { const id = Number(button.dataset.service); if (chosen.has(id)) chosen.delete(id); else chosen.add(id); render(); });
    card.append(button);
  }); render();
}).catch(() => { status.textContent = 'Не удалось загрузить каталог. Запустите локальный сервер.'; });
form.addEventListener('submit', async e => {
  e.preventDefault();
  const data = Object.fromEntries(new FormData(form));
  data.service_ids = [...chosen];
  if (!chosen.size) { status.textContent = 'Выберите хотя бы одну услугу.'; return; }
  try {
    const response = await fetch('/api/requests', {method:'POST', headers:{'Content-Type':'application/json'}, body:JSON.stringify(data)});
    const result = await response.json();
    if (!response.ok) {status.textContent = result.error; return;}
    status.textContent = `Заявка ${result.request_id} проверена. Выбрано услуг: ${result.service_count}. Учебный ответ, данные не сохранены.`;
    form.reset(); chosen.clear(); render();
  } catch { status.textContent = 'Сервер недоступен. Проверьте запуск приложения.'; }
});
