

	

-->> Редактируемая часть - генерим инсерт из питоновского скрипта

insert into dds.nsi_mkb10
select stg.id
	, coalesce(stg.b_id,-1)
	, case when stg.b_id is null then 0
			when par.id is null then -1
			else par.id end
	, coalesce(substr(cast(stg.cd as text),1,100 ),'')
	, substr(cast(stg.rec_cd as text),1,100 )
	, coalesce(substr(cast(stg.name as text),1,800 ),'')
	, cast(stg.additional_cd as numeric)
	, coalesce(cast(stg.active_flg as numeric),-1)
	, cast(stg.start_dt as date)
	, cast(stg.end_dt as date)
	, now(), now() 
from stage.nsi_mkb10_tmp stg
	left join (select b_id, start_dt from dds.nsi_mkb10) key ON  key.b_id = stg.b_id and key.start_dt = cast(stg.start_dt as date)
	left join (select id, b_id from stage.nsi_mkb10_tmp) par ON  stg.parent_id = par.b_id
WHERE key.b_id is null
;

