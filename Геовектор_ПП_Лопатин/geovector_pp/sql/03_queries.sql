-- 1. Каталог услуг
SELECT service_id, name, active FROM services ORDER BY service_id;

-- 2. Заявки и контактные данные
SELECT r.request_id,c.name,c.organisation,r.status,r.created_at
FROM requests r JOIN clients c USING(client_id) ORDER BY r.request_id;

-- 3. Состав заявки
SELECT r.request_id, c.name, string_agg(s.name, ', ' ORDER BY s.service_id) AS services,
       count(*) AS service_count
FROM requests r JOIN clients c USING(client_id)
JOIN request_services rs USING(request_id) JOIN services s USING(service_id)
GROUP BY r.request_id,c.name ORDER BY r.request_id;

-- 4. Спрос по направлениям
SELECT s.name, count(rs.request_id) AS requests
FROM services s LEFT JOIN request_services rs USING(service_id)
GROUP BY s.service_id,s.name ORDER BY requests DESC,s.service_id;

-- 5. Предварительные коммерческие предложения
SELECT c.organisation,r.status,p.estimated_cost,p.issued_on
FROM proposals p JOIN requests r USING(request_id) JOIN clients c USING(client_id);

-- 6. Индексы
SELECT tablename,indexname FROM pg_indexes WHERE schemaname='public' ORDER BY tablename,indexname;
