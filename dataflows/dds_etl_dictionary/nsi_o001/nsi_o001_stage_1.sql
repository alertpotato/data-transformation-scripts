create table stage.nsi_o001_tmp as
SELECT kod cd, alfa2 alpha2_cd, alfa3 alpha3_cd --, name11 name, name12 full_name
	, concat(name11, name12) name
	, nomdescr nomdescr, nomakt nomakt
	, status status -- Тип последнего изменения (фактически - 1 символ перед запятой), где:  
					--	1 - аннулировать; 2 - изменить реквизит, кроме кода; 3 - включить; 0 - начальная загрузка
	, dateutv utv_dt, datevved vved_dt
	, case
		when status in (0, 2, 3) then COALESCE(datevved,'01.01.2000')
		end start_dt
	, case
		when status = 1 then COALESCE(datevved,'01.01.2999') else '01.01.2999' 
		end end_dt
FROM ods_nsi.nsi_o001
;