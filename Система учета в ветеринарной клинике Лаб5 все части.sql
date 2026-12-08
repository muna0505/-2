-- Часть 1
-- Полная очистка (чтобы избежать конфликтов при повторном запуске)
DROP DATABASE IF EXISTS vet_clinic;
CREATE DATABASE vet_clinic CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE vet_clinic;

-- 1. Создание таблиц (10 таблиц)
CREATE TABLE Species (
    species_id INT AUTO_INCREMENT PRIMARY KEY,
    species_name VARCHAR(50) NOT NULL
);

CREATE TABLE Breeds (
    breed_id INT AUTO_INCREMENT PRIMARY KEY,
    breed_name VARCHAR(100) NOT NULL,
    species_id INT NOT NULL,
    CONSTRAINT fk_breeds_species FOREIGN KEY (species_id) REFERENCES Species(species_id) ON DELETE CASCADE
);

CREATE TABLE Owners (
    owner_id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(150) NOT NULL,
    phone VARCHAR(20) NOT NULL,
    address VARCHAR(255) NOT NULL
);

CREATE TABLE Animals (
    animal_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(50) NOT NULL,
    species_id INT NOT NULL,
    breed_id INT,
    birth_date DATE NOT NULL,
    gender CHAR(1) NOT NULL CHECK (gender IN ('М', 'Ж')),
    color VARCHAR(50),
    chip_number VARCHAR(30) UNIQUE,
    owner_id INT NOT NULL,
    CONSTRAINT fk_animals_species FOREIGN KEY (species_id) REFERENCES Species(species_id),
    CONSTRAINT fk_animals_breeds FOREIGN KEY (breed_id) REFERENCES Breeds(breed_id),
    CONSTRAINT fk_animals_owners FOREIGN KEY (owner_id) REFERENCES Owners(owner_id) ON DELETE CASCADE
);

CREATE TABLE Vets (
    vet_id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(150) NOT NULL,
    specialization VARCHAR(100) NOT NULL
);

CREATE TABLE Appointments (
    appointment_id INT AUTO_INCREMENT PRIMARY KEY,
    appointment_datetime DATETIME NOT NULL,
    animal_id INT NOT NULL,
    vet_id INT NOT NULL,
    complaints TEXT,
    diagnosis TEXT NOT NULL,
    treatment TEXT,
    CONSTRAINT fk_appointments_animals FOREIGN KEY (animal_id) REFERENCES Animals(animal_id) ON DELETE CASCADE,
    CONSTRAINT fk_appointments_vets FOREIGN KEY (vet_id) REFERENCES Vets(vet_id)
);

CREATE TABLE Medication_Groups (
    group_id INT AUTO_INCREMENT PRIMARY KEY,
    group_name VARCHAR(100) NOT NULL
);

CREATE TABLE Countries (
    country_id INT AUTO_INCREMENT PRIMARY KEY,
    country_name VARCHAR(100) NOT NULL
);

CREATE TABLE Medications (
    medication_id INT AUTO_INCREMENT PRIMARY KEY,
    medication_name VARCHAR(150) NOT NULL,
    form VARCHAR(50) NOT NULL,
    dosage VARCHAR(50) NOT NULL,
    group_id INT NOT NULL,
    country_id INT NOT NULL,
    CONSTRAINT fk_medications_groups FOREIGN KEY (group_id) REFERENCES Medication_Groups(group_id),
    CONSTRAINT fk_medications_countries FOREIGN KEY (country_id) REFERENCES Countries(country_id)
);

CREATE TABLE Prescriptions (
    appointment_id INT NOT NULL,
    medication_id INT NOT NULL,
    quantity INT NOT NULL CHECK (quantity > 0),
    price DECIMAL(10,2) NOT NULL CHECK (price >= 0),
    PRIMARY KEY (appointment_id, medication_id),
    CONSTRAINT fk_prescriptions_appointments FOREIGN KEY (appointment_id) REFERENCES Appointments(appointment_id) ON DELETE CASCADE,
    CONSTRAINT fk_prescriptions_medications FOREIGN KEY (medication_id) REFERENCES Medications(medication_id)
);

-- 2. Изменение структуры (ALTER TABLE)
ALTER TABLE Owners ADD COLUMN email VARCHAR(100);
ALTER TABLE Owners ADD CONSTRAINT uq_owners_email UNIQUE (email);

