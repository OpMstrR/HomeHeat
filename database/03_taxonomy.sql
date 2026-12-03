BEGIN;

INSERT INTO heat.catalogs (code,title,position) VALUES
    ('boilers', 'Бойлери', 1),
    ('kotly', 'Котли', 2),
    ('kolonku', 'Колонки', 3),
    ('nasosu', 'Насоси', 4),
    ('conducioneru', 'Кондиціонери', 5),
    ('accesories', 'Аксесуари', 6);

INSERT INTO heat.categories (catalog_id,code,label,position)
SELECT d.id, v.code, v.label, v.position FROM (VALUES
    ('boilers', 'suhyi_ten', 'Сухий ТЕН', 1),
    ('boilers', 'mokryi_ten', 'Мокрий ТЕН', 2),
    ('kotly', 'condensing', 'Конденсаційні', 1),
    ('kotly', 'traditional', 'Традиційні', 2),
    ('kotly', 'high_power', 'Високої потужності', 3),
    ('kolonku', 'gas', 'Газові', 1),
    ('kolonku', 'turbo', 'Турбовані', 2),
    ('kolonku', 'dimohid', 'Димохідні', 3),
    ('nasosu', 'split', 'Спліт', 1),
    ('nasosu', 'monoblock', 'Моноблок', 2),
    ('conducioneru', 'split', 'Спліт', 1),
    ('conducioneru', 'multi', 'Мульт-спліт', 2),
    ('conducioneru', 'mobile', 'Мобільні', 3),
    ('accesories', 'kotl', 'Для котлів', 1),
    ('accesories', 'nasos', 'Для насосів', 2),
    ('accesories', 'kondc', 'Для кондиціонерів', 3)
) v(catalog,code,label,position) JOIN heat.catalogs d ON d.code=v.catalog;

INSERT INTO heat.subcategories (category_id,code,label,position)
SELECT c.id, v.code, v.label, v.position FROM (VALUES
    ('boilers', 'suhyi_ten', 'krugli', 'Круглі', 1),
    ('boilers', 'suhyi_ten', 'ploski', 'Плоскі', 2),
    ('boilers', 'suhyi_ten', 'verticalny', 'Вертикальні', 3),
    ('boilers', 'suhyi_ten', 'horizontalny', 'Горизонтальні', 4),
    ('boilers', 'suhyi_ten', 'uni', 'Універсальні', 5),
    ('boilers', 'mokryi_ten', 'krugli', 'Круглі', 1),
    ('boilers', 'mokryi_ten', 'ploski', 'Плоскі', 2),
    ('boilers', 'mokryi_ten', 'verticalny', 'Вертикальні', 3),
    ('boilers', 'mokryi_ten', 'horizontalny', 'Горизонтальні', 4),
    ('boilers', 'mokryi_ten', 'uni', 'Універсальні', 5),
    ('kotly', 'condensing', 'solo', 'Одноконтурні', 1),
    ('kotly', 'condensing', 'double', 'Двоконтурні', 2),
    ('kotly', 'condensing', 'with_boyler', 'З вбудованим бойлером', 3),
    ('kotly', 'traditional', 'solo', 'Одноконтурні', 1),
    ('kotly', 'traditional', 'double', 'Двоконтурні', 2),
    ('kotly', 'traditional', 'with_boyler', 'З вбудованим бойлером', 3),
    ('kotly', 'high_power', 'solo', 'Одноконтурні', 1),
    ('kotly', 'high_power', 'double', 'Двоконтурні', 2),
    ('kotly', 'high_power', 'with_boyler', 'З вбудованим бойлером', 3)
) v(catalog,category,code,label,position)
JOIN heat.catalogs d ON d.code=v.catalog
JOIN heat.categories c ON c.catalog_id=d.id AND c.code=v.category;

COMMIT;
