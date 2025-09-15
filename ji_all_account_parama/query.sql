select distinct on (am_id,matching_number, aml_id)
-- case when afr_id is null then am_id
-- 	else afr_id
-- end as id_baru,
a.am_id as id,
a.date,
a.journal_entry,
a.journal_name,
a.reference,
a.journal_entry_reference,
a.dc,
a.account_code,
a.account_name,
a.account_display_name,
a.partner_ref,
a.partner_name,
a.label,
a.debit,
a.credit,
a.amount_currency,
a.currency,
a.matching_number,
a.vat_number,
a.invoice_source_document
from
(
select distinct
am2.id am_id,
aml2.id aml_id,
afr.id afr_id,
am2.date,
am2.name as journal_entry,
aj.name as journal_name,
am2.ref as reference,
am2.ref as journal_entry_reference,
dc.name as dc,
aa.code as account_code,
aa.name as account_name,
concat(aa.code,'',aa.name) as account_display_name,
rp.ref as partner_ref,
rp.name as partner_name,
aml.name as label,
aml2.debit,
aml2.credit,
aml2.amount_currency,
COALESCE(curr.name, 'IDR') as currency,
afr.name as matching_number,
case when ai.type_code_invoice in ('10','20','40','50') then tax.name 
    when ai.type_code_invoice in ('30','60','70') then ai.vat_number
end as vat_number,
ai.origin as invoice_source_document,
aat.name as account_type
from account_move am
left join account_move_line aml on am.id = aml.move_id
left join res_currency curr on aml.currency_id = curr.id
left join account_invoice ai on ai.move_id = am.id
left join res_partner dc on am.dc_id = dc.id
left join res_partner rp on am.partner_id = rp.id
left join dirjen_tax_code tax on ai.id = tax.invoice_id
-- left join account_full_reconcile afr on afr.id=aml.full_reconcile_id
--left join account_move_line aml2 on afr.id = aml2.full_reconcile_id
 join account_partial_reconcile apr on apr.credit_move_id = aml.id or apr.debit_move_id = aml.id
 join account_move_line aml2 on apr.debit_move_id = aml2.id or apr.credit_move_id = aml2.id
left join account_full_reconcile afr on afr.id = aml2.full_reconcile_id
left join account_move am2 on aml2.move_id = am2.id
left join account_journal aj on am2.journal_id = aj.id
left join account_account aa on aa.id = aml2.account_id
left join account_account_type aat on aat.id = aa.user_type_id 


/*where aa.name not in (
'Trade Receivable - Third Party Domestic',
'Trade Receivable - Third Party Overseas',
'Accrued Receivable - Third Party Overseas',
'Trade Receivable - Third Party Revaluation Adjustment',
'Trade Receivable - Related Party Domestic',
'Trade Receivable - Related Party Overseas',
'Accrued Receivable - Related Party Overseas',
'Trade Receivable - Related Party Revaluation Adjustment',
'Other Receivables - Third Party',
'Other Receivables - Related Party',
'Other Receivables - Related for Advance',
'Other Receivables - Related for Mgt Fee',
'Other Receivables - Related for SEL&MKT Exp',
'Other Receivables - Revaluation Adjustment',
'GIT - Raw Material',
'GIT - Finished Goods',
'GIT - Packaging Material',
'GIT - Finished Goods Makloon',
'GIT - Semi Finished Good',
'GIT - Work In Process',
'Advance Purchase of Land and/or Building',
'Advance Purchase of Machinery, Mould & Dies',
'Advance - Promotion',
'Advance - Rent',
'Advance - Employee',
'Advance - Inventory',
'Advance - Others',
'Advance - Employee Director',
'Construction In Progress',
'Construction In Progress - Machinery',
'Deposit - Office',
'Deposit - Counter',
'Trade Payable - Third Party Domestic',
'Trade Payable - Third Party Overseas',
'Trade Payable - Third Party Revaluation Adjustment',
'Trade Payable - Related Party Domestic',
'Trade Payable - Related Party Overseas',
'Trade Payable - Related Party Revaluation Adjustment',
'GR IR Clearing Account',
'Other Payables - Third Party',
'Other Payables - Related Party',
'Other Payables - Revaluation Adjustment',
'Short Term Loan - Bank (IDR)',
'Advance Payment',
'Advance Payment - Makloon',
'Unidentified Transfer',
'Unapplied Transfer'
)*/
where am2.date between '$DSTART' and '$DEND'
and aml.date between '$DSTART' and '$DEND'
--and aa.name = 'Trade Receivable - Related Party Domestic'
--AND am.date >= '$DSTART' AND am.date <= '$DEND'


union

select distinct
am.id am_id,
aml.id aml_id,
afr.id afr_id,
am.date,
am.name as journal_entry,
aj.name as journal_name,
am.ref as reference,
am.ref as journal_entry_reference,
dc.name as dc,
aa.code as account_code,
aa.name as account_name,
concat(aa.code,'',aa.name) as account_display_name,
rp.ref as partner_ref,
rp.name as partner_name,
aml.name as label,
aml.debit,
aml.credit,
aml.amount_currency,
COALESCE(curr.name, 'IDR') as currency,
afr.name as matching_number,
case when ai.type_code_invoice in ('10','20','40','50') then tax.name 
    when ai.type_code_invoice in ('30','60','70') then ai.vat_number
end as vat_number,
ai.origin as invoice_source_document,
aat.name as account_type
from account_move am
left join account_move_line aml on am.id = aml.move_id
left join res_currency curr on aml.currency_id = curr.id
left join account_invoice ai on ai.move_id = am.id
left join res_partner dc on am.dc_id = dc.id
left join res_partner rp on am.partner_id = rp.id
left join dirjen_tax_code tax on ai.id = tax.invoice_id
-- left join account_full_reconcile afr on afr.id=aml.full_reconcile_id
--left join account_move_line aml2 on afr.id = aml2.full_reconcile_id
left join account_partial_reconcile apr on apr.credit_move_id = aml.id or apr.debit_move_id = aml.id
left join account_move_line aml2 on apr.debit_move_id = aml2.id or apr.credit_move_id = aml2.id
left join account_full_reconcile afr on afr.id = aml.full_reconcile_id
left join account_move am2 on aml2.move_id = am2.id
left join account_journal aj on am.journal_id = aj.id
left join account_account aa on aa.id = aml.account_id
left join account_account_type aat on aat.id = aa.user_type_id 


/*where aa.name not in (
'Trade Receivable - Third Party Domestic',
'Trade Receivable - Third Party Overseas',
'Accrued Receivable - Third Party Overseas',
'Trade Receivable - Third Party Revaluation Adjustment',
'Trade Receivable - Related Party Domestic',
'Trade Receivable - Related Party Overseas',
'Accrued Receivable - Related Party Overseas',
'Trade Receivable - Related Party Revaluation Adjustment',
'Other Receivables - Third Party',
'Other Receivables - Related Party',
'Other Receivables - Related for Advance',
'Other Receivables - Related for Mgt Fee',
'Other Receivables - Related for SEL&MKT Exp',
'Other Receivables - Revaluation Adjustment',
'GIT - Raw Material',
'GIT - Finished Goods',
'GIT - Packaging Material',
'GIT - Finished Goods Makloon',
'GIT - Semi Finished Good',
'GIT - Work In Process',
'Advance Purchase of Land and/or Building',
'Advance Purchase of Machinery, Mould & Dies',
'Advance - Promotion',
'Advance - Rent',
'Advance - Employee',
'Advance - Inventory',
'Advance - Others',
'Advance - Employee Director',
'Construction In Progress',
'Construction In Progress - Machinery',
'Deposit - Office',
'Deposit - Counter',
'Trade Payable - Third Party Domestic',
'Trade Payable - Third Party Overseas',
'Trade Payable - Third Party Revaluation Adjustment',
'Trade Payable - Related Party Domestic',
'Trade Payable - Related Party Overseas',
'Trade Payable - Related Party Revaluation Adjustment',
'GR IR Clearing Account',
'Other Payables - Third Party',
'Other Payables - Related Party',
'Other Payables - Revaluation Adjustment',
'Short Term Loan - Bank (IDR)',
'Advance Payment',
'Advance Payment - Makloon',
'Unidentified Transfer',
'Unapplied Transfer'
)*/
where am.date between '$DSTART' and '$DEND'
and aml.date between '$DSTART' and '$DEND'
--and aa.name = 'Trade Receivable - Related Party Domestic'
--AND am.date >= '$DSTART' AND am.date <= '$DEND'
and aml2.id is null
	
) a
where a.date >= '$DSTART' AND a.date <= '$DEND'
and a.account_type = '$VAR.aat.name'
