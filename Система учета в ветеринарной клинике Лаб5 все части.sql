-- Часть 3
-- 3.1. Процедуры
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

-- 3.2. Функции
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

-- 3.3. Триггеры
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

-- 3.4. Курсоры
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
-- 4.1. Загрузка и очистка
DROP TABLE IF EXISTS Med_Import_Raw;
DROP TABLE IF EXISTS Med_Clean;
DROP TABLE IF EXISTS Med_Clean_Dedup;

CREATE TABLE Med_Import_Raw (
    Med_Name VARCHAR(100), Sale_Date VARCHAR(20), Quantity VARCHAR(20), Price VARCHAR(20), Country VARCHAR(50)
);

LOAD DATA LOCAL INFILE 'med_import.csv' INTO TABLE Med_Import_Raw 
FIELDS TERMINATED BY ',' LINES TERMINATED BY '\n' IGNORE 1 ROWS;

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

CREATE TABLE Med_Clean_Dedup AS SELECT DISTINCT * FROM Med_Clean;

-- 4.2. Описательные статистики и мода
SELECT 
    AVG(Price) AS Средняя_цена,
    STDDEV(Price) AS Стандартное_отклонение,
    MIN(Price) AS Мин_цена,
    MAX(Price) AS Макс_цена
FROM Med_Clean_Dedup;

SELECT Country AS Мода_страна, COUNT(*) AS Количество
FROM Med_Clean_Dedup GROUP BY Country ORDER BY Количество DESC LIMIT 1;

-- 4.3. Ранжирование (Рейтинг препаратов ВНУТРИ каждой страны)
SELECT 
    Country,
    Med_Name,
    SUM(Quantity * Price) AS Общая_выручка,
    DENSE_RANK() OVER (PARTITION BY Country ORDER BY SUM(Quantity * Price) DESC) AS Рейтинг_в_стране
FROM Med_Clean_Dedup
GROUP BY Country, Med_Name;

-- 4.4. Разбивка на группы/Квартили
SELECT 
    Country,
    Med_Name,
    Price,
    NTILE(4) OVER (PARTITION BY Country ORDER BY Price DESC) AS Квартиль_цены_в_стране
FROM Med_Clean_Dedup;

-- 4.5. Смещение (LAG с PARTITION BY)
SELECT 
    Med_Name,
    Sale_Date,
    Quantity AS Текущее_кол_во,
    LAG(Quantity, 1, 0) OVER (PARTITION BY Med_Name ORDER BY Sale_Date) AS Предыдущее_кол_во_препарата
FROM Med_Clean_Dedup;

-- 4.6. Скользящее среднее за 3 дня внутри каждой страны
SELECT 
    Country,
    Sale_Date,
    (Quantity * Price) AS Выручка,
    AVG(Quantity * Price) OVER (
        PARTITION BY Country 
        ORDER BY Sale_Date 
        ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
    ) AS Скользящее_среднее_за_3_дня
FROM Med_Clean_Dedup;
