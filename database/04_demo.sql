-- Навчальні назви і ціни. Це демонстраційний набір.
BEGIN;
INSERT INTO public."Products"
    ("Name", "Category", "SubCategory", "Price", "Description", "ImagePath", "ShopType")
VALUES
    ('Бойлер «Тепло 50»', 'suhyi_ten', 'krugli', 7990, 'Накопичувальний водонагрівач, 50 л.', '/uploads/6662ec4f-f878-4d77-83ea-f4d061966eee.png', 'boilers'),
    ('Бойлер «Тепло 80»', 'suhyi_ten', 'ploski', 11490, 'Плоский корпус, об’єм 80 л.', '/uploads/d2911aa2-69d5-49c1-9b83-6e1307d55cbc.jpg', 'boilers'),
    ('Бойлер «Тепло 100»', 'mokryi_ten', 'verticalny', 9990, 'Вертикальне встановлення, 100 л.', '/uploads/fc570dfc-f666-4f2e-a390-9a3a5443fdab.png', 'boilers'),
    ('Бойлер «Тепло 30»', 'mokryi_ten', 'krugli', 5690, 'Компактний водонагрівач, 30 л.', '/uploads/d2911aa2-69d5-49c1-9b83-6e1307d55cbc.jpg', 'boilers'),
    ('Котел «Контур 24»', 'condensing', 'double', 36900, 'Двоконтурна модель, 24 кВт.', '/uploads/1631f796-0b31-49c5-a129-cc93e60d66c9.png', 'kotly'),
    ('Котел «Контур 28»', 'condensing', 'solo', 41900, 'Одноконтурна модель, 28 кВт.', '/uploads/313b189d-040a-4c3f-a970-5364f8c7d169.webp', 'kotly'),
    ('Котел «Стандарт 20»', 'traditional', 'solo', 24900, 'Традиційна одноконтурна модель.', '/uploads/3ddaeafd-5b14-40e5-ab69-8ad5fdfc7a5e.png', 'kotly'),
    ('Колонка «Потік 10»', 'gas', '', 8890, 'Проточне нагрівання, 10 л/хв.', '/uploads/b4481191-ef15-48ca-b008-1464437b74df.jpg', 'kolonku'),
    ('Насос «Комфорт 8»', 'monoblock', '', 115000, 'Моноблочний тепловий насос, 8 кВт.', '/uploads/catalog-placeholder.png', 'nasosu'),
    ('Кондиціонер «Клімат 09»', 'split', '', 18990, 'Настінна спліт-система.', '/uploads/catalog-placeholder.png', 'conducioneru'),
    ('Контролер «Регулятор»', 'kotl', '', 1490, 'Кімнатний регулятор для котла.', '/uploads/catalog-placeholder.png', 'accesories'),
    ('Комплект «Монтаж»', 'kondc', '', 690, 'Навчальна картка комплекту кріплення.', '/uploads/catalog-placeholder.png', 'accesories');
COMMIT;
