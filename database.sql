CREATE DATABASE IF NOT EXISTS conferences_rf CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE conferences_rf;

-- 1. Таблица пользователей
CREATE TABLE users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    login VARCHAR(50) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    fullname VARCHAR(150) NOT NULL,
    phone VARCHAR(20) NOT NULL,
    email VARCHAR(100) NOT NULL
);

-- 2. Таблица помещений
CREATE TABLE rooms (
    id INT AUTO_INCREMENT PRIMARY KEY,
    room_name VARCHAR(100) NOT NULL,
    capacity INT NOT NULL
);

-- 3. Таблица заявок на бронирование
CREATE TABLE bookings (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    room_id INT NOT NULL,
    event_date DATE NOT NULL,
    payment_method ENUM('При очном посещении', 'Переводом по системе СБП') NOT NULL,
    status ENUM('Новая', 'Мероприятие назначено', 'Завершено') DEFAULT 'Новая',
    review TEXT,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (room_id) REFERENCES rooms(id) ON DELETE CASCADE
);

-- Наполнение справочника помещений
INSERT INTO rooms (room_name, capacity) VALUES
('Аудитория', 60),
('Коворкинг', 35),
('Кинозал', 150);

-- ==========================================================
-- 10 SQL-ЗАПРОСОВ РАЗЛИЧНОГО ТИПА ПО ЗАДАНИЮ
-- ==========================================================

-- Запрос 1 (INSERT): Добавление нового пользователя при регистрации
INSERT INTO users (login, password, fullname, phone, email)
VALUES ('smirnov2026', 'pass12345', 'Смирнов Дмитрий Олегович', '8(916)555-44-33', 'smirnov@mail.ru');

-- Запрос 2 (INSERT): Создание новой заявки на бронирование помещения
INSERT INTO bookings (user_id, room_id, event_date, payment_method, status)
VALUES (1, 3, '2026-12-27', 'Переводом по системе СБП', 'Новая');

-- Запрос 3 (SELECT с фильтрацией WHERE): Получение всех заявок со статусом "Новая"
SELECT * FROM bookings WHERE status = 'Новая';

-- Запрос 4 (INNER JOIN): Полный список заявок с ФИО пользователей и названиями помещений
SELECT b.id, u.fullname, r.room_name, b.event_date, b.payment_method, b.status
FROM bookings b
INNER JOIN users u ON b.user_id = u.id
INNER JOIN rooms r ON b.room_id = r.id;

-- Запрос 5 (UPDATE): Смена статуса заявки администратором
UPDATE bookings
SET status = 'Мероприятие назначено'
WHERE id = 1;

-- Запрос 6 (UPDATE): Добавление отзыва пользователем после завершения мероприятия
UPDATE bookings
SET review = 'Отличная организация конференции, удобный кинозал!'
WHERE id = 1 AND status = 'Завершено';

-- Запрос 7 (GROUP BY + COUNT): Подсчет количества заявок по каждому типу помещения
SELECT r.room_name, COUNT(b.id) AS total_bookings
FROM rooms r
LEFT JOIN bookings b ON r.id = b.room_id
GROUP BY r.room_name;

-- Запрос 8 (GROUP BY + HAVING): Поиск пользователей, оформивших более 1 заявки
SELECT u.fullname, COUNT(b.id) AS bookings_count
FROM users u
JOIN bookings b ON u.id = b.user_id
GROUP BY u.id, u.fullname
HAVING COUNT(b.id) > 1;

-- Запрос 9 (LIKE + ORDER BY): Поиск пользователей с фамилией на "Смирн..." с сортировкой по алфавиту
SELECT id, login, fullname, phone
FROM users
WHERE fullname LIKE 'Смирн%'
ORDER BY fullname ASC;

-- Запрос 10 (DELETE): Удаление отмененной или ошибочной заявки по ID
DELETE FROM bookings
WHERE id = 99;
