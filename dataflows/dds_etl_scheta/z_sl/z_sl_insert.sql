insert into {{params.dds_schema}}.{{params.table_name}} (
    id, ins_policy_id, person_id, master_person_id, link_z_sl_id, type_dat_id, case_b_id, case_mis_b_id, usl_ok_id,
    vidpom_id, for_pom_id, npr_mo_id, npr_dt, lpu_id, vbr_flg, z_1_dt, z_2_dt, kd_z, rslt_id, p_otk_flg, rslt_d_id,
    ishod_id, vb_p_flg, sp_id, sumv, oplata_cd, sump, sank_it, schet_id, adr_gar, adr_name, is_prerv_flg,
    koef_prerv, koef_priv, koef_spec, sred_nfz, koef_d, region_cd, period_cd, insert_dttm, update_dttm, src_ods_id,
    p_disp2_flg, fin_type_cd, disp_id, npr_mo_s_id, mo_s_id
)
select
    stg.id,
    stg.ins_policy_id,
    stg.person_id,
    stg.master_person_id,
    stg.link_z_sl_id,
    stg.type_dat_id,
    coalesce(substr(stg.case_b_id, 1, 36), ''),
    coalesce(substr(stg.case_mis_b_id, 1, 36), ''),
    stg.usl_ok_id,
    stg.vidpom_id,
    stg.for_pom_id,
    stg.npr_mo_id,
    stg.npr_dt,
    stg.lpu_id,
    stg.vbr_flg,
    coalesce(z_1_dt, cast('{{params.period_dt}}' as date)),
    coalesce(z_2_dt, cast('{{params.period_dt}}' as date)),
    case when stg.kd_z > 10 ^ 3 then null else stg.kd_z end,
    stg.rslt_id,
    stg.p_otk_flg,
    stg.rslt_d_id,
    stg.ishod_id,
    stg.vb_p_flg,
    stg.sp_id,
    coalesce(stg.sumv, 0),
    stg.oplata_cd,
    coalesce(stg.sump, 0),
    stg.sank_it,
    coalesce(stg.schet_id, -1),
    substr(stg.adr_gar, 1, 36),
    substr(stg.adr_name, 1, 36),
    stg.is_prerv_flg,
    stg.koef_prerv,
    stg.koef_priv,
    stg.koef_spec,
    stg.sred_nfz,
    stg.koef_d, --dmp-2254
    {{params.region_cd}},  --, region_cd
    {{params.period_cd}} as period_cd,
    now(),
    now(),
    stg.z_sl_id, --!!
    stg.p_disp2_flg,
    stg.fin_type_cd,
    stg.disp_id, 
    npr_mo_s_id, 
    mo_s_id
from stage.{{params.table_name}}_{{params.temp_suffix}} stg
inner join stage.doc_ods_id_for_ins_{{params.temp_suffix}} as dld on dld.doi = stg.doc_ods_id
--where ins_policy_id is not null; --!! убрать это для 2021 05/06 для 52 региона
;