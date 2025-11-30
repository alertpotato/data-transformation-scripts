create table stage.nsi_f042_tmp as
select 
	ods_id 
	,uidekmp cd
	,idekmp ekmp_id
	,n_expert n_expert_cd
	,case when f042.oktmo_p is null then 0 when oktmo.id is null then -1
		else oktmo.id end as oktmo_id
	,case when f042.name_e is null then 0 when r10.id is null then -1
		else r10.id end as isk_id
	,d_begin start_dt
	,replace(d_end,'01.01.0001','01.01.2999') end_dt
from ods_nsi.nsi_f042 f042
LEFT JOIN (
	select id, ter_cd, cd1, cd2, cd3, razdel_cd from 
		(select id, ter_cd, cd1, cd2, cd3, razdel_cd, RANK() OVER (PARTITION BY ter_cd, cd1, cd2, cd3 ORDER BY end_dt DESC,razdel_cd ASC) rank from dds.nsi_oktmo) oktmo_rank 
		where rank = 1 ) oktmo 
		ON cast(f042.oktmo_p as text) = --case when razdel_cd = '1' then concat(lpad(ter_cd,2,'0'), lpad(cd1,3,'0'), lpad(cd2,3,'0')) 
			--else 
			concat(lpad(ter_cd,2,'0'), lpad(cd1,3,'0'), lpad(cd2,3,'0'), lpad(cd3,3,'0')) --end
LEFT JOIN (
    select id, cd from
		(select id, cd, RANK() OVER (PARTITION BY cd ORDER BY end_dt DESC) rank from dds.nsi_r010) r10rank
		where rank = 1 ) r10
	ON r10.cd = cast(f042.name_e as numeric)
;