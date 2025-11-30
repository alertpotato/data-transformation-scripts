create table stage.risk_vzaim_lek_drug_by_diagnosis_{{ params.period_cd }} as
select
    mkb10.cd as mkb10_cd,
    mkb10.name as mkb10_name,
    lekd.cd as lek_cd,
    lekd.name as lek_name
from
    dds.sl_ds as ds
    left join dds.nsi_mkb10 as mkb10
        on ds.ds_id = mkb10.id
            and (ds.period_cd::text || '01')::date between mkb10.start_dt and mkb10.end_dt
    left join dds.lek_pr as lek
        on ds.sl_id = lek.sl_id
    inner join dds.nsi_n020 as lekd
        on lek.regnum_id = lekd.id
            and (ds.period_cd::text || '01')::date between lekd.start_dt and lekd.end_dt
where
    ds.period_cd = {{ params.period_cd }}
    and ds.ds_id not in (-1, 0)
    and lek.regnum_id not in (-1, 0)
group by 1,2,3,4;
