-- Removes the test data of fixture.sql (ids 9160-9179). The core cleanup.sql shrinks the menu nested set root.
DELETE FROM #__scheduler_tasks WHERE id BETWEEN 9160 AND 9179;
DELETE FROM #__schuweb_sitemap WHERE id BETWEEN 9160 AND 9179;
DELETE FROM #__menu WHERE id BETWEEN 9160 AND 9179;
DELETE FROM #__menu_types WHERE id BETWEEN 9160 AND 9179;
DELETE FROM #__zoo_category_item WHERE item_id BETWEEN 9160 AND 9179;
DELETE FROM #__zoo_item WHERE id BETWEEN 9160 AND 9179;
DELETE FROM #__zoo_category WHERE id BETWEEN 9160 AND 9179;
DELETE FROM #__zoo_application WHERE id BETWEEN 9160 AND 9179;
