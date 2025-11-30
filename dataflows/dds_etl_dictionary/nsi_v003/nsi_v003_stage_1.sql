create table stage.nsi_v003_tmp as
SELECT  case when key.id is null then nextval('dds.nsi_v003_id_seq'::regclass) 
				else key.id end
	, idrl b_id, licname name
	, ierarh ierarh_id
	, prim prim_flg
	,COALESCE(datebeg,'01.01.2000') start_dt
	,case when cast(COALESCE(dateend,'01.01.2999') as date) > now() then '01.01.2999' else COALESCE(dateend,'01.01.2999') end as end_dt
FROM ods_nsi.nsi_v003 as v3
left join (select id, b_id, start_dt from dds.nsi_v003) key ON  key.b_id = cast(v3.idrl as numeric) and key.start_dt = cast(COALESCE(v3.datebeg,'01.01.2000') as date)
;