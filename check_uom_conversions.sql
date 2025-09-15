-- Check for UOM conversions other than GRM<->KGM
SELECT DISTINCT 
    mu.UOM_ODOO,
    mu.UOM_SAP,
    mmm.UOM_SAP as material_uom_sap,
    CASE 
        WHEN (mu.UOM_SAP = 'GRM' AND mmm.UOM_SAP = 'KGM') OR 
             (mu.UOM_SAP = 'KGM' AND mmm.UOM_SAP = 'GRM') THEN 'HANDLED'
        WHEN mu.UOM_SAP != mmm.UOM_SAP THEN 'NEEDS_CONVERSION'
        ELSE 'NO_CONVERSION'
    END as conversion_status
FROM ODOO_SAP_MIGRATION.RAW_ODOO_MRP.stock_quant sq
JOIN ODOO_SAP_MIGRATION.RAW_ODOO_MRP.product_product pp ON pp.id = sq.product_id
JOIN ODOO_SAP_MIGRATION.RAW_ODOO_MRP.product_template pt ON pt.id = pp.product_tmpl_id
JOIN ODOO_SAP_MIGRATION.RAW_ODOO_MRP.UOM_UOM uu ON uu.id = pt.UOM_ID
JOIN ODOO_SAP_MIGRATION.MASTER_DATA.MAPPING_MATERIAL_MASTER mmm ON mmm.KORPORAT_CODE = pt.DEFAULT_CODE 
LEFT JOIN ODOO_SAP_MIGRATION.MASTER_DATA.MAPPING_UOM mu ON mu.UOM_ODOO = uu."name"
WHERE sq.quantity > 0
AND mmm.MATERIAL_TYPE_SAP = 'ZROH'
AND mu.UOM_SAP != mmm.UOM_SAP
ORDER BY conversion_status, mu.UOM_ODOO;