-- 3. Вставка данных (по 10 строк)
INSERT INTO Species (species_id, species_name) VALUES 
(1, 'Собака'), (2, 'Кошка'), (3, 'Птица'), (4, 'Грызун'), (5, 'Рептилия'), 
(6, 'Рыба'), (7, 'Кролик'), (8, 'Хорёк'), (9, 'Лошадь'), (10, 'Черепаха');

INSERT INTO Breeds (breed_id, breed_name, species_id) VALUES 
(1, 'Лабрадор', 1), (2, 'Овчарка', 1), (3, 'Британская короткошёрстная', 2), 
(4, 'Персидская', 2), (5, 'Волнистый попугай', 3), (6, 'Хомяк джунгарский', 4), 
(7, 'Игуана зелёная', 5), (8, 'Гуппи', 6), (9, 'Кролик карликовый', 7), (10, 'Пони', 9);

INSERT INTO Owners (owner_id, full_name, phone, address, email) VALUES 
(1, 'Иванов Иван Иванович', '(999) 111-1111', 'г. Москва, ул. Ленина, д. 1', 'ivanov@mail.ru'),
(2, 'Петрова Анна Сергеевна', '(999) 222-2222', 'г. Москва, ул. Гагарина, д. 5', 'petrova@mail.ru'),
(3, 'Сидоров Петр Алексеевич', '(999) 333-3333', 'г. Химки, ул. Мира, д. 8', 'sidorov@mail.ru'),
(4, 'Кузнецова Мария Ивановна', '(999) 444-4444', 'г. Мытищи, ул. Садовая, д. 12', 'kuznetsova@mail.ru'),
(5, 'Смирнов Алексей Петрович', '(999) 555-5555', 'г. Москва, ул. Тверская, д. 3', 'smirnov@mail.ru'),
(6, 'Попова Ольга Сергеевна', '(999) 666-6666', 'г. Москва, ул. Арбат, д. 15', 'popova@mail.ru'),
(7, 'Васильев Дмитрий Андреевич', '(999) 777-7777', 'г. Одинцово, ул. Полевая, д. 7', 'vasiliev@mail.ru'),
(8, 'Соколова Елена Викторовна', '(999) 888-8888', 'г. Москва, ул. Пушкина, д. 20', 'sokolova@mail.ru'),
(9, 'Михайлов Сергей Николаевич', '(999) 999-9999', 'г. Красногорск, ул. Лесная, д. 2', 'mikhailov@mail.ru'),
(10, 'Новикова Татьяна Юрьевна', '(999) 000-0000', 'г. Москва, ул. Чехова, д. 11', 'novikova@mail.ru');

INSERT INTO Animals (animal_id, name, species_id, breed_id, birth_date, gender, color, chip_number, owner_id) VALUES 
(1, 'Рекс', 1, 1, '2020-03-15', 'М', 'Палевый', '6430000001', 1),
(2, 'Мурка', 2, 3, '2019-07-10', 'Ж', 'Серый', '6430000002', 2),
(3, 'Кеша', 3, 5, '2021-01-01', 'М', 'Зелёный', NULL, 3),
(4, 'Хома', 4, 6, '2022-05-20', 'М', 'Рыжий', NULL, 4),
(5, 'Гоша', 5, 7, '2018-11-12', 'М', 'Зелёный', '6430000005', 5),
(6, 'Бублик', 6, 8, '2023-02-14', 'М', 'Оранжевый', NULL, 6),
(7, 'Снежок', 7, 9, '2021-08-30', 'Ж', 'Белый', '6430000007', 7),
(8, 'Фрося', 8, NULL, '2022-12-05', 'Ж', 'Соболиный', NULL, 8),
(9, 'Багира', 2, 4, '2020-10-10', 'Ж', 'Чёрный', '6430000009', 9),
(10, 'Симба', 1, 2, '2019-04-25', 'М', 'Рыжий', '6430000010', 10);

INSERT INTO Vets (vet_id, full_name, specialization) VALUES 
(1, 'Смирнов Алексей Петрович', 'Терапевт'),
(2, 'Козлова Мария Ивановна', 'Хирург'),
(3, 'Новиков Дмитрий Сергеевич', 'Офтальмолог'),
(4, 'Иванова Елена Викторовна', 'Стоматолог'),
(5, 'Петров Игорь Олегович', 'Дерматолог'),
(6, 'Сидорова Анна Павловна', 'Кардиолог'),
(7, 'Орлов Максим Андреевич', 'Невролог'),
(8, 'Зайцева Ольга Игоревна', 'Онколог'),
(9, 'Егоров Павел Сергеевич', 'Ортопед'),
(10, 'Павлова Ирина Алексеевна', 'Терапевт');

