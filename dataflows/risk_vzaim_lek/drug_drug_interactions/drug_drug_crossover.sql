create table stage.risk_vzaim_lek_drug_drug_crossover_{{ params.period_cd }} as
select distinct
	l1.cd cd1,
	l1."name" name1,
	l2.cd as cd2,
	l2."name" name2
from stage.risk_vzaim_lek_drug_by_period_cd_{{ params.period_cd }} as l1
inner join stage.risk_vzaim_lek_drug_by_period_cd_{{ params.period_cd }} as l2 on (
	l1.person = l2.person
	and			 (l1.inj_dt-interval '30 day',l1.inj_dt+interval '30 day')
		OVERLAPS (l2.inj_dt-interval '3 day',l2.inj_dt+interval '3 day')
	and l1.cd !=l2.cd
)