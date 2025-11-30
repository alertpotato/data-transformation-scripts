update dds.risk_vzaim_lek_ds as dds
set update_dttm = now(),
	end_dt = cast('{{ params.api_db_build_date }}' as date)
from (select mkb10_cd, lek_cd, severity_level from stage.disease_contraindications_stage_{{ params.period_cd }}) as stg
where
	dds.mkb10_cd = stg.mkb10_cd
	and dds.lek_cd = stg.lek_cd
	and (dds.risk_cd != stg.severity_level)
