create table stage.nsi_f001_tmp as
SELECT tf_kod region_cd
    , case when tf_kod is null then 0
                when f10.id is null then -1
                else f10.id end as region_id
    , case when tf_okato is null then 0
                when o2.id is null then -1
                else o2.id end as okato_id
    , tf_ogrn tf_ogrn
    , name_tfk name_tfk
    , name_tfp name_tfp
    , '01.01.2000'  start_dt
    , case when cast(COALESCE(d_end,'01.01.2999') as date)>now() then '01.01.2999' else COALESCE(d_end,'01.01.2999') end as end_dt
FROM ods_nsi.nsi_f001 f1
LEFT JOIN (
    select id, ter_cd, cd_1 from
		(select id, ter_cd, cd_1, RANK() OVER (PARTITION BY ter_cd, cd_1 ORDER BY end_dt DESC) rank from dds.nsi_o002 where razdel_cd='1') o2rank
		where rank = 1 ) o2
	ON (o2.ter_cd||o2.cd_1) = cast(f1.tf_okato as text)
LEFT JOIN (
	select id, region_cd  from
		(select id, region_cd , RANK() OVER (PARTITION BY region_cd ORDER BY end_dt DESC) rank from dds.nsi_f010) f10rank
		where rank = 1 ) f10
	ON f10.region_cd = f1.tf_kod
;