INSERT INTO Appointments (appointment_id, appointment_datetime, animal_id, vet_id, complaints, diagnosis, treatment) VALUES 
(1, '2026-10-01 10:00:00', 1, 1, 'Вялость, отказ от еды', 'Гастрит', 'Диета, Амоксициллин'),
(2, '2026-10-01 11:30:00', 2, 2, 'Хромота', 'Ушиб лапы', 'Покой, обезболивающее'),
(3, '2026-10-02 09:15:00', 3, 3, 'Слезотечение', 'Конъюнктивит', 'Капли для глаз'),
(4, '2026-10-02 14:00:00', 4, 4, 'Проблемы с зубами', 'Кариес', 'Удаление зуба'),
(5, '2026-10-03 10:30:00', 5, 5, 'Выпадение чешуи', 'Авитаминоз', 'Витамины, ультрафиолет'),
(6, '2026-10-03 16:45:00', 6, 6, 'Опухший живот', 'Водянка', 'Мочегонное, диета'),
(7, '2026-10-04 12:00:00', 7, 7, 'Судороги', 'Эпилепсия', 'Противосудорожное'),
(8, '2026-10-04 15:20:00', 8, 8, 'Уплотнение на боку', 'Новообразование', 'Биопсия, операция'),
(9, '2026-10-05 09:00:00', 9, 9, 'Хромота на заднюю лапу', 'Артрит', 'Хондропротекторы'),
(10, '2026-10-05 11:00:00', 10, 10, 'Кашель', 'Бронхит', 'Антибиотики, ингаляции');

INSERT INTO Medication_Groups (group_id, group_name) VALUES 
(1, 'Антибиотики'), (2, 'Витамины'), (3, 'Противовоспалительные'), 
(4, 'Обезболивающие'), (5, 'Антигистаминные'), (6, 'Кардиологические'), 
(7, 'Гастроэнтерологические'), (8, 'Успокоительные'), (9, 'Антисептики'), (10, 'Противопаразитарные');

INSERT INTO Countries (country_id, country_name) VALUES 
(1, 'Россия'), (2, 'Германия'), (3, 'Франция'), (4, 'Индия'), (5, 'США'), 
(6, 'Китай'), (7, 'Швейцария'), (8, 'Япония'), (9, 'Италия'), (10, 'Великобритания');

INSERT INTO Medications (medication_id, medication_name, form, dosage, group_id, country_id) VALUES 
(1, 'Амоксициллин', 'Таблетки', '250 мг', 1, 1),
(2, 'Витамин B12', 'Раствор', '500 мкг/мл', 2, 2),
(3, 'Ибупрофен', 'Суспензия', '100 мг/5 мл', 3, 3),
(4, 'Анальгин', 'Раствор', '50%', 4, 1),
(5, 'Супрастин', 'Таблетки', '25 мг', 5, 4),
(6, 'Валидол', 'Капсулы', '60 мг', 6, 1),
(7, 'Омез', 'Капсулы', '20 мг', 7, 4),
(8, 'Феназепам', 'Таблетки', '1 мг', 8, 1),
(9, 'Хлоргексидин', 'Раствор', '0.05%', 9, 10),
(10, 'Мильбемакс', 'Таблетки', '2.5 мг', 10, 3);

INSERT INTO Prescriptions (appointment_id, medication_id, quantity, price) VALUES 
(1, 1, 2, 350.00), (2, 3, 1, 420.50), (3, 9, 1, 120.00), (4, 4, 5, 50.00), (5, 2, 3, 180.00),
(6, 7, 2, 600.00), (7, 8, 1, 250.00), (8, 5, 2, 150.00), (9, 3, 1, 420.50), (10, 1, 1, 350.00);

-- 4. Обновление данных (UPDATE)
UPDATE Owners SET phone = '(999) 123-4567' WHERE owner_id = 1;
UPDATE Appointments SET diagnosis = 'Хронический гастрит' WHERE appointment_id = 1;

-- 5. Удаление данных (DELETE)
DELETE FROM Prescriptions WHERE appointment_id = 10 AND medication_id = 1;
DELETE FROM Animals WHERE animal_id = 10;

