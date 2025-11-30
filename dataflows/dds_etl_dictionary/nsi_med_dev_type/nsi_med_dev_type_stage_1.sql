create table stage.nsi_med_dev_type_tmp as
SELECT  case when key.id is null then nextval('dds.nsi_med_dev_type_id_seq'::regclass) 
				else key.id end id,
	ods.id as b_id
	, rzn rzn_cd, parent parent_id, name name, actual actual_flg, order_n order_num
	, '01.01.2000' start_dt
	, '01.01.2999' end_dt
FROM ods_nsi.nsi_med_dev_type as ods
left join (select id, b_id, start_dt from dds.nsi_med_dev_type) key ON  key.b_id = cast(ods.id as numeric) and key.start_dt = cast('01.01.2000' as date)
;