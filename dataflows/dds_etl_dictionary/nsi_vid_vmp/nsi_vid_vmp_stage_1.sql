create table stage.nsi_vid_vmp_tmp as
SELECT vv.id b_id
--	, id_profile profile_mp_id -- rmz...1119
	, case when id_profile is null then 0
                when profil_mp.id is null then -1
                else profil_mp.id end as profile_mp_id
--	, name name, id_name name_vid_vmp_id  -- rmz...359
	, case when id_name is null then 0
                when name_vid_vmp.id is null then -1
                else name_vid_vmp.id end as name_vid_vmp_id

--	, icd_10 mkb10_id
	, case when icd_10 is null then 0
                when mkb.id is null then -1
                else mkb.id end as mkb10_id

--	, model model, id_model pac_model_vmp_id  -- rmz...360
	, case when id_model is null then 0
                when mod_pac_vmp.id is null then -1
                else mod_pac_vmp.id end as pac_model_vmp_id
--	, treatment treatment, id_treatment treatment_vmp_id -- rmz...620
	, case when id_treatment is null then 0
                when vid_lech_pac_vmp.id is null then -1
                else vid_lech_pac_vmp.id end as treatment_vmp_id
--	, method method, id_method method_vmp_id -- rmz...621
	, case when id_method is null then 0
                when method_lech_pac_vmp.id is null then -1
                else method_lech_pac_vmp.id end as method_vmp_id
	, "group" group_cd
	, part part_cd
	, finance finance
	, sort sort_num
	, COALESCE(date_begin,'01.01.2000') start_dt
	, case when cast(COALESCE(date_end,'01.01.2999') as date) > now() then '01.01.2999' else COALESCE(date_end,'01.01.2999') end as end_dt
FROM ods_nsi.rmz_nsi_vid_vmp_1493 as vv
    LEFT JOIN (
        select id, b_id from
            (select id, b_id, RANK() OVER (PARTITION BY b_id ORDER BY end_dt DESC) rank from dds.nsi_profile_mp) profil_rank
            where rank = 1 ) profil_mp
        ON profil_mp.b_id = vv.id_profile -- rmz...1119
    LEFT JOIN (
        select id, b_id from
            (select id, b_id, RANK() OVER (PARTITION BY b_id ORDER BY end_dt DESC) rank from dds.nsi_name_vid_vmp) nv_vmp_rank
            where rank = 1 ) name_vid_vmp
        ON name_vid_vmp.b_id = vv.id_name -- rmz...359
    LEFT JOIN (
        select id, b_id, cd from
            (select id, b_id, cd, RANK() OVER (PARTITION BY cd ORDER BY end_dt DESC) rank from dds.nsi_mkb10) mkb_rank
            where rank = 1 ) mkb
        ON mkb.cd = vv.icd_10
	LEFT JOIN (
        select id, b_id from
            (select id, b_id, RANK() OVER (PARTITION BY b_id ORDER BY end_dt DESC) rank from dds.nsi_pac_model_vmp) mp_vmp_rank
            where rank = 1 ) mod_pac_vmp
        ON mod_pac_vmp.b_id = vv.id_model -- rmz...360
	LEFT JOIN (
        select id, b_id from
            (select id, b_id, RANK() OVER (PARTITION BY b_id ORDER BY end_dt DESC) rank from dds.nsi_treatment_vmp) vlp_vmp_rank
            where rank = 1 ) vid_lech_pac_vmp
        ON vid_lech_pac_vmp.b_id = vv.id_treatment -- rmz...620
	LEFT JOIN (
        select id, b_id from
            (select id, b_id, RANK() OVER (PARTITION BY b_id ORDER BY end_dt DESC) rank from dds.nsi_method_vmp) mlp_vmp_rank
            where rank = 1 ) method_lech_pac_vmp
        ON method_lech_pac_vmp.b_id = vv.id_method -- rmz...621
;