-- Test data of the Zoo plugin (ids 9160-9179), applied by ../SchuWeb-Sitemap/dev/test.sh -p after the core
-- fixture. Each case says what it guards. The menu item shows the frontpage of the application 9160.
-- Images: the plugin reads <img> tags in the item elements (image sitemap). Items are ordered by publish_up:
-- every item has its own date, otherwise the order isn't stable.
-- "guest: no" = not for guests, the logged-in super user sees it.

SET @now  = UTC_TIMESTAMP();
SET @comp = (SELECT extension_id FROM #__extensions WHERE type = 'component' AND element = 'com_zoo');
SET @img  = '{"sw-text":{"0":{"value":"<p><img src=\\"images/joomla_black.png\\" alt=\\"SW Zoo Image\\"><img src=\\"https://example.org/sw-external.png\\" alt=\\"SW External\\"></p>"}}}';

INSERT INTO #__zoo_application (id, asset_id, name, alias, application_group, description, params)
VALUES (9160, 0, 'SW Zoo Blog', 'sw-zoo-blog', 'blog', '',
        '{"group":"blog","template":"default","global.config.items_per_page":"15","global.template.items_cols":"1","global.template.categories_cols":"1","config.items_per_page":"15","template.items_cols":"1","template.categories_cols":"1"}');

INSERT INTO #__zoo_category (id, application_id, name, alias, description, parent, ordering, published, params)
VALUES
    (9160, 9160, 'SW Zoo Cat',             'sw-zoo-cat',             '', 0, 1, 1, '{}'),
    -- nobody (unpublished category)
    (9161, 9160, 'SW Zoo Cat Unpublished', 'sw-zoo-cat-unpublished', '', 0, 2, 0, '{}');

INSERT INTO #__zoo_item
    (id, application_id, type, name, alias, created, modified, modified_by, publish_up, publish_down, priority, hits,
     state, access, created_by, created_by_alias, searchable, elements, params)
VALUES
    -- images: the local one, not the external one
    (9160, 9160, 'article', 'SW Zoo Public',      'sw-zoo-public',      @now, @now, 0, '2020-01-01 00:00:00', '0000-00-00 00:00:00', 0, 0, 1, 1, 0, '', 1, @img, '{}'),
    -- guest: no; XML: no (#zoo access leak: the file is written by an admin); also not in the image sitemap
    (9161, 9160, 'article', 'SW Zoo Registered',  'sw-zoo-registered',  @now, @now, 0, '2020-01-02 00:00:00', '0000-00-00 00:00:00', 0, 0, 1, 2, 0, '', 1, @img, '{}'),
    -- nobody (unpublished)
    (9162, 9160, 'article', 'SW Zoo Unpublished', 'sw-zoo-unpublished', @now, @now, 0, '2020-01-03 00:00:00', '0000-00-00 00:00:00', 0, 0, 0, 1, 0, '', 1, @img, '{}'),
    -- nobody (publish up in the future)
    (9163, 9160, 'article', 'SW Zoo Future',      'sw-zoo-future',      @now, @now, 0, '2030-01-01 00:00:00', '0000-00-00 00:00:00', 0, 0, 1, 1, 0, '', 1, @img, '{}'),
    -- nobody (publish down in the past)
    (9164, 9160, 'article', 'SW Zoo Expired',     'sw-zoo-expired',     @now, @now, 0, '2019-01-01 00:00:00', '2020-01-01 00:00:00', 0, 0, 1, 1, 0, '', 1, @img, '{}'),
    -- public, no images: not in the image sitemap
    (9165, 9160, 'article', 'SW Zoo No Image',    'sw-zoo-no-image',    @now, @now, 0, '2020-01-04 00:00:00', '0000-00-00 00:00:00', 0, 0, 1, 1, 0, '', 1, '{}', '{}');

INSERT INTO #__zoo_category_item (category_id, item_id)
VALUES (9160, 9160), (9160, 9161), (9160, 9162), (9160, 9163), (9160, 9164), (9160, 9165);

-- Menu 'swtest-zoo': frontpage of the application 9160
INSERT INTO #__menu_types (id, asset_id, menutype, title, description, client_id)
VALUES (9160, 0, 'swtest-zoo', 'SW Test Zoo', 'SchuWeb Sitemap integration test (Zoo plugin)', 0);

SET @m = (SELECT rgt FROM #__menu WHERE id = 1);
UPDATE #__menu SET rgt = @m + 2 WHERE id = 1;
INSERT INTO #__menu
    (id, menutype, title, alias, path, link, type, published, parent_id, level, component_id,
     browserNav, access, img, params, lft, rgt, home, language, client_id)
VALUES
    (9160, 'swtest-zoo', 'SW Zoo', 'sw-zoo-menu', 'sw-zoo-menu',
     'index.php?option=com_zoo&view=frontpage&layout=frontpage', 'component', 1, 1, 1, @comp,
     0, 1, '', '{"application":"9160"}', @m, @m + 1, 0, '*', 0);

INSERT INTO #__schuweb_sitemap
    (id, title, alias, introtext, attribs, selections, excluded_items, is_default, state, access, created)
VALUES
    (9160, 'SW Test Zoo', 'swtest-zoo', '',
     '{"showintro":"1","show_menutitle":"1","classname":"","columns":"","remove_duplicate":"0","remove_duplicate_menu":"0","include_link":"1","compress_xml":"0","xmlLastMod":"1","xmlInsertChangeFreq":"1","xmlInsertPriority":"1","news_publication_name":"SW Test"}',
     '{"swtest-zoo":{"enabled":"1","order":"1","priority":"0.5","changefreq":"weekly"}}', '', 0, 1, 1, @now);

INSERT INTO #__scheduler_tasks
    (id, asset_id, title, type, execution_rules, cron_rules, state, params, priority, ordering,
     cli_exclusive, created, created_by, next_execution)
VALUES
    (9160, 0, 'SW Test Zoo', 'schuweb.sitemap.update', '{"rule-type":"manual"}', '{"type":"manual","exp":""}', 1,
     '{"sitemap":9160,"type":["sitemap","images"]}', 0, 0, 0, @now, 0, NULL);
