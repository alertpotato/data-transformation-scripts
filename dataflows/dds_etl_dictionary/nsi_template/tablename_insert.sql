
-->> Редактируемая часть - генерим инсерт из питоновского скрипта
	
	--Джоин таблицы из dds по полям определяющим уникальность строки.
	--Даты всегда являются частью условия key.start_dt=stg.start_dt

	insert into dds.___TABLENAME 
	select stg.id,
		coalesce(substr(cast(stg.___SOMECOLUMN as text),1,300 ),''),
		cast(stg.start_dt as date),
		cast(stg.end_dt as date),
		now(), now() 
	from stage.___TABLENAME_tmp stg
		left join (select id,___UNIQUE_COLUMN from dds.___TABLENAME) key on key.___UNIQUE_COLUMN=stg.___UNIQUE_COLUMN and key.start_dt=stg.start_dt
	WHERE key.id is null
	


;
