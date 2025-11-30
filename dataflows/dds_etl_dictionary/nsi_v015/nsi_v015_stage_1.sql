create table stage.nsi_v015_tmp as
SELECT  case when key.id is null then nextval('dds.nsi_v015_id_seq'::regclass) 
				else key.id end
	, recid b_id, code cd
	, name name
	, high high_id
	, okso okso_cd
	, COALESCE(datebeg,'01.01.2000') start_dt
	, case when cast(COALESCE(dateend,'01.01.2999') as date) > now() then '01.01.2999' else COALESCE(dateend,'01.01.2999') end as end_dt
FROM ods_nsi.nsi_v015 as v15 
left join (select id, b_id, start_dt from dds.nsi_v015) key ON  key.b_id = cast(v15.recid as numeric) and key.start_dt = cast(COALESCE(v15.datebeg,'01.01.2000') as date)
;