-- 6. Создание пользователей и прав (GRANT)
CREATE USER 'admin_user'@'localhost' IDENTIFIED BY 'admin_pass';
GRANT ALL PRIVILEGES ON vet_clinic.* TO 'admin_user'@'localhost';

CREATE USER 'vet_user'@'localhost' IDENTIFIED BY 'vet_pass';
GRANT SELECT ON vet_clinic.Animals TO 'vet_user'@'localhost';
GRANT SELECT, INSERT, UPDATE ON vet_clinic.Appointments TO 'vet_user'@'localhost';
GRANT SELECT, INSERT ON vet_clinic.Prescriptions TO 'vet_user'@'localhost';
GRANT SELECT ON vet_clinic.Medications TO 'vet_user'@'localhost';

CREATE USER 'reg_user'@'localhost' IDENTIFIED BY 'reg_pass';
GRANT SELECT, INSERT, UPDATE ON vet_clinic.Owners TO 'reg_user'@'localhost';
GRANT SELECT, INSERT, UPDATE ON vet_clinic.Animals TO 'reg_user'@'localhost';
GRANT SELECT, INSERT ON vet_clinic.Appointments TO 'reg_user'@'localhost';

CREATE USER 'manager_user'@'localhost' IDENTIFIED BY 'manager_pass';
GRANT SELECT, INSERT, UPDATE ON vet_clinic.Medications TO 'manager_user'@'localhost';
GRANT SELECT, INSERT, UPDATE ON vet_clinic.Medication_Groups TO 'manager_user'@'localhost';
GRANT SELECT, INSERT, UPDATE ON vet_clinic.Countries TO 'manager_user'@'localhost';

FLUSH PRIVILEGES;

-- 7. Выгрузка метаданных (DESCRIBE)
DESCRIBE Species;
DESCRIBE Breeds;
DESCRIBE Owners;
DESCRIBE Animals;
DESCRIBE Vets;
DESCRIBE Appointments;
DESCRIBE Medication_Groups;
DESCRIBE Countries;
DESCRIBE Medications;
DESCRIBE Prescriptions;

-- Часть 2
-- 2.1. Неявное соединение (WHERE) и сортировка (ORDER BY)
SELECT a.name AS Кличка, s.species_name AS Вид, b.breed_name AS Порода, o.full_name AS Владелец
FROM Animals a, Species s, Owners o, Breeds b
WHERE a.species_id = s.species_id AND a.owner_id = o.owner_id AND a.breed_id = b.breed_id
ORDER BY o.full_name ASC;

-- 2.2. Явное соединение (JOIN)
SELECT ap.appointment_datetime AS Дата_приема, an.name AS Животное, v.full_name AS Врач, ap.diagnosis AS Диагноз
FROM Appointments ap
INNER JOIN Animals an ON ap.animal_id = an.animal_id
INNER JOIN Vets v ON ap.vet_id = v.vet_id
ORDER BY ap.appointment_datetime DESC;

-- 2.3. Агрегирующие операции (SUM, AVG, COUNT, MAX, MIN)
SELECT COUNT(*) AS Всего_назначений, SUM(quantity) AS Всего_упаковок, 
       AVG(price) AS Средняя_цена, MAX(price) AS Максимальная_цена, MIN(price) AS Минимальная_цена
FROM Prescriptions;

-- 2.4. Группировка (GROUP BY) и фильтрация (HAVING)
SELECT v.full_name AS Врач, COUNT(ap.appointment_id) AS Количество_приемов, SUM(pr.price * pr.quantity) AS Общая_сумма_назначений
FROM Vets v
JOIN Appointments ap ON v.vet_id = ap.vet_id
JOIN Prescriptions pr ON ap.appointment_id = pr.appointment_id
GROUP BY v.vet_id, v.full_name
HAVING SUM(pr.price * pr.quantity) > 100;

-- 2.5. Вложенные подзапросы (IN, ALL)
SELECT full_name AS Владелец FROM Owners
WHERE owner_id IN (SELECT owner_id FROM Animals WHERE species_id = (SELECT species_id FROM Species WHERE species_name = 'Собака'));

SELECT name AS Кличка FROM Animals
WHERE birth_date < ALL (SELECT birth_date FROM Animals WHERE species_id = (SELECT species_id FROM Species WHERE species_name = 'Кошка'));

