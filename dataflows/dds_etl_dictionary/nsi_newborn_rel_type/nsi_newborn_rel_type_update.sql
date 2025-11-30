
	UPDATE dds.nsi_newborn_rel_type
	SET 
		update_dttm = now()
		, end_dt = cast(stg.end_dt as date)
	from stage.nsi_newborn_rel_type_tmp stg
	where nsi_newborn_rel_type.name = substr(cast(stg.name as text),1,300 ) and nsi_newborn_rel_type.start_dt = cast(stg.start_dt as date)
;
