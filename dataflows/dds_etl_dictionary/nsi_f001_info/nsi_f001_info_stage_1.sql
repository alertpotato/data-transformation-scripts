create table stage.nsi_f001_info_tmp as
SELECT tf_kod region_cd
    , case when tf_kod is null then 0
                when f1.id is null then -1
                else f1.id end as tfoms_id
    ,index
    ,address
    ,fam_dir
    ,im_dir
    ,ot_dir
    ,phone
    ,fax
    ,hot_line
    ,e_mail
    ,kf_tf
    ,www
    ,COALESCE(d_edit,'01.01.2000') start_dt
    ,case when cast(COALESCE(d_end,'01.01.2999') as date)>now() then '01.01.2999' else COALESCE(d_end,'01.01.2999') end as end_dt
FROM ods_nsi.nsi_f001 as f1_info
LEFT JOIN (
	select id, region_cd  from
		(select id, region_cd , RANK() OVER (PARTITION BY region_cd ORDER BY end_dt DESC) rank from dds.nsi_f001) f1rank
		where rank = 1 ) f1
	ON f1.region_cd = f1_info.tf_kod
;