-- 2.6. Функции управления потоком (CASE, IF)
SELECT name AS Кличка, 
    CASE 
        WHEN birth_date > '2022-01-01' THEN 'Молодое'
        WHEN birth_date > '2019-01-01' THEN 'Взрослое'
        ELSE 'Пожилое'
    END AS Возрастная_категория
FROM Animals;

SELECT appointment_id, quantity, price,
    IF(quantity > 2, price * quantity * 0.9, price * quantity) AS Итоговая_стоимость
FROM Prescriptions;

-- 2.7. Представление (VIEW) и временное представление (WITH)
CREATE VIEW View_Appointments_Full AS
SELECT ap.appointment_id, ap.appointment_datetime, a.name AS animal_name, v.full_name AS vet_name, ap.diagnosis
FROM Appointments ap
JOIN Animals a ON ap.animal_id = a.animal_id
JOIN Vets v ON ap.vet_id = v.vet_id;

SELECT * FROM View_Appointments_Full;

WITH OwnerSpending AS (
    SELECT o.full_name AS Владелец, SUM(p.price * p.quantity) AS Сумма_трат
    FROM Owners o
    JOIN Animals a ON o.owner_id = a.owner_id
    JOIN Appointments ap ON a.animal_id = ap.animal_id
    JOIN Prescriptions p ON ap.appointment_id = p.appointment_id
    GROUP BY o.full_name
)
SELECT * FROM OwnerSpending ORDER BY Сумма_трат DESC;

-- 2.8. Анализ и оптимизация (EXPLAIN и CREATE INDEX)
EXPLAIN SELECT * FROM Owners WHERE phone = '(999) 111-1111';

CREATE INDEX idx_owners_phone ON Owners(phone);

EXPLAIN SELECT * FROM Owners WHERE phone = '(999) 111-1111';

-- 2.9. Механизм транзакций (START TRANSACTION)
START TRANSACTION;
INSERT INTO Appointments (appointment_datetime, animal_id, vet_id, complaints, diagnosis, treatment) 
VALUES ('2026-11-03 15:00:00', 1, 1, 'Плановый осмотр', 'Здоров', 'Витамины');
SET @last_app_id = LAST_INSERT_ID();
INSERT INTO Prescriptions (appointment_id, medication_id, quantity, price) 
VALUES (@last_app_id, 2, 1, 180.00);
COMMIT;

-- 2.10. Подготовленные запросы (PREPARE, EXECUTE, DEALLOCATE)
PREPARE GetAnimalsBySpecies FROM 'SELECT name, birth_date FROM Animals WHERE species_id = ?';
SET @species_param = 2;
EXECUTE GetAnimalsBySpecies USING @species_param;
DEALLOCATE PREPARE GetAnimalsBySpecies;

-- Часть 3
-- 3.1. Процедуры (PROCEDURE)
DELIMITER //
CREATE PROCEDURE GetMedicationStats(IN p_medication_id INT)
BEGIN
    SELECT COUNT(*) AS Количество_продаж, SUM(price * quantity) AS Общая_сумма,
           AVG(price) AS Средняя_цена, MAX(price) AS Максимальная_цена, MIN(price) AS Минимальная_цена
    FROM Prescriptions WHERE medication_id = p_medication_id;
END //
DELIMITER ;

CREATE TABLE System_Logs (log_id INT AUTO_INCREMENT PRIMARY KEY, action_message VARCHAR(255), log_date DATETIME);
DELIMITER //
CREATE PROCEDURE AddLogEntry(IN p_message VARCHAR(255))
BEGIN
    INSERT INTO System_Logs (action_message, log_date) VALUES (p_message, NOW());
END //
DELIMITER ;

-- 3.2. Функции (FUNCTION)
DELIMITER //
CREATE FUNCTION GetVetAppointmentsCount(p_vet_id INT) RETURNS INT DETERMINISTIC
BEGIN
    DECLARE v_count INT DEFAULT 0;
    SELECT COUNT(*) INTO v_count FROM Appointments WHERE vet_id = p_vet_id;
    RETURN v_count;
END //
DELIMITER ;

DELIMITER //
CREATE FUNCTION GetAnimalsBySpeciesCount(p_species_id INT) RETURNS INT READS SQL DATA
BEGIN
    DECLARE v_animal_count INT;
    SELECT COUNT(animal_id) INTO v_animal_count FROM Animals WHERE species_id = p_species_id;
    RETURN v_animal_count;
