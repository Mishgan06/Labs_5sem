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

CREATE TABLE `Производители` (
    `код_производителя` BIGINT NOT NULL AUTO_INCREMENT,
    `наименование` VARCHAR(100) NOT NULL,
    PRIMARY KEY (`код_производителя`),
    UNIQUE (`наименование`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE `Модели техники` (
    `код_модели` BIGINT NOT NULL AUTO_INCREMENT,
    `код_типа` BIGINT NOT NULL,
    `код_производителя` BIGINT NOT NULL,
    `обозначение` VARCHAR(100) NOT NULL,
    PRIMARY KEY (`код_модели`),
    UNIQUE (`код_типа`, `код_производителя`, `обозначение`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE `Клиенты` (
    `код_клиента` BIGINT NOT NULL AUTO_INCREMENT,
    `фио` VARCHAR(120) NOT NULL,
    `телефон` VARCHAR(24) NOT NULL,
    `почта` VARCHAR(254),
    PRIMARY KEY (`код_клиента`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE `Устройства` (
    `код_устройства` BIGINT NOT NULL AUTO_INCREMENT,
    `код_модели` BIGINT NOT NULL,
    `код_клиента` BIGINT NOT NULL,
    `серийный_номер` VARCHAR(100),
    `комплектация` VARCHAR(150),
    PRIMARY KEY (`код_устройства`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE `Статусы заказов` (
    `код_статуса` VARCHAR(24) NOT NULL,
    `наименование` VARCHAR(80) NOT NULL,
    PRIMARY KEY (`код_статуса`),
    UNIQUE (`наименование`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE `Способы оплаты` (
    `код_способа` BIGINT NOT NULL AUTO_INCREMENT,
    `наименование` VARCHAR(80) NOT NULL,
    PRIMARY KEY (`код_способа`),
    UNIQUE (`наименование`)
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

CREATE TABLE `Заказы на ремонт` (
    `код_заказа` BIGINT NOT NULL AUTO_INCREMENT,
    `номер_заказа` VARCHAR(24) NOT NULL,
    `код_устройства` BIGINT NOT NULL,
    `код_статуса` VARCHAR(24) NOT NULL,
    `код_способа` BIGINT,
    `код_приёмщика` BIGINT,
    `заявленная_неисправность` TEXT NOT NULL,
    `дата_создания` DATETIME NOT NULL,
    `причина_отмены` VARCHAR(255),
    PRIMARY KEY (`код_заказа`),
    UNIQUE (`номер_заказа`),
    CHECK (`код_статуса` <> 'Отменён' OR (`причина_отмены` IS NOT NULL AND CHAR_LENGTH(TRIM(`причина_отмены`)) > 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE `Результаты диагностики` (
    `код_результата` BIGINT NOT NULL AUTO_INCREMENT,
    `код_заказа` BIGINT NOT NULL,
    `код_исполнителя` BIGINT NOT NULL,
    `дата_диагностики` DATETIME NOT NULL,
    `заключение` TEXT NOT NULL,
    `рекомендации` TEXT,
    PRIMARY KEY (`код_результата`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE `Неисправности` (
    `код_неисправности` BIGINT NOT NULL AUTO_INCREMENT,
    `наименование` VARCHAR(120) NOT NULL,
    `описание` TEXT,
    PRIMARY KEY (`код_неисправности`),
    UNIQUE (`наименование`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE `Работы` (
    `код_работы` BIGINT NOT NULL AUTO_INCREMENT,
    `наименование` VARCHAR(120) NOT NULL,
    `текущая_цена` DECIMAL(12,2) NOT NULL,
    PRIMARY KEY (`код_работы`),
    UNIQUE (`наименование`),
    CHECK (`текущая_цена` >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE `Запчасти` (
    `код_запчасти` BIGINT NOT NULL AUTO_INCREMENT,
    `артикул` VARCHAR(48) NOT NULL,
    `наименование` VARCHAR(120) NOT NULL,
    `текущая_цена` DECIMAL(12,2) NOT NULL,
    `остаток` INT NOT NULL,
    PRIMARY KEY (`код_запчасти`),
    UNIQUE (`артикул`),
    CHECK (`текущая_цена` >= 0 AND `остаток` >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE `Работы в заказе` (
    `код_заказа` BIGINT NOT NULL,
    `код_работы` BIGINT NOT NULL,
    `количество` INT NOT NULL,
    PRIMARY KEY (`код_заказа`, `код_работы`),
    CHECK (`количество` > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE `Запчасти в заказе` (
    `код_заказа` BIGINT NOT NULL,
    `код_запчасти` BIGINT NOT NULL,
    `количество` INT NOT NULL,
    PRIMARY KEY (`код_заказа`, `код_запчасти`),
    CHECK (`количество` > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE `Неисправности диагностики` (
    `код_результата` BIGINT NOT NULL,
    `код_неисправности` BIGINT NOT NULL,
    PRIMARY KEY (`код_результата`, `код_неисправности`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

ALTER TABLE `Модели техники` ADD FOREIGN KEY (`код_типа`) REFERENCES `Типы техники`(`код_типа`);
ALTER TABLE `Модели техники` ADD FOREIGN KEY (`код_производителя`) REFERENCES `Производители`(`код_производителя`);
ALTER TABLE `Устройства` ADD FOREIGN KEY (`код_модели`) REFERENCES `Модели техники`(`код_модели`);
ALTER TABLE `Устройства` ADD FOREIGN KEY (`код_клиента`) REFERENCES `Клиенты`(`код_клиента`);
ALTER TABLE `Сотрудники` ADD FOREIGN KEY (`код_должности`) REFERENCES `Должности`(`код_должности`);
ALTER TABLE `Заказы на ремонт` ADD FOREIGN KEY (`код_устройства`) REFERENCES `Устройства`(`код_устройства`);
ALTER TABLE `Заказы на ремонт` ADD FOREIGN KEY (`код_статуса`) REFERENCES `Статусы заказов`(`код_статуса`);
ALTER TABLE `Заказы на ремонт` ADD FOREIGN KEY (`код_способа`) REFERENCES `Способы оплаты`(`код_способа`);
ALTER TABLE `Заказы на ремонт` ADD FOREIGN KEY (`код_приёмщика`) REFERENCES `Сотрудники`(`код_сотрудника`);
ALTER TABLE `Результаты диагностики` ADD FOREIGN KEY (`код_исполнителя`) REFERENCES `Сотрудники`(`код_сотрудника`);
ALTER TABLE `Результаты диагностики` ADD FOREIGN KEY (`код_заказа`) REFERENCES `Заказы на ремонт`(`код_заказа`);
ALTER TABLE `Работы в заказе` ADD FOREIGN KEY (`код_заказа`) REFERENCES `Заказы на ремонт`(`код_заказа`);
ALTER TABLE `Работы в заказе` ADD FOREIGN KEY (`код_работы`) REFERENCES `Работы`(`код_работы`);
ALTER TABLE `Запчасти в заказе` ADD FOREIGN KEY (`код_заказа`) REFERENCES `Заказы на ремонт`(`код_заказа`);
ALTER TABLE `Запчасти в заказе` ADD FOREIGN KEY (`код_запчасти`) REFERENCES `Запчасти`(`код_запчасти`);
ALTER TABLE `Неисправности диагностики` ADD FOREIGN KEY (`код_результата`) REFERENCES `Результаты диагностики`(`код_результата`);
ALTER TABLE `Неисправности диагностики` ADD FOREIGN KEY (`код_неисправности`) REFERENCES `Неисправности`(`код_неисправности`);

INSERT INTO `Статусы заказов` (`код_статуса`, `наименование`) VALUES
    ('Новый', 'Новый'),
    ('Диагностика', 'На диагностике'),
    ('Согласование', 'Ожидает согласования'),
    ('Ожидает запчастей', 'Ожидает запчастей'),
    ('Ремонт', 'В ремонте'),
    ('Готов к выдаче', 'Готов к выдаче'),
    ('Закрыт', 'Закрыт'),
    ('Отменён', 'Отменён');

INSERT INTO `Способы оплаты` (`наименование`) VALUES
    ('Наличными'),
    ('Банковской картой'),
    ('Переводом по СБП');
