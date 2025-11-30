/*
   Обработка ошибочных записей таблицы err_inv_mservice_fs
   Версия: 1
   Дата: 29.05.2024
   Автор: Богословский О.
*/

set search_path to dma_pre_oms, dma_calc;

--- 1 - удаление из таблицы ошибок записей с ключом, который присутствует в соответствующих STAGE-таблице или факте

delete from err_inv_mservice_fs as e
 where exists (select 1
                 from w_inv_mservice_fs as s
                where s.usl_record_id = e.usl_record_id);


delete from err_inv_mservice_fs as e
 where exists (select 1
                 from w_inv_mservice_f as f
                where f.usl_record_id = e.usl_record_id);

--- 2 - удаление из таблицы ошибок дубликатов ключей (остается последняя по времени попавшая в STAGE-таблицу)

with wcte as
(
select usl_record_id,
       insert_dttm
  from (select usl_record_id,
               insert_dttm,
               row_number() over (partition by usl_record_id order by insert_dttm desc) as rn
          from err_inv_mservice_fs
       ) as t
 where t.rn > 1
)
delete from err_inv_mservice_fs as s
 using wcte
 where s.usl_record_id = wcte.usl_record_id
   and s.insert_dttm = wcte.insert_dttm;

--- 3 - перемещение всех записей из таблицы ошибок в STAGE-таблицу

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
   comentu,
   insert_dttm,
   update_dttm
)
select usl_record_id,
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
       comentu,
       insert_dttm,
       update_dttm
  from err_inv_mservice_fs;


analyze w_inv_mservice_fs;

--- 4 - очистка таблицы ошибок

truncate table err_inv_mservice_fs;
