create table stage.nsi_f030_podr_tmp as  --146 470 /156 010 rows
SELECT 
	 case --when mo_code is null then 0 
			when f30.id is null then -1 
			else f30.id end as mo_id	
	, podr_address address, podr_address_guid address_guid
	, podr_uniq_code uniq_cd, podr_reg_code reg_cd
	, podr_full_name full_name, podr_frmo_oid frmo_oid
	, podr_vid vid_name, podr_usl usl_name
	, podr_prof prof_name, podr_phone_number phone_number 
	, COALESCE(d_begin,'01.01.2000') start_dt
	, case when cast(COALESCE(d_end,'01.01.2999') as date) > now() then '01.01.2999' else COALESCE(d_end,'01.01.2999') end as end_dt
	, out_reason out_reason
FROM ods_nsi.nsi_f030 as f030
LEFT JOIN (
	select id, uniq_cd, reg_cd, mo_cd from 
		(select id, uniq_cd, reg_cd, mo_cd, RANK() OVER (PARTITION BY uniq_cd ORDER BY end_dt DESC) rank from dds.nsi_f030) f30_rank 
		where rank = 1 ) f30 
	ON f30.uniq_cd = cast(f030.uniq_code as text) and f30.reg_cd = cast(f030.reg_code as text) and f30.mo_cd = cast(f030.mcod as text)
where f030.podr_uniq_code is not null
;