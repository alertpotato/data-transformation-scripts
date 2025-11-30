create table stage.nsi_f003_tmp as
SELECT mcod mo_cd,
    case when tf_okato is null then 0
			when o2.id is null then -1
			else o2.id end as okato_id,
    case when substr(mcod,1,2) is null then 0
			when f1.id is null then -1
			else f1.id end as tfoms_id,
    case when vedpri is null then 0
			when f7.id is null then -1
			else f7.id end as vedpri_id,
    case when org is null then 0
			when r8.id is null then -1
			else r8.id end as org_id,
	nam_mop,
	nam_mok,
    ogrn,
    inn,
    kpp,
    COALESCE(f3inc.d_begin,'01.01.2000') start_dt,
    COALESCE(f3inc.d_end,'01.01.2999') end_dt
FROM ods_nsi.nsi_f003 as f3
LEFT JOIN (
    select id, ter_cd, cd_1 from
		(select id, ter_cd, cd_1, RANK() OVER (PARTITION BY ter_cd, cd_1 ORDER BY end_dt DESC) rank from dds.nsi_o002 where razdel_cd='1') o2rank
		where rank = 1 ) o2
	ON (o2.ter_cd||o2.cd_1) = cast(f3.tf_okato as text)
LEFT JOIN (
    select id, region_cd from
        (select id, region_cd, RANK() OVER (PARTITION BY region_cd ORDER BY end_dt DESC) rank from dds.nsi_f001) f1rank
        where rank = 1) f1
    ON f1.region_cd = substr(f3.mcod,1,2)
LEFT JOIN (
    select id, b_id from
        (select id, b_id, RANK() OVER (PARTITION BY b_id ORDER BY end_dt DESC) rank from dds.nsi_f007) f7rank
        where rank = 1) f7
    ON f7.b_id = cast(f3.vedpri as numeric)
LEFT JOIN (
    select id, cd from
        (select id, cd, RANK() OVER (PARTITION BY cd ORDER BY end_dt DESC) rank from dds.nsi_r008) r8rank
        where rank = 1) r8
    ON r8.cd = cast(f3.org as numeric)
LEFT JOIN (
    select ods_id, ods_med_id, d_begin, d_end from
        (select ods_id, ods_med_id, d_begin, d_end, RANK() OVER (PARTITION BY ods_med_id ORDER BY cast(d_begin as date) DESC) rank from ods_nsi.nsi_f003_include) f3inc_rank
        where rank = 1) f3inc
    ON f3inc.ods_med_id = f3.ods_id
;