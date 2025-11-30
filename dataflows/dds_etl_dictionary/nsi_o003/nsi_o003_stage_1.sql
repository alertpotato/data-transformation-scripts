create table stage.nsi_o003_tmp as 
SELECT kod cd 
	, concat(max(name11), max(name12)) name
	, razdel razdel_cd, NULL prazdel_cd 
	, STRING_AGG (nomdescr,'' order by rownum ASC) nomdescr 
	, max(nomakt) nomakt 
	, max(status) status -- Тип последнего изменения (фактически - 1 символ перед запятой), где:   
				-- 1 - аннулировать; 2 - изменить реквизит, кроме кода; 3 - включить; 0 - начальная загрузка 
	, max(dateutv) utv_dt, max(datevved) vved_dt 
	, case
		when max(status) in (0, 2, 3) then COALESCE(max(datevved),'01.01.2000') else '01.01.2000'
		end start_dt
	, case
		when max(status) = 1 then COALESCE(max(datevved),'01.01.2999') else '01.01.2999' 
		end end_dt
FROM (select row_number() over() rownum,o3.* from ods_nsi.nsi_o003 o3) oo3 
group by razdel,kod
;