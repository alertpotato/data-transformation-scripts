create table stage.nsi_mkb10_tmp as
select case when key.id is null then nextval('dds.nsi_mkb10_id_seq'::regclass) 
				else key.id end
	, mkb.id b_id
	, id_parent parent_id
	, mkb_code cd, rec_code rec_cd, mkb_name name
	, addl_code additional_cd, actual active_flg
	, COALESCE(date,'01.01.2000') as start_dt 
	, '01.01.2999' as end_dt
FROM ods_nsi.mz_mkb10 as mkb
left join (select id, b_id, start_dt from dds.nsi_mkb10) key ON  key.b_id = mkb.id and key.start_dt = cast(COALESCE(mkb.date,'01.01.2000') as date)
;