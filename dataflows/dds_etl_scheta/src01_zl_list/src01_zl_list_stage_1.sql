create table stage.{{params.table_name}}_{{params.temp_suffix}} as
    select
        --бизнес-ключ для идентификации счета тип данных+период+код тфомс+код смо+код мо+номер счета
        zl.id,
		zl.period,
        zl.region_cd || '~'|| zl.period_cd || '~'|| zl.schet_code as b_id,
        zl.type_dat_id, type_dat_id_ods,
        zl.tfoms_id, tfoms_id_ods,
        zl.period_cd,
        zl.smo_id, smo_id_ods,
        zl.lpu_id, lpu_id_ods,
        zl.nschet,
        zl.zglv_sd_z,
        zl.zglv_data,
        zl.zglv_version,
        zl.zglv_filename,
        zl.zglv_filename_l,
        zl.region_cd,
        zl.dschet,
        zl.doc_ods_id,
        zl.ods_id 
    from (
        select
            z.zl_list_ods_id as id,
			z.period,
            case
                when z.zglv_filename is null then 0
                when q019.id is null then -1
                else q019.id
            end as type_dat_id, 
			z.zglv_filename as type_dat_id_ods,
            case
                when z.tfoms is null then 0
                when f1.id is null then -1
                else f1.id
            end as tfoms_id, z.tfoms tfoms_id_ods,
            {{params.period_cd}} as period_cd,
            case
                when z.schet_plat is null then 0
                when f2.id is null then -1
                else f2.id 
            end as smo_id, z.schet_plat smo_id_ods,
            case
                when z.lpu_id is null then 0
                when f3.id is null then -1
                else f3.id 
            end as lpu_id, z.lpu_id lpu_id_ods,
            z.schet_nschet as nschet,
            z.zglv_sd_z,
            z.zglv_data,
            z.zglv_version,
            z.zglv_filename,
            z.zglv_filename_l,
            z.tfoms as region_cd,
            z.schet_dschet as dschet,
            z.doc_ods_id,
            z.ods_id,
			z.schet_code
        from stage.head_zl_list_{{params.temp_suffix}} z
        left join dds.nsi_f001 f1 on (f1.region_cd = z.tfoms and z.period between f1.start_dt and f1.end_dt)
        left join dds.nsi_f002 f2 on (f2.smo_cd = z.schet_plat and z.period between f2.start_dt and f2.end_dt)
        left join dds.nsi_f003 f3 on (f3.mo_cd = z.lpu_id::text and z.period between f3.start_dt and f3.end_dt)
        left join dds.nsi_q019 q019 on (
                    case
                        when left(z.zglv_filename, 2) in ('DF', 'DO', 'DC', 'DP', 'DS', 'DU', 'DV', 'DA', 'DB')
                            then 'X'
                        else left(z.zglv_filename, 1)
                    end = q019.cd
                and z.period between q019.start_dt and q019.end_dt
        )
    ) zl
distributed by (doc_ods_id);
  
  