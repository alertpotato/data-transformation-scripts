create table stage.nsi_f002_tmp as
SELECT smocod smo_cd,
    case when tf_okato is null then 0
			when o2.id is null then -1
			else o2.id end as okato_id,
    case when substr(smocod,1,2) is null then 0
			when f1.id is null then -1
			else f1.id end as tfoms_id,
	nam_smop,
	nam_smok,
    ogrn,
    inn,
    kpp,
--    COALESCE(d_edit,'01.01.2000') start_dt,
	COALESCE(f2inc.d_begin,'01.01.2000') start_dt,
--    '01.01.2999' as end_dt
	COALESCE(f2inc.d_end,'01.01.2999') end_dt
FROM ods_nsi.nsi_f002 as f2
LEFT JOIN (
    select id, ter_cd, cd_1 from
		(select id, ter_cd, cd_1, RANK() OVER (PARTITION BY ter_cd, cd_1 ORDER BY end_dt DESC) rank from dds.nsi_o002 where razdel_cd='1') o2rank
		where rank = 1 ) o2
	ON (o2.ter_cd||o2.cd_1) = cast(f2.tf_okato as text)
LEFT JOIN (
    select id, region_cd from
        (select id, region_cd, RANK() OVER (PARTITION BY region_cd ORDER BY end_dt DESC) rank from dds.nsi_f001) f1rank
        where rank = 1) f1
    ON f1.region_cd = substr(f2.smocod,1,2)
LEFT JOIN (
    select ods_id, ods_ins_id, d_begin, d_end from
        (select ods_id, ods_ins_id, d_begin, d_end, RANK() OVER (PARTITION BY ods_ins_id ORDER BY cast(d_begin as date) DESC) rank from ods_nsi.nsi_f002_include) f2inc_rank
        where rank = 1) f2inc
    ON f2inc.ods_ins_id = f2.ods_id
;