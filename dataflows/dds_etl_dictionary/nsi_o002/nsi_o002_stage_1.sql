create table stage.nsi_o002_tmp as
select   -- 192 029 rows
	ter ter_cd, kod1 cd_1, kod2 cd_2, kod3 cd_3, razdel razdel_cd, max(centrum) centrum, max(nomakt) nomakt
	, max(status) status, max(dateutv) utv_dt, max(datevved) vved_dt 
	,(case 
		when length(max(name1))!=length(min(name1)) then STRING_AGG (name1,'' order by length(name1) desc) 
			else max(name1) end ) name 
	,(case 
		when length(max(nomdescr))!=length(min(nomdescr)) then STRING_AGG (nomdescr,'' order by length(nomdescr) desc) 
			else max(nomdescr) end ) nomdescr 
	, case 
		when max(status) in (0, 2, 3) then COALESCE(max(datevved),'01.01.2000') else '01.01.2000'
		end start_dt 
	, case 
		when max(status) = 1 then COALESCE(max(datevved),'01.01.2999') else '01.01.2999'  
		end end_dt 
FROM ods_nsi.nsi_o002   -- 192 032 rows
	group by ter,kod1,kod2,kod3,razdel
union all
select 
		'55' as ter_cd , '000' as cd_1, '000' as cd_2, '000' as cd_3, '1' as razdel_cd
		, 'г. Байконур' as centrum , 0 as nomakt,3 as status , '1996-12-31' as utv_dt,'1996-12-31' as vved_dt
		, 'Байконур' as name
		, null as nomdescr
		, '1996-12-31' as start_dt
		, '2999-01-01' as end_dt
;