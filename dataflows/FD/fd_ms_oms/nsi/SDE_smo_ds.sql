/*
   Заполнение вспомогательной таблицы w_smo_ds - Справочник СМО
   Версия: 1
   Дата: 01.08.2023
   Автор: Богословский О.
   Изменения:
      версия: 2.0 - 25.03.2024 - Богословский О. - переход на инкрементальное обновление
*/

set search_path to dma_pre_oms, dma_calc;

truncate table w_smo_ds;

insert into w_smo_ds
(
   smo_id,
   smo_cd,
   ogrn,
   inn,
   kpp,
   smo_short_name,
   smo_full_name,
   ---
   ter_cd,
   cd_1,
   cd_2,
   cd_3,
   razdel_cd,
   okato_cd,
   centrum,
   status,
   okato_name,
   ---
   tfoms_ogrn,
   tfoms_short_name,
   tfoms_full_name,
   tfoms_region_cd,
   ---
   region_cd,
   region_name,
   region_name_alt,
   ---
   okrug_cd,
   okrug_name,
   head_org_id,
   head_org_name,
   ---
   start_dt,
   end_dt
)
with f2 as
(
   select id,
          case id
             when -1 then '-1'
             when 0 then '0'
             else smo_cd
          end as smo_cd,
          okato_id,
          tfoms_id,
          nam_smop,
          nam_smok,
          ogrn,
          inn,
          kpp,
          start_dt,
          end_dt
     from dds.nsi_f002
),
f1 as
(
   select id,
          case id
             when -1 then '-1'
             when 0 then '0'
             else region_cd
          end as region_cd,
          region_id,
          tf_ogrn,
          name_tfk,
          name_tfp,
          start_dt,
          end_dt
     from dds.nsi_f001
),
f10 as
(
   select id,
          case id
             when -1 then '-1'
             when 0 then '0'
             else region_cd
          end as region_cd,
          coalesce(okato_id, -1),
          okrug_id,
          name,
          start_dt,
          end_dt
     from dds.nsi_f010
)
select case
          when (f2.id is null and f10.region_cd <> '0') then (f10.region_cd || '000')::integer * -1
          when (f2.id is null and f10.region_cd = '0') then -100000
          else f2.id
       end as smo_id,
       case
          when (f2.smo_cd is null and f10.region_cd <> '0') then f10.region_cd || '000'
          when (f2.smo_cd is null and f10.region_cd = '0') then '00000'
          else f2.smo_cd
       end as smo_cd,
       f2.ogrn,
       f2.inn,
       f2.kpp,
       coalesce(f2.nam_smok, 'Не заполнено') as smo_short_name,
       f2.nam_smop as smo_full_name,
       --- ОКАТО
       o2.ter_cd,
       o2.cd_1,
       o2.cd_2,
       o2.cd_3,
       o2.razdel_cd,
       (o2.ter_cd || o2.cd_1 || o2.cd_2 || o2.cd_3) as okato_cd,
       coalesce(o2.centrum, 'Не заполнено') as centrum,
       o2.status,
       o2.name as okato_name,
       --- ТФОМС
       f1.tf_ogrn as tfoms_ogrn,
       f1.name_tfk as tfoms_short_name,
       f1.name_tfp as tfoms_full_name,
       f1.region_cd as tfoms_region_cd,
       ---
       f10.region_cd as region_cd,
       f10.name as region_name,
       ---
       mtr.subject as region_name_alt,
       ---
       f15.cd::varchar(2) as okrug_cd,
       f15.name as okrug_name,
       coalesce(spr.parent_id, 0) as parent_id,
       coalesce(spr.parent_name, 'Не заполнено') as parent_name,
      --- Служебные
       case
          when f2.id is null then f10.start_dt
          else f2.start_dt
       end as start_dt,
       case
          when f2.id is null then f10.end_dt
          else f2.end_dt
       end as end_dt
  from f2
       join dds.nsi_o002 as o2 on (f2.okato_id = o2.id)
       join f1 on (f1.id = f2.tfoms_id)
       right join f10 on (f10.id = f1.region_id)
       join dds.nsi_f015 as f15 on (f15.id = f10.okrug_id)
       left join w_okrug_mtr as mtr on (mtr.region = f1.region_cd::bigint)
       left join w_spr_smo as spr on (spr.smo_id = f2.id)
 where '{{params.cur_date_dds}}'::date between
                                      case
                                         when f2.id is null then f10.start_dt
                                         else f2.start_dt
                                      end and
                                      case
                                         when f2.id is null then f10.end_dt
                                         else f2.end_dt
                                      end
order by f2.id;
