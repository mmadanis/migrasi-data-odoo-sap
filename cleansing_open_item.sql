select je2.* from
(select 
je.date, je.entry, je.move_id as "ID JE", je.aml_id as "ID Line JE",  je.account, je.analyticaccount, je.journal,je.partnername, je.partnerreference, je.distributionchannel,je.subchannel, je.outlettype, je.distributioncenter,
je.JILabel,
je.JIRef,
je.Reference,
je.DueDate,
je.Currency,
je.CurOriginal,
je.CurResidual,
je.TotalAmount,
je.OriginalDate,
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
am.name as entry,
aj.code as Journal,
concat(aa.code, ' ', aa.name) as Account,
case 
when aaa.code is null then null
else concat('[',aaa.code, '] ', aaa.name) 
end as AnalyticAccount,
rp.name as PartnerName,
rp.ref as PartnerReference,
ch.name as DistributionChannel,
sch.name as SubChannel,
ot.name as OutletType,
rp2.name as DistributionCenter,
aml.name as JILabel,
aml.ref as JIRef,
am.ref as Reference,
aml.date_maturity as DueDate,
'' as Currency,
'' as CurOriginal,
'' as CurResidual,
case 
when aml.debit != 0 then aml.debit
else -1 * aml.credit
end as TotalAmount,
aml.balance as Balance,
'' as OriginalDate,
'' as OriginalDueDate,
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
left join account_journal aj on aj.id = am.journal_id
left join account_account aa on aa.id = aml.account_id
left join account_analytic_account aaa on aaa.id = aml.analytic_account_id
left join res_partner rp on rp.id = aml.partner_id
left join distribution_channel ch on ch.id = rp.distribution_channel
left join sub_distribution_channel sch on sch.id = rp.sub_distribution_channel
left join outlet_type ot on ot.id = rp.outlet_type
left join res_partner rp2 on rp2.id = rp.dc_id
left join account_partial_reconcile arp on arp.credit_move_id = aml.id or arp.debit_move_id = aml.id 
where aml.account_id in (216,217,7,2225,223,218,221,219,220,224,2952,2953,2951,3032,3112)
-- and aml.create_date <= '2020-12-31 16:59:59' 
and am.date <= '2025-07-31' 
--and max_date <= '2023-04-30'--and aml.reconciled is false
--and am.id in (32860418,29107076)
group by 2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26) as je
group by 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21) as je2
where je2.balance2 > 0.005 or je2.balance2 < -0.005;