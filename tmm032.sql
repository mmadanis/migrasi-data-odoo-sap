-- TMM 032
select 
 mmm.MATERIAL_NUMBER,
 mmm.MATERIAL_TYPE_SAP,
 '1202' AS plant,
 ms.SAP_SLOC,
 CASE
 	WHEN mu.UOM_SAP = 'GRM' and mmm.UOM_SAP = 'KGM' THEN ROUND(sq.quantity/1000, 3)
 	WHEN mu.UOM_SAP = 'KGM' and mmm.UOM_SAP = 'GRM' THEN ROUND(sq.quantity*1000, 3)
 	ELSE ROUND(sq.quantity, 3)
 END quantity,
 mmm.UOM_SAP,
 MS.SAP_STOCK_TYPE,
 bm."Batch No",
 bm."Expiry Date (SLED/BDD)",
 bm."Manufacturing Date" 
from ODOO_SAP_MIGRATION.RAW_ODOO_MRP.stock_quant sq
JOIN ODOO_SAP_MIGRATION.RAW_ODOO_MRP.STOCK_PRODUCTION_LOT spl ON spl.id = sq.lot_id
join ODOO_SAP_MIGRATION.RAW_ODOO_MRP.product_product pp on pp.id = sq.product_id
join ODOO_SAP_MIGRATION.RAW_ODOO_MRP.product_template pt on pt.id = pp.product_tmpl_id
join ODOO_SAP_MIGRATION.RAW_ODOO_MRP.stock_location sl on sl.id = sq.location_id
JOIN ODOO_SAP_MIGRATION.RAW_ODOO_MRP.UOM_UOM uu ON uu.id = pt.UOM_ID
JOIN ODOO_SAP_MIGRATION.MASTER_DATA.MAPPING_MATERIAL_MASTER mmm ON mmm.KORPORAT_CODE = pt.DEFAULT_CODE 
LEFT JOIN ODOO_SAP_MIGRATION.MASTER_DATA.MAPPING_UOM mu ON mu.UOM_ODOO = uu."name"
JOIN ODOO_SAP_MIGRATION.MASTER_DATA.MAPPING_SLOC ms ON mmm.MATERIAL_TYPE_SAP = ms.MATERIAL_TYPE  AND ms.MRP_LOCATION = sl.COMPLETE_NAME  
LEFT JOIN ODOO_SAP_MIGRATION.DEVELOPMENT.BATCH_MASTER bm ON bm."Material No" = mmm.MATERIAL_NUMBER  AND SPLIT_PART(spl.name, '/', -1) = bm."Batch No" 
where sq.quantity > 0
AND mmm.MATERIAL_TYPE_SAP = 'ZPAC'