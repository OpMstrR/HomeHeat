-- 1. Каталог бойлерів з назвами гілок.
SELECT "Name", "Category", "SubCategory", "Price"
FROM public."Products"
WHERE "ShopType" = 'boilers'
ORDER BY "Price", "Id";

-- 2. Сухий ТЕН, круглий корпус і гранична ціна 9000 грн.
SELECT "Name", "Price"
FROM public."Products"
WHERE "ShopType" = 'boilers' AND "Category" = 'suhyi_ten'
  AND "SubCategory" = 'krugli' AND "Price" <= 9000
ORDER BY "Price", "Id";

-- 3. Товари без підкатегорії.
SELECT d.title, p.name
FROM heat.products p
JOIN heat.categories c ON c.id = p.category_id
JOIN heat.catalogs d ON d.id = c.catalog_id
WHERE p.subcategory_id IS NULL
ORDER BY d.position, p.id;

-- 4. Кількість товарів і діапазон цін у кожному каталозі.
SELECT d.title, count(p.id) AS products,
       min(p.price) AS min_price, max(p.price) AS max_price
FROM heat.catalogs d
LEFT JOIN heat.categories c ON c.catalog_id = d.id
LEFT JOIN heat.products p ON p.category_id = c.id
GROUP BY d.id, d.title, d.position
ORDER BY d.position;

-- 5. Категорії котлів без товарів.
SELECT c.label
FROM heat.categories c
JOIN heat.catalogs d ON d.id = c.catalog_id
LEFT JOIN heat.products p ON p.category_id = c.id
WHERE d.code = 'kotly'
GROUP BY c.id, c.label, c.position
HAVING count(p.id) = 0
ORDER BY c.position;

-- 6. Картка товару, включно з підписом підкатегорії.
SELECT p.name, d.title, c.label AS category, s.label AS subcategory,
       p.price, p.description, p.image_path
FROM heat.products p
JOIN heat.categories c ON c.id = p.category_id
JOIN heat.catalogs d ON d.id = c.catalog_id
LEFT JOIN heat.subcategories s ON s.id = p.subcategory_id
WHERE p.id = 5;