END //
DELIMITER ;

-- 3.3. Триггеры (TRIGGER)
ALTER TABLE Medications ADD COLUMN prescribed_count INT DEFAULT 0;

DELIMITER //
CREATE TRIGGER trg_after_prescription_insert AFTER INSERT ON Prescriptions FOR EACH ROW
BEGIN
    UPDATE Medications SET prescribed_count = prescribed_count + NEW.quantity WHERE medication_id = NEW.medication_id;
END //
DELIMITER ;

DELIMITER //
CREATE TRIGGER trg_after_prescription_delete AFTER DELETE ON Prescriptions FOR EACH ROW
BEGIN
    UPDATE Medications SET prescribed_count = prescribed_count - OLD.quantity WHERE medication_id = OLD.medication_id;
END //
DELIMITER ;

DELIMITER //
CREATE TRIGGER trg_prevent_species_delete BEFORE DELETE ON Species FOR EACH ROW
BEGIN
    DECLARE animal_count INT;
    SELECT COUNT(*) INTO animal_count FROM Animals WHERE species_id = OLD.species_id;
    IF animal_count > 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Нельзя удалить вид, пока в нем есть животные!';
    END IF;
END //
DELIMITER ;

-- 3.4. Курсоры (CURSOR)
CREATE TABLE Owners_Backup (owner_id INT, full_name VARCHAR(150), phone VARCHAR(20), address VARCHAR(255), email VARCHAR(100), backup_date DATETIME);
DELIMITER //
CREATE PROCEDURE BackupOwners()
BEGIN
    DECLARE v_owner_id INT; DECLARE v_full_name VARCHAR(150); DECLARE v_phone VARCHAR(20);
    DECLARE v_address VARCHAR(255); DECLARE v_email VARCHAR(100);
    DECLARE done INT DEFAULT FALSE;
    DECLARE owner_cursor CURSOR FOR SELECT owner_id, full_name, phone, address, email FROM Owners;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = TRUE;
    OPEN owner_cursor;
    read_loop: LOOP
        FETCH owner_cursor INTO v_owner_id, v_full_name, v_phone, v_address, v_email;
        IF done THEN LEAVE read_loop; END IF;
        INSERT INTO Owners_Backup VALUES (v_owner_id, v_full_name, v_phone, v_address, v_email, NOW());
    END LOOP;
    CLOSE owner_cursor;
END //
DELIMITER ;

CREATE TABLE Vet_Stats (vet_id INT, vet_name VARCHAR(150), total_appointments INT);
DELIMITER //
CREATE PROCEDURE CalculateVetStats()
BEGIN
    DECLARE v_vet_id INT; DECLARE v_vet_name VARCHAR(150); DECLARE v_app_count INT;
    DECLARE done INT DEFAULT FALSE;
    DECLARE vet_cursor CURSOR FOR SELECT vet_id, full_name FROM Vets;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = TRUE;
    OPEN vet_cursor;
    read_loop: LOOP
        FETCH vet_cursor INTO v_vet_id, v_vet_name;
        IF done THEN LEAVE read_loop; END IF;
        SELECT COUNT(*) INTO v_app_count FROM Appointments WHERE vet_id = v_vet_id;
        INSERT INTO Vet_Stats VALUES (v_vet_id, v_vet_name, v_app_count);
    END LOOP;
    CLOSE vet_cursor;
END //
DELIMITER ;

-- Часть 3
-- 3.1. Процедуры (PROCEDURE)
DELIMITER //
CREATE PROCEDURE GetMedicationStats(IN p_medication_id INT)
BEGIN
    SELECT COUNT(*) AS Количество_продаж, SUM(price * quantity) AS Общая_сумма,
           AVG(price) AS Средняя_цена, MAX(price) AS Максимальная_цена, MIN(price) AS Минимальная_цена
    FROM Prescriptions WHERE medication_id = p_medication_id;
END //
DELIMITER ;

CREATE TABLE System_Logs (log_id INT AUTO_INCREMENT PRIMARY KEY, action_message VARCHAR(255), log_date DATETIME);
DELIMITER //
CREATE PROCEDURE AddLogEntry(IN p_message VARCHAR(255))
BEGIN
    INSERT INTO System_Logs (action_message, log_date) VALUES (p_message, NOW());
END //
DELIMITER ;

