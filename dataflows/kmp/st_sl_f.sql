insert into kmp.st_sl_f
select 
	sl.master_person_id ,
	sl.id as sl_id,
	sl.z_sl_id,
	sl.profil_k_id ,
	sl.profil_id,
	sl.vid_hmp_id,
	sl.sum_m,
	sl.in_dt,
	sl.out_dt,
	sl.tal_num::varchar(60),
	sl.det_flg ,
	sl.nhistory ,
	sl.kd,
	sl.kmk_cd,
	sl.metod_hmp_id,
	sl.model_hmp_id,
	sl.c_zab_id,
	sl.sl_b_id,
	sl.prvs_id,
	sl.ill_act_cd,
	z_sl.sp_id,
	z_sl.schet_id,
	z_sl.usl_ok_id,
	z_sl.region_cd,
	z_sl.period_cd,
	z_sl.vidpom_id,
	z_sl.rslt_id,
	z_sl.ishod_id,
	z_sl.for_pom_id,
	z_sl.oplata_cd,
	z_sl.npr_mo_id,
	z_sl.lpu_id,
	z_sl.npr_dt,
	z_sl.enp_num,
	z_sl.novor,
	z_sl.death_dt,
	sl_ds.mkb_0_cd,
	sl_ds.mkb_1_cd,
	sl_ds.mkb_2_cds,
	sl_ds.mkb_3_cds,
	sl_ds.mkb_9_cds,
	schet.region_cd as schet_region_cd,
	schet.plat_id,
	schet.mo_id
from 
	dds.sl
	inner join kmp.ods_z_sl as z_sl on sl.master_person_id = z_sl.master_person_id  and sl.z_sl_id = z_sl.id
	inner join kmp.dm_sl_ds_f as sl_ds on sl.master_person_id  = sl_ds.master_person_id  and sl_ds.sl_id = sl.id 
	inner join dds.schet as schet on z_sl.schet_id = schet.id 
where
	sl.master_person_id != 0 and
	z_sl.master_person_id != 0 and
	sl_ds.master_person_id != 0 and
	sl.period_cd = {{ params.period_cd }} and
	z_sl.period_cd  = {{ params.period_cd }} and
	sl_ds.period_cd = {{ params.period_cd }} and
	schet.period_cd = {{ params.period_cd }} 
