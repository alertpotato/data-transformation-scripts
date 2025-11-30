create table stage.nsi_f010_tmp as
SELECT kod_tf region_cd
    , case when kod_okato is null then 0
			when o2.id is null then -1
			else o2.id end as okato_id
    , case when okrug is null then 0
			when f15.id is null then -1
			else f15.id end as okrug_id
    , okrug okrug_cd
    , subname name
    , COALESCE(datebeg,'01.01.2000') start_dt
    ,case when cast(COALESCE(dateend,'01.01.2999') as date)>now() then '01.01.2999' else COALESCE(dateend,'01.01.2999') end as end_dt
FROM ods_nsi.nsi_f010 f10
LEFT JOIN (
    select id, ter_cd, cd_1 from
		(select id, ter_cd, cd_1, RANK() OVER (PARTITION BY ter_cd, cd_1 ORDER BY end_dt DESC) rank from dds.nsi_o002 where razdel_cd='1') o2rank
		where rank = 1 ) o2
	ON (o2.ter_cd||o2.cd_1) = cast(f10.kod_okato as text)
LEFT JOIN (
    select id, cd from
		(select id, cd, RANK() OVER (PARTITION BY cd ORDER BY end_dt DESC) rank from dds.nsi_f015) f15rank
		where rank = 1 ) f15
	ON f15.cd = f10.okrug
;