-- 3.2. Функции (FUNCTION)
DELIMITER //
CREATE FUNCTION GetVetAppointmentsCount(p_vet_id INT) RETURNS INT DETERMINISTIC
BEGIN
    DECLARE v_count INT DEFAULT 0;
    SELECT COUNT(*) INTO v_count FROM Appointments WHERE vet_id = p_vet_id;
    RETURN v_count;
END //
DELIMITER ;

DELIMITER //
CREATE FUNCTION GetAnimalsBySpeciesCount(p_species_id INT) RETURNS INT READS SQL DATA
BEGIN
    DECLARE v_animal_count INT;
    SELECT COUNT(animal_id) INTO v_animal_count FROM Animals WHERE species_id = p_species_id;
    RETURN v_animal_count;
END //
DELIMITER ;

-- 3.3. Триггеры (TRIGGER)
ALTER TABLE Medications ADD COLUMN prescribed_count INT DEFAULT 0;

DELIMITER //
CREATE TRIGGER trg_after_prescription_insert AFTER INSERT ON Prescriptions FOR EACH ROW
BEGIN
    UPDATE Medications SET prescribed_count = prescribed_count + NEW.quantity WHERE medication_id = NEW.medication_id;
END //
DELIMITER ;

DELIMITER //
CREATE TRIGGER trg_after_prescription_delete AFTER DELETE ON Prescriptions FOR EACH ROW
BEGIN
    UPDATE Medications SET prescribed_count = prescribed_count - OLD.quantity WHERE medication_id = OLD.medication_id;
END //
DELIMITER ;

DELIMITER //
CREATE TRIGGER trg_prevent_species_delete BEFORE DELETE ON Species FOR EACH ROW
BEGIN
    DECLARE animal_count INT;
    SELECT COUNT(*) INTO animal_count FROM Animals WHERE species_id = OLD.species_id;
    IF animal_count > 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Нельзя удалить вид, пока в нем есть животные!';
    END IF;
END //
DELIMITER ;

-- 3.4. Курсоры (CURSOR)
CREATE TABLE Owners_Backup (owner_id INT, full_name VARCHAR(150), phone VARCHAR(20), address VARCHAR(255), email VARCHAR(100), backup_date DATETIME);
DELIMITER //
CREATE PROCEDURE BackupOwners()
BEGIN
    DECLARE v_owner_id INT; DECLARE v_full_name VARCHAR(150); DECLARE v_phone VARCHAR(20);
    DECLARE v_address VARCHAR(255); DECLARE v_email VARCHAR(100);
    DECLARE done INT DEFAULT FALSE;
    DECLARE owner_cursor CURSOR FOR SELECT owner_id, full_name, phone, address, email FROM Owners;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = TRUE;
    OPEN owner_cursor;
    read_loop: LOOP
        FETCH owner_cursor INTO v_owner_id, v_full_name, v_phone, v_address, v_email;
        IF done THEN LEAVE read_loop; END IF;
        INSERT INTO Owners_Backup VALUES (v_owner_id, v_full_name, v_phone, v_address, v_email, NOW());
    END LOOP;
    CLOSE owner_cursor;
END //
DELIMITER ;

CREATE TABLE Vet_Stats (vet_id INT, vet_name VARCHAR(150), total_appointments INT);
DELIMITER //
CREATE PROCEDURE CalculateVetStats()
BEGIN
    DECLARE v_vet_id INT; DECLARE v_vet_name VARCHAR(150); DECLARE v_app_count INT;
    DECLARE done INT DEFAULT FALSE;
    DECLARE vet_cursor CURSOR FOR SELECT vet_id, full_name FROM Vets;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = TRUE;
    OPEN vet_cursor;
    read_loop: LOOP
        FETCH vet_cursor INTO v_vet_id, v_vet_name;
        IF done THEN LEAVE read_loop; END IF;
        SELECT COUNT(*) INTO v_app_count FROM Appointments WHERE vet_id = v_vet_id;
        INSERT INTO Vet_Stats VALUES (v_vet_id, v_vet_name, v_app_count);
    END LOOP;
    CLOSE vet_cursor;
END //
DELIMITER ;

-- Часть 4
-- 4.1. Загрузка данных (LOAD DATA)
DROP TABLE IF EXISTS Med_Import_Raw;
DROP TABLE IF EXISTS Med_Clean;
DROP TABLE IF EXISTS Med_Clean_Dedup;

