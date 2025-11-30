create table stage.nsi_ed_izm_tmp as
SELECT  case when key.id is null then nextval('dds.nsi_ed_izm_id_seq'::regclass) 
				else key.id end id
	, ods.id as b_id
	, fullname full_name, shortname short_name, printname print_name
	, measurement measurement, ucum ucum, coefficient coefficient
	, formula formula, conversion_id conversion_id, conversion_name conversion_name
	, okei_code okei_cd, nsi_code_eec nsi_eec_cd, nsi_element_code_eec nsi_eec_element_cd
	, '01.01.2000' start_dt
	, '01.01.2999' end_dt
FROM ods_nsi.nsi_ed_izm as ods
left join (select id, b_id, start_dt from dds.nsi_ed_izm) key 
		ON  key.b_id = cast(ods.id as numeric) and key.start_dt = cast('01.01.2000' as date)
;