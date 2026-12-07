-- Практическая работа №3. Мастерская ремонта техники.
-- MySQL 8.0.16+. Выполнять в выбранной пустой базе.
-- Имена полей и таблиц повторяют физическую диаграмму StarUML.
SET NAMES utf8mb4;

CREATE TABLE `Типы техники` (
    `код_типа` BIGINT NOT NULL AUTO_INCREMENT,
    `наименование` VARCHAR(80) NOT NULL,
    PRIMARY KEY (`код_типа`),
    UNIQUE (`наименование`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE `Модели техники` (
    `код_модели` BIGINT NOT NULL AUTO_INCREMENT,
    `код_типа` BIGINT NOT NULL,
    `производитель` VARCHAR(80) NOT NULL,
    `обозначение` VARCHAR(100) NOT NULL,
    PRIMARY KEY (`код_модели`),
    UNIQUE (`код_типа`, `производитель`, `обозначение`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE `Устройства` (
    `код_устройства` BIGINT NOT NULL AUTO_INCREMENT,
    `код_модели` BIGINT NOT NULL,
    `серийный_номер` VARCHAR(100),
    `комплектация` VARCHAR(150),
    PRIMARY KEY (`код_устройства`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE `Клиенты` (
    `код_клиента` BIGINT NOT NULL AUTO_INCREMENT,
    `фио` VARCHAR(120) NOT NULL,
    `телефон` VARCHAR(24) NOT NULL,
    `почта` VARCHAR(254),
    PRIMARY KEY (`код_клиента`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE `Должности` (
    `код_должности` BIGINT NOT NULL AUTO_INCREMENT,
    `наименование` VARCHAR(80) NOT NULL,
    `описание` TEXT,
    PRIMARY KEY (`код_должности`),
    UNIQUE (`наименование`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE `Сотрудники` (
    `код_сотрудника` BIGINT NOT NULL AUTO_INCREMENT,
    `код_должности` BIGINT NOT NULL,
    `фио` VARCHAR(120) NOT NULL,
    `табельный_номер` VARCHAR(20) NOT NULL,
    `рабочий_телефон` VARCHAR(24),
    PRIMARY KEY (`код_сотрудника`),
    UNIQUE (`табельный_номер`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE `Статусы заказов` (
    `код_статуса` VARCHAR(24) NOT NULL,
    `наименование` VARCHAR(80) NOT NULL,
    PRIMARY KEY (`код_статуса`),
    UNIQUE (`наименование`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE `Заказы на ремонт` (
    `код_заказа` BIGINT NOT NULL AUTO_INCREMENT,
    `номер_заказа` VARCHAR(24) NOT NULL,
    `код_клиента` BIGINT NOT NULL,
    `код_мастера` BIGINT,
    `код_приёмщика` BIGINT,
    `код_устройства` BIGINT NOT NULL,
    `код_статуса` VARCHAR(24) NOT NULL,
    `неисправность` TEXT NOT NULL,
    `дата_создания` DATETIME NOT NULL,
    `причина_отмены` VARCHAR(255),
    PRIMARY KEY (`код_заказа`),
    UNIQUE (`номер_заказа`),
    CHECK (`код_статуса` <> 'Отменён' OR (`причина_отмены` IS NOT NULL AND CHAR_LENGTH(TRIM(`причина_отмены`)) > 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE `Интервалы приёма` (
    `код_интервала` BIGINT NOT NULL AUTO_INCREMENT,
    `начало` DATETIME NOT NULL,
    `окончание` DATETIME NOT NULL,
    PRIMARY KEY (`код_интервала`),
    UNIQUE (`начало`),
    CHECK (`окончание` > `начало`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE `Записи на приём` (
    `код_записи` BIGINT NOT NULL AUTO_INCREMENT,
    `код_заказа` BIGINT NOT NULL,
    `код_интервала` BIGINT NOT NULL,
    `дата_записи` DATETIME NOT NULL,
    `состояние` VARCHAR(16) NOT NULL,
    `занятый_интервал` BIGINT GENERATED ALWAYS AS (CASE WHEN `состояние` = 'Активна' THEN `код_интервала` ELSE NULL END) STORED,
    `заказ_с_записью` BIGINT GENERATED ALWAYS AS (CASE WHEN `состояние` = 'Активна' THEN `код_заказа` ELSE NULL END) STORED,
    PRIMARY KEY (`код_записи`),
    UNIQUE (`занятый_интервал`),
    UNIQUE (`заказ_с_записью`),
    CHECK (`состояние` IN ('Активна','Отменена','Завершена'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE `Результаты диагностики` (
    `код_результата` BIGINT NOT NULL AUTO_INCREMENT,
    `код_заказа` BIGINT NOT NULL,
    `код_автора` BIGINT NOT NULL,
    `дата_диагностики` DATETIME NOT NULL,
    `неисправность` TEXT NOT NULL,
    `рекомендации` TEXT,
    PRIMARY KEY (`код_результата`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE `Оплаты` (
    `код_оплаты` BIGINT NOT NULL AUTO_INCREMENT,
    `код_заказа` BIGINT NOT NULL,
    `дата_регистрации` DATETIME NOT NULL,
    `сумма` DECIMAL(12,2) NOT NULL,
    `состояние` VARCHAR(16) NOT NULL,
    PRIMARY KEY (`код_оплаты`),
    CHECK (`сумма` > 0),
    CHECK (`состояние` IN ('Ожидает','Подтверждена','Отклонена'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE `Сметы` (
    `код_сметы` BIGINT NOT NULL AUTO_INCREMENT,
    `код_заказа` BIGINT NOT NULL,
    `номер_версии` INT NOT NULL,
    `дата_сметы` DATETIME NOT NULL,
    `итог` DECIMAL(12,2) NOT NULL,
    `решение` VARCHAR(16),
    `дата_решения` DATETIME,
    PRIMARY KEY (`код_сметы`),
    UNIQUE (`код_заказа`, `номер_версии`),
    CHECK (`номер_версии` > 0 AND `итог` >= 0),
    CHECK ((`решение` IS NULL AND `дата_решения` IS NULL) OR (`решение` IS NOT NULL AND `решение` IN ('Принята','Отклонена') AND `дата_решения` IS NOT NULL))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE `Услуги` (
    `код_услуги` BIGINT NOT NULL AUTO_INCREMENT,
    `наименование` VARCHAR(120) NOT NULL,
    `текущая_цена` DECIMAL(12,2) NOT NULL,
    PRIMARY KEY (`код_услуги`),
    UNIQUE (`наименование`),
    CHECK (`текущая_цена` >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE `Запасные части` (
    `код_части` BIGINT NOT NULL AUTO_INCREMENT,
    `артикул` VARCHAR(48) NOT NULL,
    `наименование` VARCHAR(120) NOT NULL,
    `текущая_цена` DECIMAL(12,2) NOT NULL,
    `остаток` INT NOT NULL,
    PRIMARY KEY (`код_части`),
    UNIQUE (`артикул`),
    CHECK (`текущая_цена` >= 0 AND `остаток` >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE `Работы в смете` (
    `код_сметы` BIGINT NOT NULL,
    `код_услуги` BIGINT NOT NULL,
    `количество` INT NOT NULL,
    `цена_единицы` DECIMAL(12,2) NOT NULL,
    PRIMARY KEY (`код_сметы`, `код_услуги`),
    CHECK (`количество` > 0 AND `цена_единицы` >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE `Запчасти в смете` (
    `код_сметы` BIGINT NOT NULL,
    `код_части` BIGINT NOT NULL,
    `количество` INT NOT NULL,
    `цена_единицы` DECIMAL(12,2) NOT NULL,
    PRIMARY KEY (`код_сметы`, `код_части`),
    CHECK (`количество` > 0 AND `цена_единицы` >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

ALTER TABLE `Модели техники` ADD FOREIGN KEY (`код_типа`) REFERENCES `Типы техники`(`код_типа`);
ALTER TABLE `Устройства` ADD FOREIGN KEY (`код_модели`) REFERENCES `Модели техники`(`код_модели`);
ALTER TABLE `Сотрудники` ADD FOREIGN KEY (`код_должности`) REFERENCES `Должности`(`код_должности`);
ALTER TABLE `Заказы на ремонт` ADD FOREIGN KEY (`код_устройства`) REFERENCES `Устройства`(`код_устройства`);
ALTER TABLE `Заказы на ремонт` ADD FOREIGN KEY (`код_клиента`) REFERENCES `Клиенты`(`код_клиента`);
ALTER TABLE `Заказы на ремонт` ADD FOREIGN KEY (`код_статуса`) REFERENCES `Статусы заказов`(`код_статуса`);
ALTER TABLE `Заказы на ремонт` ADD FOREIGN KEY (`код_мастера`) REFERENCES `Сотрудники`(`код_сотрудника`);
ALTER TABLE `Заказы на ремонт` ADD FOREIGN KEY (`код_приёмщика`) REFERENCES `Сотрудники`(`код_сотрудника`);
ALTER TABLE `Записи на приём` ADD FOREIGN KEY (`код_заказа`) REFERENCES `Заказы на ремонт`(`код_заказа`);
ALTER TABLE `Записи на приём` ADD FOREIGN KEY (`код_интервала`) REFERENCES `Интервалы приёма`(`код_интервала`);
ALTER TABLE `Результаты диагностики` ADD FOREIGN KEY (`код_автора`) REFERENCES `Сотрудники`(`код_сотрудника`);
ALTER TABLE `Результаты диагностики` ADD FOREIGN KEY (`код_заказа`) REFERENCES `Заказы на ремонт`(`код_заказа`);
ALTER TABLE `Оплаты` ADD FOREIGN KEY (`код_заказа`) REFERENCES `Заказы на ремонт`(`код_заказа`);
ALTER TABLE `Сметы` ADD FOREIGN KEY (`код_заказа`) REFERENCES `Заказы на ремонт`(`код_заказа`);
ALTER TABLE `Работы в смете` ADD FOREIGN KEY (`код_сметы`) REFERENCES `Сметы`(`код_сметы`);
ALTER TABLE `Работы в смете` ADD FOREIGN KEY (`код_услуги`) REFERENCES `Услуги`(`код_услуги`);
ALTER TABLE `Запчасти в смете` ADD FOREIGN KEY (`код_сметы`) REFERENCES `Сметы`(`код_сметы`);
ALTER TABLE `Запчасти в смете` ADD FOREIGN KEY (`код_части`) REFERENCES `Запасные части`(`код_части`);

INSERT INTO `Статусы заказов` (`код_статуса`, `наименование`) VALUES
    ('Новый', 'Новый'),
    ('Диагностика', 'На диагностике'),
    ('Согласование', 'Ожидает согласования'),
    ('Ожидает запчастей', 'Ожидает запчастей'),
    ('Ремонт', 'В ремонте'),
    ('Готов к выдаче', 'Готов к выдаче'),
    ('Закрыт', 'Закрыт'),
    ('Отменён', 'Отменён');