CREATE TABLE Med_Import_Raw (
    Med_Name VARCHAR(100), Sale_Date VARCHAR(20), Quantity VARCHAR(20), Price VARCHAR(20), Country VARCHAR(50)
);

-- Вставьте сюда свой путь к файлу:
LOAD DATA LOCAL INFILE 'med_import.csv' INTO TABLE Med_Import_Raw 
FIELDS TERMINATED BY ',' LINES TERMINATED BY '\n' IGNORE 1 ROWS;

-- 4.2. Очистка и преобразование
UPDATE Med_Import_Raw SET Country = 'Россия' WHERE Country IN ('РФ', 'Russia');

CREATE TABLE Med_Clean AS
SELECT 
    Med_Name,
    CASE 
        WHEN Sale_Date LIKE '%.%' THEN STR_TO_DATE(Sale_Date, '%d.%m.%Y')
        WHEN Sale_Date LIKE '%/%' THEN STR_TO_DATE(Sale_Date, '%Y/%m/%d')
        ELSE STR_TO_DATE(Sale_Date, '%Y-%m-%d')
    END AS Sale_Date,
    COALESCE(CAST(NULLIF(Quantity, '') AS UNSIGNED), 0) AS Quantity,
    COALESCE(CAST(REPLACE(NULLIF(Price, ''), ',', '.') AS DECIMAL(10,2)), 0.00) AS Price,
    Country
FROM Med_Import_Raw;

-- 4.3. Удаление дубликатов и поиск выбросов
CREATE TABLE Med_Clean_Dedup AS SELECT DISTINCT * FROM Med_Clean;
SELECT * FROM Med_Clean_Dedup WHERE Quantity > 1000;

-- 4.4. Описательные статистики и мода
SELECT AVG(Price) AS Средняя_цена, STDDEV(Price) AS Стандартное_отклонение, 
       MIN(Price) AS Мин_цена, MAX(Price) AS Макс_цена, SUM(Quantity * Price) AS Общая_выручка
FROM Med_Clean_Dedup;

SELECT Country AS Мода_страна, COUNT(*) AS Количество FROM Med_Clean_Dedup 
GROUP BY Country ORDER BY Количество DESC LIMIT 1;

-- 4.5. Ранжирование (DENSE_RANK через подзапрос)
SELECT main.Med_Name, main.Total_Revenue,
    (SELECT COUNT(*) + 1 FROM (SELECT Med_Name, SUM(Quantity * Price) as rev FROM Med_Clean_Dedup GROUP BY Med_Name) AS sub 
     WHERE sub.rev > main.Total_Revenue) AS Рейтинг
FROM (SELECT Med_Name, SUM(Quantity * Price) as Total_Revenue FROM Med_Clean_Dedup GROUP BY Med_Name) AS main
ORDER BY main.Total_Revenue DESC;

-- 4.6. Квартили (NTILE через подзапрос)
SELECT Med_Name, Price,
    FLOOR((SELECT COUNT(*) FROM Med_Clean_Dedup m2 WHERE m2.Price <= Med_Clean_Dedup.Price) * 4.0 / 
          (SELECT COUNT(*) FROM Med_Clean_Dedup)) + 1 AS Квартиль_цены
FROM Med_Clean_Dedup ORDER BY Price DESC;

-- 4.7. Смещение (LAG через самосоединение)
SELECT m1.Sale_Date, m1.Med_Name, m1.Quantity AS Текущее_кол_во, m2.Quantity AS Предыдущее_кол_во
FROM Med_Clean_Dedup m1
LEFT JOIN Med_Clean_Dedup m2 
    ON m2.Sale_Date = (SELECT MAX(Sale_Date) FROM Med_Clean_Dedup WHERE Sale_Date < m1.Sale_Date)
ORDER BY m1.Sale_Date;

-- 4.8. Скользящее среднее (ROWS-фрейм через подзапрос)
SELECT m1.Sale_Date, (m1.Quantity * m1.Price) AS Выручка,
    (SELECT AVG(m2.Quantity * m2.Price) FROM Med_Clean_Dedup m2
     WHERE m2.Sale_Date <= m1.Sale_Date AND m2.Sale_Date >= DATE_SUB(m1.Sale_Date, INTERVAL 2 DAY)
    ) AS Скользящее_среднее_за_3_дня
FROM Med_Clean_Dedup m1 ORDER BY m1.Sale_Date;