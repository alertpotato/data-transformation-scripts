/*
   Заполнение stage-таблицы фактов w_inv_mservice_fs - Оказание медицинских услуг
   Версия: 3
   Дата: 19.02.2024
   Автор: Богословский О.
*/

-- select localtimestamp;

set search_path to dma_pre_oms, dma_calc;

truncate table w_inv_mservice_fs;


insert into w_inv_mservice_fs
(
   usl_record_id,
   usl_id,
   usl_cd,
   period_cd,
   master_person_id,
   region_cd,
   centr_usl_id,
   sl_id,
   serv_b_id,
   usl_level_cd,
   p_otk_flg,
   npl_cd,
   kol_usl,
   det_flg,
   tarif,
   sumv_usl,
   in_dt,
   out_dt,
   vid_vme_id,
   profil_id,
   prvs_id,
   lpu_id,
   ds_id,
   comentu
)
select id as usl_record_id,
       usl_id,
       usl_cd,
       period_cd,
       master_person_id,
       region_cd,
       centr_usl_id,
       sl_id,
       serv_b_id,
       usl_level_cd,
       p_otk_flg,
       npl_cd,
       kol_usl,
       det_flg,
       tarif,
       sumv_usl,
       in_dt,
       out_dt,
       vid_vme_id,
       profil_id,
       prvs_id,
       lpu_id,
       ds_id,
       comentu
  from dds.usl
 where '{{params.cur_date_dds}}'::date = update_dttm::date;


analyze w_inv_mservice_fs;
