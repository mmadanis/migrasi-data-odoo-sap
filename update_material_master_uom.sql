-- Update UOM_ODOO in material_master table
UPDATE ODOO_SAP_MIGRATION.master_data.material_master mm
SET uom_odoo = COALESCE(mu.UOM_SAP, uu.name)
FROM ODOO_SAP_MIGRATION.raw_odoo_mdm.product_template pt
JOIN ODOO_SAP_MIGRATION.raw_odoo_mdm.uom_uom uu ON uu.id = pt.uom_id
LEFT JOIN ODOO_SAP_MIGRATION.MASTER_DATA.MAPPING_UOM mu ON mu.UOM_ODOO = uu.name
WHERE mm.material_number = pt.default_code;