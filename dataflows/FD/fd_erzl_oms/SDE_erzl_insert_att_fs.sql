/*
   Наполнение таблицы фактов (пока fs) по прикрепленным к МО
   Версия: 1
   Дата: 13.12.2023
   Изменения:
*/

delete from dma_pre_oms.w_erzl_attached_fs
 where period = '{{params.period}}';

---

insert into dma_pre_oms.w_erzl_attached_fs
(
   day_dt,
   period,
   attach_id,
   oip,
   enp,
   smo,
   smo_okato,
   gender,
   age,
   mo_code,
   mo_id,
   mo_okato,
   mo_f_id,
   attach_type,
   area_type,
   attach_method,
   date_attach_b,
   date_attach_e,
   doctor_id,
   snils_doctor,
   doctor_since,
   attach_status,
   birth_date,
   birth_year,
   area_num,
   smo_okato_cd,
   smo_okato_name,
   newborn_flg,
   death_dt,
   mo_nam_mok,
   smo_region,
   smo_subject,
   w_status,
   ctzn,
   smo_nam_mok,
   parent_id,
   parent_name,
   pcy_type2,
   age_y,
   start_dt,
   end_dt,
   insert_dttm,
   update_dttm,
   datasource_id
)
select sr.period::date day_dt,
       sr.period,
       sr.attach_id,
       sr.oip,
       sr.enp,
       sr.smo,
       sr.smo_okato,
       sr.gender,
       sr.age,
       sr.mo_code,
       sr.mo_id,
       sr.mo_okato,
       sr.mo_f_id,
       sr.attach_type,
       sr.area_type,
       sr.attach_method,
       sr.date_attach_b,
       sr.date_attach_e,
       sr.doctor_id,
       sr.snils_doctor,
       sr.doctor_since,
       sr.attach_status,
       sr.birth_date,
       sr.birth_year,
       null as area_num,
       coalesce(substring(smo_okato, 1, 2), 'Не определено') as smo_okato_cd,
       coalesce(o02.name, 'Не определено')  smo_okato_name,
       case
          when sr.period::date - 90 > birth_date::date then 0
          else 1
       end as newborn_flg,
       null as death_dt,
       coalesce(f03.nam_mok, 'Не определено') as mo_nam_mok,
       coalesce(f01_o.region_cd, f01.region_cd, 'Не определено') as smo_region,
       coalesce(f10_o.name, f10.name, 'Не определено') as smo_subject,
       coalesce(wst.social_status, '0') as w_status,
       coalesce(ctz.rus_ctzn_oksm, 0) as ctzn,
       coalesce(f02.nam_smok, 'Не определено') as smo_nam_smok,
       coalesce(sd.head_org_id::text, 'Не определено') as parent_id,
       coalesce(sd.head_org_name, 'Не определено') as parent_name,
       coalesce(ctz.pcy_type, 'Не определено') as pcy_type2,
       case
          when position('Г' in sr.age) != 0 then substring(sr.age, 1, position('Г' in sr.age) - 1)::smallint
          else 0
       end as age_y,
       sr.period::date as start_dt,
       null as end_dt,
       localtimestamp as insert_dttm,
       localtimestamp as update_dttm,
       'file' as datasource_id
  from ods_erzl.oms_attach as sr
       left join dds.nsi_o002 as o02 on (sr.smo_okato = o02.ter_cd || o02.cd_1
                                     and o02.cd_2 || o02.cd_3|| o02.razdel_cd = '0000001'
                                     and sr.period::date between o02.start_dt and o02.end_dt)
       left join dds.nsi_f001 as f01_o on (o02.id = f01_o.okato_id
                                       and sr.period::date between f01_o.start_dt and f01_o.end_dt)
       left join dds.nsi_f010 as f10_o on (f01_o.region_id = f10_o.id
                                       and sr.period::date between f10_o.start_dt and f10_o.end_dt)
       left join dds.nsi_f003 as f03 on (sr.mo_code = f03.mo_cd
                                     and sr.period::date between f03.start_dt and f03.end_dt)
       left join dds.nsi_f002 as f02 on (sr.smo = f02.smo_cd
                                     and sr.period::date between f02.start_dt and f02.end_dt)
       left join dds.nsi_f001 as f01 on (f02.tfoms_id = f01.id
                                     and sr.period::date between f01.start_dt and f01.end_dt)
       left join dds.nsi_f010 as f10 on (f01.region_id = f10.id
                                     and sr.period::date between f10.start_dt and f10.end_dt)
       left join dma_pre_oms.w_smo_d as sd on (sr.smo = sd.smo_cd
                                       and sr.period::date between sd.start_dt and sd.end_dt)
       left join dma_calc.w_erzl_work_tmp as wst on (wst.oip = sr.oip)
       left join dma_calc.w_erzl_oksm_tmp as ctz on (ctz.oip = sr.oip and ctz.period = '{{params.period}}')
 where sr.period = '{{params.period}}'
;


-- '2023-07-01' -- Query OK, 187436523 rows affected (execution time: 00:09:33; total time: 00:09:33)


analyze dma_pre_oms.w_erzl_attached_fs;

