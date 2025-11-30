update dds.risk_vzaim_lek
set update_dttm = now(),
    end_dt = cast('{{ params.api_db_build_date }}' as date)
from (select * from stage.drug_drug_interactions_stage_{{ params.period_cd }}) stg
where 
	risk_vzaim_lek.lek1_cd = stg.cd1 
	and risk_vzaim_lek.lek2_cd = stg.cd2 
	and (risk_vzaim_lek.risk_cd!=stg.risk or risk_vzaim_lek.days_qnt!=stg.days)