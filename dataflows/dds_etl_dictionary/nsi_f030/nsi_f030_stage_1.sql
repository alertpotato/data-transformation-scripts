create table stage.nsi_f030_tmp as
SELECT distinct
	 case when f030.oktmo_code is null then '0' 
			when oktmo.id is null then '-1' 
			else oktmo.id end as oktmo_id	
	, uniq_code uniq_cd
	, reg_code reg_cd
	, mcod mo_cd, nam_mop nam_mop, nam_mok nam_mok
	, inn inn, kpp kpp, ogrn ogrn, frmo_oid frmo_oid
	, is_osp is_osp_flg, activity_type activity_type_name
	, case when okopf is null then 0 
			when okopf.id is null then -1 
			else okopf.id end as okopf_id
	, case when okfs_code is null then 0 
			when okfs.id is null then -1 
			else okfs.id end as okfs_id	
	, founder founder_name, addr_j addr_j, address_guid address_guid
	, phone1 phone1, e_mail1 e_mail1
	, COALESCE(d_begin,'01.01.2000') start_dt
	, case when cast(COALESCE(d_end,'01.01.2999') as date) > now() then '01.01.2999' else COALESCE(d_end,'01.01.2999') end as end_dt
	, out_reason out_reason
FROM ods_nsi.nsi_f030 as f030
LEFT JOIN (
	select id, ter_cd, cd1, cd2, cd3, razdel_cd from 
		(select id, ter_cd, cd1, cd2, cd3, razdel_cd, RANK() OVER (PARTITION BY ter_cd, cd1, cd2, cd3, razdel_cd ORDER BY end_dt DESC) rank from dds.nsi_oktmo) oktmo_rank 
		where rank = 1 ) oktmo 
		ON cast(f030.oktmo_code as text) = case when razdel_cd = '1' then concat(lpad(ter_cd,2,'0'), lpad(cd1,3,'0'), lpad(cd2,3,'0')) 
												else concat(lpad(ter_cd,2,'0'), lpad(cd1,3,'0'), lpad(cd2,3,'0'), lpad(cd3,3,'0')) end
LEFT JOIN (
	select id, cd from (select id, cd, RANK() OVER (PARTITION BY cd ORDER BY end_dt DESC) rank from dds.nsi_okopf) okopf_rank 
		where rank = 1 ) okopf 
		ON regexp_replace(okopf.cd,' ', '', 'g') = cast(f030.okopf as text)
LEFT JOIN (
	select id, cd from (select id, cd, RANK() OVER (PARTITION BY cd ORDER BY end_dt DESC) rank from dds.nsi_okfs) okfs_rank where rank = 1 ) okfs 
		ON okfs.cd = cast(f030.okfs_code as text)
--where uniq_code = 28202201700
;