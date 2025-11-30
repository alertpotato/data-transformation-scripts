insert into dds.risk_vzaim_lek_ds (id, mkb10_cd, mkb10_name, lek_cd, lek_name, risk_cd, start_dt, end_dt, insert_dttm, update_dttm)
select
    nextval('dds.risk_vzaim_lek_ds_id_seq'::regclass),
    stg.mkb10_cd,
    stg.mkb10_name,
    stg.lek_cd,
    stg.lek_name,
    stg.severity_level,
	cast('{{ params.api_db_build_date }}' as date),
	'01.01.2999',
	now(),
	now()
from
    stage.disease_contraindications_stage_{{ params.period_cd }} as stg
    left join dds.risk_vzaim_lek_ds as dds
        on stg.mkb10_cd = dds.mkb10_cd
            and stg.lek_cd = dds.lek_cd
where
    dds.mkb10_cd is null