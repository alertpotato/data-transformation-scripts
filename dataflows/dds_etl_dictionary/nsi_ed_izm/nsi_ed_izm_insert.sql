
insert into dds.nsi_ed_izm
	select 
		stg.id
		, cast(stg.b_id as numeric)
		, coalesce(substr(cast(stg.full_name as text),1,300), '')
		, coalesce(substr(cast(stg.short_name as text),1,60), '')
		, substr(cast(stg.print_name as text),1,60)
		, substr(cast(stg.measurement as text),1,60)
		, substr(cast(stg.ucum as text),1,60)
		, substr(cast(stg.coefficient as text),1,300)
		, substr(cast(stg.formula as text),1,300)
--		, cast(stg.conversion_id as numeric)
		, par.id 
		, substr(cast(stg.conversion_name as text),1,60)
		, substr(cast(stg.okei_cd as text),1,60)
		, substr(cast(stg.nsi_eec_cd as text),1,60)
		, substr(cast(stg.nsi_eec_element_cd as text),1,60)
		, cast(stg.start_dt as date)
		, cast(stg.end_dt as date)
		, now(), now()
	from stage.nsi_ed_izm_tmp stg
		left join (select b_id, start_dt from dds.nsi_ed_izm) key ON  key.b_id = cast(stg.b_id as numeric) and key.start_dt = cast(stg.start_dt as date)
		left join (select id, b_id from stage.nsi_ed_izm_tmp) par ON stg.conversion_id = par.b_id
	WHERE key.b_id is null

;

