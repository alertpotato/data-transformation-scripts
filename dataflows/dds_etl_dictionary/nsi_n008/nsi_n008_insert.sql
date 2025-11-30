 
-->> Редактируемая часть 2 - генерим инсерт из питоновского скрипта
	
	--Джоин таблицы из dds по полям определяющим уникальность строки. При инсерте внешних ключей не забываем добавить coalesce(___foreign_key,0).
	--Даты всегда являются частью условия key.start_dt=stg.start_dt

	insert into dds.nsi_n008 
	select nextval('dds.nsi_n008_id_seq'::regclass)
		, coalesce(cast(stg.b_id as numeric),-1)
		, stg.mrf_id
		, coalesce(substr(cast(stg.name as text),1,300 ),'')
		, cast(stg.start_dt as date)
		, cast(end_dt as date)
		, now(), now() 
	from stage.nsi_n008_tmp stg
		left join (select b_id, start_dt from dds.nsi_n008) key ON key.b_id = cast(stg.b_id as numeric) and key.start_dt = cast(stg.start_dt as date)
	WHERE key.b_id is null
	


;

