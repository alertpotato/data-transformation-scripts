create table stage.risk_vzaim_lek_drug_by_period_cd_{{ params.period_cd }} as
select
	(case when sl.master_person_id!=0 and sl.master_person_id is not null then sl.master_person_id else sl.person_id end) person
	,lekd.cd
	,lekd.name
	,inj_dt
	,lek.sl_id
from dds.lek_pr as lek
	left join dds.sl sl on lek.sl_id=sl.id
	inner join dds.nsi_n020 as lekd on lekd.id = lek.regnum_id
where
    lek.period_cd = {{ params.period_cd }}
	and lek.regnum_id not in (0,-1)
	and lek.lek_pr_type_cd = 1