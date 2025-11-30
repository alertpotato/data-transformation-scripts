
	UPDATE dds.nsi_ed_izm
	SET 
		update_dttm = now()
		, full_name = coalesce(substr(cast(stg.full_name as text),1,300), '')
		, short_name = coalesce(substr(cast(stg.short_name as text),1,60), '')
		, print_name = substr(cast(stg.print_name as text),1,60)
		, measurement = substr(cast(stg.measurement as text),1,60)
		, ucum = substr(cast(stg.ucum as text),1,60)
		, coefficient = substr(cast(stg.coefficient as text),1,300)
		, formula = substr(cast(stg.formula as text),1,300)
		, conversion_id = cast(par.id as numeric)
		, conversion_name = substr(cast(stg.conversion_name as text),1,60)
		, okei_cd = substr(cast(stg.okei_cd as text),1,60)
		, nsi_eec_cd = substr(cast(stg.nsi_eec_cd as text),1,60)
		, end_dt = cast(stg.end_dt as date)
	from stage.nsi_ed_izm_tmp stg
		left join (select b_id, start_dt from dds.nsi_ed_izm) key ON  key.b_id = cast(stg.b_id as numeric) and key.start_dt = cast(stg.start_dt as date)
		left join (select id, b_id from stage.nsi_ed_izm_tmp) par ON stg.conversion_id = par.b_id
	where nsi_ed_izm.b_id = cast(stg.b_id as numeric) and nsi_ed_izm.start_dt = cast(stg.start_dt as date)

;

