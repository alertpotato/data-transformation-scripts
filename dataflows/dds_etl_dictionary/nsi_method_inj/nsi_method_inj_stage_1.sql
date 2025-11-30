create table stage.nsi_method_inj_tmp as
SELECT  case when key.id is null then nextval('dds.nsi_method_inj_id_seq'::regclass) 
				else key.id end id
	, ods.id as b_id
	, name_rus name_rus, name_eng name_eng, parent parent_id, nsi_code_eec nsi_eec_cd, nsi_element_code_eec nsi_eec_element_cd
	, '01.01.2000' start_dt
	, '01.01.2999' end_dt
FROM ods_nsi.nsi_method_inj as ods
left join (select id, b_id, start_dt from dds.nsi_method_inj) key 
	ON  key.b_id = ods.id and key.start_dt = cast('01.01.2000' as date)
;