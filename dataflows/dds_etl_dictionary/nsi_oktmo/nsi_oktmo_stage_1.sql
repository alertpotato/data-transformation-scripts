create table stage.nsi_oktmo_tmp as
SELECT ter ter_cd, kod1 cd1, kod2 cd2, kod3 cd3
	, kc k_number, razdel razdel_cd, name1 name
	, centrum add_info, nomdescr descr
	, status status_cd
	, case
		when status in (0, 2, 3) then COALESCE(datevved,'01.01.2000')
		end start_dt
	, case
		when status = 1 then COALESCE(datevved,'01.01.2999') else '01.01.2999' 
		end end_dt
FROM ods_nsi.rst_oktmo
union all
select 
		'55' as ter_cd , '000' as cd1, '000' as cd2, '000' as cd3, '0' as k_number ,'1' as razdel_cd
		, 'Город Байконур' as name , 'г. Байконур' as add_info, 'Байконур' as descr, 3 as status_cd 
		, '1996-12-31' as start_dt
		, '2999-01-01' as end_dt
;