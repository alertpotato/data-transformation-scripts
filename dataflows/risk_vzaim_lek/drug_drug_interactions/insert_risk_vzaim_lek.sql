insert into dds.risk_vzaim_lek(id, lek1_cd, lek1_name, lek2_cd, lek2_name, risk_cd, days_qnt, start_dt, end_dt, insert_dttm, update_dttm)
select
	nextval('dds.risk_vzaim_lek_id_seq'::regclass)
	,stg.cd1
	,stg.name1
	,stg.cd2
	,stg.name2
	,stg.risk
	,stg.days
	,cast('{{ params.api_db_build_date }}' as date)
	,'01.01.2999'
	,now()
	,now()
from stage.drug_drug_interactions_stage_{{ params.period_cd }} as stg
	left join (select lek1_cd,lek2_cd,risk_cd,days_qnt from dds.risk_vzaim_lek) key 
		on key.lek1_cd = stg.cd1 and key.lek2_cd = stg.cd2 and key.risk_cd=stg.risk and key.days_qnt=stg.days
where key.lek1_cd is null