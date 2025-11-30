create table stage.{{params.table_name}}_{{params.temp_suffix}} as
select
    nextval('{{params.dds_schema}}.{{params.table_name}}_id_seq'::regclass) as id,
    type_dat_id || '~' || period_cd || '~' || tfoms_id || '~' || plat_id || '~' || mo_id || '~' ||
    nschet as b_id,
    type_dat_id, 
    type_dat_id_ods,
    zglv_filename,
    code,
    mo_id,
    mo_id_ods,
    schet_code_mo,
    zl.year,
    zl.month,
    nschet,
    schet_dt,
    plat_id, 
    plat_id_ods,
    schet_plat,
    summav,
    coments,
    summap,
    sank_mek,
    sank_mee,
    sank_ekmp,
    disp_id,
    disp_id_ods,
    schet_disp,
    region_cd,
    period_cd,
    tfoms_id, 
    tfoms_id_ods,
    tfoms,
    zl_list_id,
    period,
    ods_id,
    zl_list_id as doc_ods_id,
    mo_s_id
from (
    select
        z.zl_list_ods_id as zl_list_id,
        case
            when z.zglv_filename is null then 0
            when q019.id is null then -1
            else q019.id
        end as type_dat_id, z.zglv_filename type_dat_id_ods,
        z.zglv_filename as zglv_filename,
        case
            when z.tfoms is null then 0
            when f1.id is null then -1
            else f1.id
        end as tfoms_id, z.tfoms tfoms_id_ods,
        z.tfoms as tfoms,
        z.schet_code as code,
        case
            when z.lpu_id is null then 0
            when f003.id is null then -1
            else f003.id
        end as mo_id, z.lpu_id mo_id_ods,
        z.schet_code_mo as schet_code_mo,
        z.schet_year as year,
        z.schet_month as month,
        z.schet_nschet as nschet,
        z.schet_dschet as schet_dt,
        case
            when z.schet_plat is null then 0
            when f002.id is null then -1
            else f002.id
        end as plat_id, z.schet_plat plat_id_ods,
        z.schet_plat as schet_plat,
        z.schet_summav as summav,
        z.schet_coments as coments,
        z.schet_summap as summap,
        z.schet_sank_mek as sank_mek,
        z.schet_sank_mee as sank_mee,
        z.schet_sank_ekmp as sank_ekmp,
        case
            when z.schet_disp is null then 0
            when v016.id is null then -1
            else v016.id
        end as disp_id, z.schet_disp disp_id_ods,
        z.schet_disp as schet_disp,
        z.tfoms as region_cd,
        {{params.period_cd}} as period_cd,
        z.period as period,
        z.ods_id,
        case
            when z.lpu_id is null then 0
            when mo.id is null then -1
            else mo.id
        end as mo_s_id        
    from stage.head_zl_list_{{params.temp_suffix}} z
    left join dds.nsi_f001 f1 on (f1.region_cd = z.tfoms and z.period between f1.start_dt and f1.end_dt)
    left join dds.nsi_f002 f002
              on (f002.smo_cd = z.schet_plat and z.period between f002.start_dt and f002.end_dt)
    left join dds.nsi_f003 f003 on (f003.mo_cd = z.lpu_id and z.period between f003.start_dt and f003.end_dt)
    left join dds.nsi_v016 v016 on (v016.cd = z.schet_disp and z.period between v016.start_dt and v016.end_dt)
    left join dds.nsi_q019 q019 on (
                case
                    when left(z.zglv_filename, 2) in ('DF', 'DO', 'DC', 'DP', 'DS', 'DU', 'DV', 'DA', 'DB')
                        then 'X'
                    else left(z.zglv_filename, 1)
                end = q019.cd
            and z.period between q019.start_dt and q019.end_dt)
    left join dds.nsi_mo mo on (mo.b_id = z.lpu_id)

) zl
distributed by (doc_ods_id);