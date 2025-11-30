insert into kmp.ods_usl
select 
	usl.*,
	nsi_v001.cd as nsi_v001_cd
from dds.usl 
	left outer join dds.nsi_v001 on nsi_v001.id=usl.vid_vme_id
where 
	usl.period_cd = {{ params.period_cd }}
;