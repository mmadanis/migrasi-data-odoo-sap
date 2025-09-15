select je2.* from
(select 
je.date, 
je.move_name, 
je.journal_name, 
je.invoice_origin, 
je.name, 
je.partner_dc_name, 
je.ref, 
je.partner_name, 
je.account_display,
je.analytic_account_display,
je.reconciled,
je.full_reconcile_name,
je.debit,
je.credit,
je.amount_currency,
je.currency_name,
je.amount_residual,
je.move_id as "ID JE", 
je.aml_id as "ID Line JE",
je.DueDate,
je.TotalAmount,
je.LeadTime,
je.Aging,
sum(je.amount),
je.TotalAmount - sum(je.amount) as balance2
from 
(select 
case
when (arp.max_date > '2025-07-31' and arp.credit_move_id = aml.id ) then 0
when (arp.max_date <= '2025-07-31' and arp.credit_move_id = aml.id) then sum(-1*arp.amount)
when (arp.max_date <= '2025-07-31' and arp.debit_move_id = aml.id) then sum(arp.amount)
else 0
end as amount,
arp.max_date,
arp.id as apr_id, 
aml.id as aml_id, 
am.id as move_id,
aml.date as date,
am.name as move_name,
aj.name as journal_name,
ai.origin as invoice_origin,
aml.name as name,
rp_dc.name as partner_dc_name,
aml.ref as ref,
rp.name as partner_name,
case when aa.code is null then null
else concat(aa.code, ' ', aa.name) end as account_display,
case when aaa.code is null then null
else concat('[',aaa.code, '] ', aaa.name) end as analytic_account_display,
aml.reconciled as reconciled,
afr.name as full_reconcile_name,
aml.debit as debit,
aml.credit as credit,
aml.amount_currency as amount_currency,
rc.name as currency_name,
aml.amount_residual as amount_residual,
aml.date_maturity as DueDate,
case 
when aml.debit != 0 then aml.debit
else -1 * aml.credit
end as TotalAmount,
aml.date_maturity - '2025-07-31' as LeadTime,
case 
when (aml.date_maturity >  '2025-07-31') then 'Not Due'
when abs(aml.date_maturity - '2025-07-31') < 30 then '1-30'
when abs(aml.date_maturity - '2025-07-31') < 60 then '31-60'
when abs(aml.date_maturity - '2025-07-31') < 90 then '61-90'
when abs(aml.date_maturity - '2025-07-31') < 120 then '91-120'
when abs(aml.date_maturity - '2025-07-31') < 180 then '121-180'
when abs(aml.date_maturity - '2025-07-31') < 365 then '181-365'
else 'Older' 
end as Aging
from account_move_line aml
left join account_move am on aml.move_id = am.id
left join account_journal aj on aj.id = aml.journal_id
left join account_invoice ai on ai.id = aml.invoice_id
left join res_partner rp on rp.id = aml.partner_id
left join res_partner rp_dc on rp_dc.id = rp.dc_id
left join account_account aa on aa.id = aml.account_id
left join account_analytic_account aaa on aaa.id = aml.analytic_account_id
left join account_full_reconcile afr on afr.id = aml.full_reconcile_id
left join res_currency rc on rc.id = aml.currency_id
left join account_partial_reconcile arp on arp.credit_move_id = aml.id or arp.debit_move_id = aml.id 
where aml.account_id in (216,217,7,2225,223,218,221,219,220,224,2952,2953,2951,3032,3112)
and am.date <= '2025-07-31' 
group by 2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25) as je
group by 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23) as je2
where je2.balance2 > 0.005 or je2.balance2 < -0.005;