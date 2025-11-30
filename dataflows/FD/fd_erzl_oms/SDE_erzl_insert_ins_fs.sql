/*
   Наполнение таблицы фактов (пока fs) по застрахованным
   Версия: 1
   Дата: 13.12.2023
   Изменения:
*/

delete from dma_pre_oms.w_erzl_insured_fs
 where period = '{{params.period}}';

---

insert into dma_pre_oms.w_erzl_insured_fs
(
   day_dt,
   period,
   oip,
   enp,
   pcy_type,
   gender,
   birth_year,
   age,
   ---
   smo,
   smo_ogrn,
   smo_okato,
   pers_okato,
   dudl_date_b,
   dudl_date_e,
   dudl_type,
   ctzn_oksm,
   ---
   add_dudl_date_b,
   add_dudl_date_e,
   add_dudl_type,
   birth_date,
   ern_f,
   cancel_date,
   ---
   add_ctzn_oksm,
   status,
   area_num,
   smo_okato_cd,
   smo_okato_name,
   newborn_flg,
   death_dt,
   smo_region,
   smo_subject,
   ---
   w_status,
   ctzn,
   smo_nam_mok,
   parent_id,
   parent_name,
   pcy_type2,
   age_y,
   ---
   start_dt,
   end_dt,
   insert_dttm,
   update_dttm,
   datasource_id,
   ---
   smo_subject_ofc,
   mperson_id,
   pcy_date_b,
   pcy_date_e
)
select sr.period::date,
       sr.period,
       sr.oip,
       sr.enp,
       sr.pcy_type,
       sr.gender,
       sr.birth_year,
       sr.age,
       ---
       sr.smo,
       sr.smo_ogrn,
       sr.smo_okato,
       sr.pers_okato,
       sr.dudl_date_b,
       sr.dudl_date_e,
       sr.dudl_type,
       sr.ctzn_oksm,
       ---
       sr.add_dudl_date_b,
       sr.add_dudl_date_e,
       sr.add_dudl_type,
       sr.birth_date,
       sr.ern_f,
       sr.cancel_date,
       ---
       sr.add_ctzn_oksm,
       sr.status,
       null as area_num,
       coalesce(substring(smo_okato, 1, 2), 'Не определено') as smo_okato_cd,
       coalesce(o02.name, 'Не определено') as smo_okato_name,
       case
          when sr.period::date - 90 > birth_date::date then 0
          else 1
       end as newborn_flg,
       coalesce((substring(sr.cancel_date, 1, 8) || '01')::date + interval '1 month', null) as death_dt,
       coalesce(f01_o.region_cd, f01.region_cd, 'Не определено') as smo_region,
       coalesce(f10_o.name, f10.name, 'Не определено') as smo_subject,
       ---
       coalesce(wst.social_status, '0') as w_status,
       coalesce(ctz.rus_ctzn_oksm, 1) as ctzn,
       coalesce(f02.nam_smok, 'Не определено') as smo_nam_smok,
       coalesce(sd.head_org_id::text, 'Не определено') as parent_id,
       coalesce(sd.head_org_name, 'Не определено') as parent_name,
       coalesce(ctz.pcy_type, 'Не определено') as pcy_type2,
       case
          when position('Г' in sr.age) != 0 then substring(sr.age, 1, position('Г' in sr.age) - 1)::smallint
          else 0
       end as age_y,
       ---
       sr.period::date as start_dt,
       null as end_dt,
       localtimestamp as insert_dttm,
       localtimestamp as update_dttm,
       'ods_erzl.oms_zl' as datasource_id,
       ---
       null as smo_subject_ofc,
       null as mperson_id,
       sr.pcy_date_b::date,
       sr.pcy_date_e::date
  from ods_erzl.oms_zl as sr
       left join dds.nsi_o002 as o02 on (sr.smo_okato = o02.ter_cd || o02.cd_1
                                     and o02.cd_2 || o02.cd_3|| o02.razdel_cd = '0000001'
                                     and sr.period::date between o02.start_dt and o02.end_dt)
       left join dds.nsi_f001 as f01_o on (o02.id = f01_o.okato_id
                                       and sr.period::date between f01_o.start_dt and f01_o.end_dt)
       left join dds.nsi_f010 as f10_o on (f01_o.region_id = f10_o.id
                                       and sr.period::date between f10_o.start_dt and f10_o.end_dt)
       left join dds.nsi_f002 as f02 on (sr.smo = f02.smo_cd
                                     and sr.period::date between f02.start_dt and f02.end_dt)
       left join dds.nsi_f001 as f01 on (f02.tfoms_id = f01.id
                                     and sr.period::date between f01.start_dt and f01.end_dt)
       left join dds.nsi_f010 as f10 on (f01.region_id = f10.id
                                     and sr.period::date between f10.start_dt and f10.end_dt)
       left join dma_pre_oms.w_smo_d as sd on (sr.smo = sd.smo_cd
                                           and sr.period::date between sd.start_dt and sd.end_dt)
       left join dma_calc.w_erzl_work_tmp as wst on (wst.oip = sr.oip)
       left join dma_calc.w_erzl_oksm_tmp as ctz on (ctz.oip = sr.oip
                                                 and ctz.period = '{{params.period}}')
 where sr.period = '{{params.period}}'
;

-- '2023-07-01' -- Query OK, 145023159 rows affected (execution time: 00:04:02; total time: 00:04:02)


analyze dma_pre_oms.w_erzl_insured_fs;

