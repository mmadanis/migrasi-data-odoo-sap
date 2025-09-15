-- TWM 001
select 
--DISTINCT  mmm.UOM_SAP,
--mu.UOM_ODOO
 mmm.MATERIAL_NUMBER,
 mmm.MATERIAL_TYPE_SAP,
 '1202' AS plant,
 ms.SLOC,
 sl.complete_name,
 CASE
 	WHEN mu.UOM_SAP = 'GRM' and mmm.UOM_SAP = 'KGM' THEN ROUND(ROUND(sq.quantity, 6)/1000, 3)
 	WHEN mu.UOM_SAP = 'KGM' and mmm.UOM_SAP = 'GRM' THEN ROUND(ROUND(sq.quantity, 6)*1000, 3)
 	ELSE ROUND(sq.quantity, 3)
 END quantity,
 mmm.UOM_SAP,
 MS.STOCK_TYPE,
 CASE
 	WHEN bm."Batch No" IS NULL THEN bm2."Batch No" 
 	ELSE bm."Batch No" 
 END "Batch No",
 CASE
 	WHEN bm."Expiry Date (SLED/BDD)" IS NULL THEN bm2."Expiry Date (SLED/BDD)" 
 	ELSE bm."Expiry Date (SLED/BDD)" 
 END "Expiry Date (SLED/BDD)",
 CASE
 	WHEN bm."GR Date" IS NULL THEN bm2."GR Date"
 	ELSE bm."GR Date" 
 END "GR Date"
-- ROW_NUMBER() OVER (ORDER BY 1,8,)
from ODOO_SAP_MIGRATION.RAW_ODOO_MRP.stock_quant sq
JOIN ODOO_SAP_MIGRATION.RAW_ODOO_MRP.STOCK_PRODUCTION_LOT spl ON spl.id = sq.lot_id
join ODOO_SAP_MIGRATION.RAW_ODOO_MRP.product_product pp on pp.id = sq.product_id
join ODOO_SAP_MIGRATION.RAW_ODOO_MRP.product_template pt on pt.id = pp.product_tmpl_id
join ODOO_SAP_MIGRATION.RAW_ODOO_MRP.stock_location sl on sl.id = sq.location_id
JOIN ODOO_SAP_MIGRATION.RAW_ODOO_MRP.UOM_UOM uu ON uu.id = pt.UOM_ID
JOIN ODOO_SAP_MIGRATION.MASTER_DATA.MAPPING_MATERIAL_MASTER mmm ON mmm.KORPORAT_CODE = pt.KORPORAT_CODE  
LEFT JOIN ODOO_SAP_MIGRATION.MASTER_DATA.MAPPING_UOM mu ON mu.UOM_ODOO = uu."name"
LEFT JOIN ODOO_SAP_MIGRATION.MASTER_DATA.MAPPING_SLOC_IM ms ON mmm.MATERIAL_TYPE_SAP = ms.MATERIAL_TYPE  AND ms.LOC = sl.COMPLETE_NAME  
LEFT JOIN ODOO_SAP_MIGRATION.DEVELOPMENT.BATCH_MASTER bm ON bm."Material No" = mmm.MATERIAL_NUMBER  AND SPLIT_PART(spl.name, '/', -1) = bm."Batch No" 
LEFT JOIN ODOO_SAP_MIGRATION.DEVELOPMENT.BATCH_MASTER bm2 ON bm2."Material No" = mmm.MATERIAL_NUMBER  AND bm2."Batch No" = 'DUMMY-RM' 
where sq.quantity > 0
AND mmm.MATERIAL_TYPE_SAP = 'ZROH'
--AND mu.UOM_ODOO IS NULL
AND MU.UOM_ODOO IN ('kg', 'g')
--AND "Batch No" IS NULL