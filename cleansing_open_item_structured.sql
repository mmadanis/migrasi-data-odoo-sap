select distinct on (am_id, aml_id)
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
a.invoice_source_document,
a.amount_residual,
a.due_date,
a.total_amount,
a.lead_time,
a.aging,
a.reconciled_amount,
a.balance
from
(
select distinct
am.id am_id,
aml.id aml_id,
afr.id afr_id,
aml.date,
am.name as journal_entry,
aj.name as journal_name,
am.ref as reference,
am.ref as journal_entry_reference,
dc.name as dc,
aa.code as account_code,
aa.name as account_name,
concat(aa.code, ' ', aa.name) as account_display_name,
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
aml.amount_residual,
aml.date_maturity as due_date,
case 
when aml.debit != 0 then aml.debit
else -1 * aml.credit
end as total_amount,
aml.date_maturity - '2025-07-31' as lead_time,
case 
when (aml.date_maturity > '2025-07-31') then 'Not Due'
when abs(aml.date_maturity - '2025-07-31') < 30 then '1-30'
when abs(aml.date_maturity - '2025-07-31') < 60 then '31-60'
when abs(aml.date_maturity - '2025-07-31') < 90 then '61-90'
when abs(aml.date_maturity - '2025-07-31') < 120 then '91-120'
when abs(aml.date_maturity - '2025-07-31') < 180 then '121-180'
when abs(aml.date_maturity - '2025-07-31') < 365 then '181-365'
else 'Older' 
end as aging,
coalesce(sum(case
when (arp.max_date > '2025-07-31' and arp.credit_move_id = aml.id) then 0
when (arp.max_date <= '2025-07-31' and arp.credit_move_id = aml.id) then -1*arp.amount
when (arp.max_date <= '2025-07-31' and arp.debit_move_id = aml.id) then arp.amount
else 0
end), 0) as reconciled_amount,
case 
when aml.debit != 0 then aml.debit
else -1 * aml.credit
end - coalesce(sum(case
when (arp.max_date > '2025-07-31' and arp.credit_move_id = aml.id) then 0
when (arp.max_date <= '2025-07-31' and arp.credit_move_id = aml.id) then -1*arp.amount
when (arp.max_date <= '2025-07-31' and arp.debit_move_id = aml.id) then arp.amount
else 0
end), 0) as balance
from account_move_line aml
left join account_move am on aml.move_id = am.id
left join account_journal aj on aj.id = am.journal_id
left join account_invoice ai on ai.move_id = am.id
left join res_partner dc on am.dc_id = dc.id
left join res_partner rp on rp.id = aml.partner_id
left join dirjen_tax_code tax on ai.id = tax.invoice_id
left join account_account aa on aa.id = aml.account_id
left join account_full_reconcile afr on afr.id = aml.full_reconcile_id
left join res_currency curr on curr.id = aml.currency_id
left join account_partial_reconcile arp on arp.credit_move_id = aml.id or arp.debit_move_id = aml.id
where aml.account_id in (216,217,7,2225,223,218,221,219,220,224,2952,2953,2951,3032,3112)
and am.date <= '2025-07-31'
group by 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27
) a
where (a.balance > 0.005 or a.balance < -0.005);