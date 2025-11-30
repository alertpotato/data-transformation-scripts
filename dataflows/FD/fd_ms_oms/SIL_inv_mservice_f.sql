/*
   Заполнение таблицы фактов w_inv_mservice_f -  Оказание медицинских услуг
   Версия: 3
   Дата: 19.02.2024
   Автор: Богословский О.
   Изменения:
      версия: 4.0 - 27.06.2024 - Богословский О. - KMP-3768 - Изменить расчет поля smo_region_cd в w_inv_mcare_f
*/

set search_path to dma_pre_oms, dma_calc;


truncate table w_serv_id_tmp;


insert into w_serv_id_tmp
(
   usl_record_id,
   insert_dttm
)
select f.usl_record_id,
       f.insert_dttm
  from w_inv_mservice_f as f
 where exists (select 1
                 from w_inv_mservice_fs as s
                where s.usl_record_id = f.usl_record_id);


analyze w_serv_id_tmp;


---


delete from w_inv_mservice_f as f
 where exists (select 1
                 from w_serv_id_tmp as t
                where t.usl_record_id = f.usl_record_id);


analyze w_inv_mservice_f;


---


insert into w_inv_mservice_f
(
   usl_record_id,
   period,
   dt_id,
   day_dt,
   master_person_w_id,
   master_person_id,
   master_person_enp_hash,
   smo_region_cd,
   smo_w_id,
   smo_id,
   smo_cd,
   mo_region_cd,
   mo_w_id,
   mo_id,
   mo_cd,
   lpu_region_cd,
   lpu_w_id,
   lpu_id,
   lpu_cd,
   mkb10_w_id,
   mkb10_id,
   mkb10_cd,
   v001_w_id,
   v001_id,
   v001_cd,
   v002_w_id,
   v002_id,
   v002_cd,
   v021_w_id,
   v021_id,
   v021_cd,
   centr_w_id,
   centr_id,
   centr_cd,
   sl_id,
   usl_cd,
   usl_id,
   serv_b_id,
   usl_level_cd,
   disclaimer_flg,
   scope_usl,
   qty_usl,
   det_flg,
   tarif_usl,
   sumv_usl,
   comment_usl,
   start_dt,
   end_dt,
   active_flg,
   deleted_flg,
   datasource,
   insert_dttm
)
select usl.usl_record_id,
       to_date(usl.period_cd || '01', 'yyyymmdd')::varchar(10) as period,
       dt.dt_id,
       dt.day_dt,
       mp.w_id as master_person_w_id,
       mp.mperson_id as master_person_id,
       mp.enp_hash as master_person_enp_hash,
       mc.smo_region_cd,
       mc.smo_w_id,
       mc.smo_id,
       mc.smo_cd,
       mc.mo_region_cd,
       mc.mo_w_id,
       mc.mo_id,
       mc.mo_cd,
       mc.lpu_region_cd,
       mc.lpu_w_id,
       mc.lpu_id,
       mc.lpu_cd,
       mkb.w_id as mkb10_w_id,
       mkb.id as mkb10_id,
       mkb.cd as mkb10_cd,
       v001.w_id v001_w_id,
       v001.id as v001_id,
       v001.cd as v001_cd,
       coalesce(v002.w_id, 2) as v002_w_id,
       coalesce(v002.id, 0) as v002_id,
       coalesce(v002.business_key, -2) as v002_cd,
       v021.w_id as v021_w_id,
       v021.id as v021_id,
       v021.business_key as v021_cd,
       centr.w_id as centr_w_id,
       centr.id as centr_id,
       centr.business_key as centr_cd,
       usl.sl_id,          -- Идентификатор случая - SL   numeric(38)
       usl.usl_cd,         -- Код услуги. Заполняется в соответствии с территориальным классификатором услуг.  varchar(20)
       usl.usl_id,         -- Указывается в соответствии с номенклатурой медицинских услуг (централизованнй справочник услуг в ХД)  numeric(38)
       usl.serv_b_id,      -- Номер записи в реестре услуг. Уникальный идентификатор, сохраняемый в ИС ТФОМС, позволяющий в дальнейшем однозначно определить услугу (для нового формата)  bpchar(36)
       usl.usl_level_cd,   --Уровень учета услуги: 1 – услуга соответствует случаю, т.е. определяет его (обращение, посещение и т.д.); 2 – услуга детализирует или дополняет случай (посещения в составе обращения, исследования, иные простые и комплексные медицинские услуги).   numeric(3)
       case
          when usl.p_otk_flg = 1 then 'Y'
          else 'N'
       end as disclaimer_flg,       -- Признак отказа от услуги. Значение по умолчанию: 0. В случае отказа указывается значение 1
       usl.npl_cd as scope_usl,     -- "Неполный объём. 1 – документированный отказ больного; 2 – медицинские противопоказания; 3 – прочие причины (умер, переведён в другое отделение и пр.); 4 – ранее проведённые услуги в пределах установленных сроков"   numeric(1)
       usl.kol_usl as qty_usl,      -- Количество услуг (кратность услуги)  numeric(8, 2)
       case
          when usl.det_flg = 1 then 'Y'
          else 'N'
       end as det_flg,              -- Признак детского профиля. 0-нет, 1-да  numeric(1)
       usl.tarif as tarif_usl,      --  Тариф numeric(17, 2)
       usl.sumv_usl as sumv_usl,    -- Стоимость медицинской услуги, выставленная к оплате (руб.)  numeric(17, 2)
       usl.comentu as comment_usl,  -- Служебное поле varchar(250)
       usl.in_dt as start_dt,
       usl.out_dt as end_dt,
       'Y' as active_flg,
       'N' as deleted_flg,
       'w_inv_mservice_fs',
       coalesce(stmp.insert_dttm, localtimestamp) as insert_dttm
  from w_inv_mservice_fs as usl
       left join w_serv_id_tmp as stmp on (stmp.usl_record_id = usl.usl_record_id)
       join w_day_d dt on (dt.day_dt = usl.out_dt)
       join w_inv_mcare_f as mc on (mc.sl_id = usl.sl_id)
       join w_nsi_v001_d as v001 on (usl.vid_vme_id = v001.id
                                 and usl.out_dt between v001.start_dt and v001.end_dt)
       join w_nsi_v021_d as v021 on (usl.prvs_id = v021.id
                                 and usl.out_dt between v021.start_dt and v021.end_dt)
       left join w_nsi_v002_d as v002 on (usl.profil_id = v002.id
                                      and usl.out_dt between v002.start_dt and v002.end_dt)
       left join w_nsi_mkb10_d as mkb on (usl.ds_id = mkb.id
                                      and usl.out_dt between mkb.start_dt and mkb.end_dt)
       left join w_nsi_catalog_mservices_d as centr on (usl.centr_usl_id = centr.id
                                                    and usl.out_dt between centr.start_dt and centr.end_dt)
       left join w_mperson_d as mp on (usl.master_person_id = mp.mperson_id
                                   and usl.out_dt between mp.start_dt and mp.end_dt)
;


analyze w_inv_mservice_f;
