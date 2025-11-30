

insert into dds.nsi_f001_info 
select nextval('dds.nsi_f001_info_id_seq'::regclass)
	, coalesce(cast(stg.tfoms_id as numeric),-1)
	, substr(cast(stg.region_cd as text),1,3 )
	, substr(cast(stg.INDEX as text),1,6 )
	, coalesce(substr(cast(stg.address as text),1,500 ),'')
	, coalesce(substr(cast(stg.fam_dir as text),1,120 ),'')
	, coalesce(substr(cast(stg.im_dir as text),1,120 ),'')
	, substr(cast(stg.ot_dir as text),1,120 )
	, coalesce(substr(cast(stg.phone as text),1,40 ),'')
	, coalesce(substr(cast(stg.fax as text),1,40 ),'')
	, coalesce(substr(cast(stg.hot_line as text),1,40 ),'')
	, coalesce(substr(cast(stg.e_mail as text),1,50 ),'')
	, coalesce(cast(stg.kf_tf as numeric),-1)
	, substr(cast(stg.www as text),1,100 )
	, cast(stg.start_dt as date)
	, cast(stg.end_dt as date)
	, now(), now()
from stage.nsi_f001_info_tmp stg
left join (select region_cd, start_dt from dds.nsi_f001_info) key 
	ON  stg.region_cd = key.region_cd and key.start_dt = cast(stg.start_dt as date)
WHERE key.region_cd is null  

;

