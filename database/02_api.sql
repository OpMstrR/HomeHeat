BEGIN;

CREATE VIEW public."Products" AS
SELECT p.id AS "Id", p.name AS "Name", c.code AS "Category",
       coalesce(s.code, '') AS "SubCategory", p.price AS "Price",
       p.description AS "Description", p.image_path AS "ImagePath",
       d.code AS "ShopType"
FROM heat.products p
JOIN heat.categories c ON c.id = p.category_id
JOIN heat.catalogs d ON d.id = c.catalog_id
LEFT JOIN heat.subcategories s ON s.id = p.subcategory_id;

CREATE FUNCTION heat.write_product() RETURNS trigger
LANGUAGE plpgsql AS $body$
DECLARE
    picked_category integer;
    picked_subcategory integer;
    saved_price numeric(12, 2);
BEGIN
    IF TG_OP = 'DELETE' THEN
        DELETE FROM heat.products WHERE id = OLD."Id";
        IF NOT FOUND THEN RETURN NULL; END IF;
        RETURN OLD;
    END IF;

    SELECT c.id INTO picked_category
    FROM heat.categories c
    JOIN heat.catalogs d ON d.id = c.catalog_id
    WHERE d.code = NEW."ShopType" AND c.code = NEW."Category";
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Категорія відсутня в обраному каталозі'
            USING ERRCODE = '23503';
    END IF;

    NEW."SubCategory" := coalesce(NEW."SubCategory", '');
    IF NEW."SubCategory" <> '' THEN
        SELECT s.id INTO picked_subcategory
        FROM heat.subcategories s
        WHERE s.category_id = picked_category AND s.code = NEW."SubCategory";
        IF NOT FOUND THEN
            RAISE EXCEPTION 'Підкатегорія відсутня в обраній категорії'
                USING ERRCODE = '23503';
        END IF;
    END IF;

    NEW."Description" := coalesce(NEW."Description", '');
    NEW."ImagePath" := coalesce(NEW."ImagePath", '');
    IF TG_OP = 'INSERT' THEN
        INSERT INTO heat.products
            (category_id, subcategory_id, name, price, description, image_path)
        VALUES (picked_category, picked_subcategory, NEW."Name", NEW."Price",
                NEW."Description", NEW."ImagePath")
        RETURNING id, price INTO NEW."Id", saved_price;
    ELSE
        UPDATE heat.products
        SET category_id = picked_category, subcategory_id = picked_subcategory,
            name = NEW."Name", price = NEW."Price", description = NEW."Description",
            image_path = NEW."ImagePath"
        WHERE id = OLD."Id"
        RETURNING price INTO saved_price;
        IF NOT FOUND THEN RETURN NULL; END IF;
        NEW."Id" := OLD."Id";
    END IF;
    NEW."Price" := saved_price;
    RETURN NEW;
END
$body$;

CREATE TRIGGER products_write
INSTEAD OF INSERT OR UPDATE OR DELETE ON public."Products"
FOR EACH ROW EXECUTE FUNCTION heat.write_product();

CREATE VIEW heat.shop_data AS
SELECT coalesce(json_object_agg(d.code, json_build_object(
    'title', d.title,
    'categories', coalesce((
        SELECT json_object_agg(c.code, json_build_object(
            'label', c.label,
            'sub', coalesce((
                SELECT json_agg(json_build_array(s.code, s.label) ORDER BY s.position)
                FROM heat.subcategories s WHERE s.category_id = c.id
            ), '[]'::json)
        ) ORDER BY c.position) FROM heat.categories c WHERE c.catalog_id = d.id
    ), '{}'::json)
) ORDER BY d.position), '{}'::json) AS payload
FROM heat.catalogs d;

COMMIT;
