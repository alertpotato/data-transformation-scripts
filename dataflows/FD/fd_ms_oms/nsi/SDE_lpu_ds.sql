/*
   Заполнение вспомогательной таблицы w_lpu_ds - Измерение Справочник ЛПУ
   Версия: 1
   Дата: 01.08.2023
   Автор: Богословский О.
   Изменения:
      версия: 2.0 - 01.04.2024 - Богословский О. - переход на инкрементальное обновление
      версия: 3.0 - 16.05.2024 - Богословский О. - KMP-3306 - Изменение источников словарей МО-лечения, МО-прикрепления
      версия: 4.0 - 21.06.2024 - Богословский О. - KMP-3671 - Добавить в w_mo_d, w_lpu_d поле vedom_cd
*/

set search_path to dma_pre_oms, dma_calc;

truncate table w_lpu_ds;

insert into w_lpu_ds
(
   lpu_id,
   lpu_cd,
   ogrn,
   inn,
   kpp,
   lpu_short_name,
   lpu_full_name,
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
   tfoms_region_cd,
   tfoms_ogrn,
   tfoms_short_name,
   tfoms_full_name,
   ---
   region_cd,
   region_name,
   region_name_alt,
   ---
   okrug_cd,
   okrug_name,
   ---
   vedom_id,
   vedom_cd,
   vedom_name,
   ---
   start_dt,
   end_dt
)
with f3 as
(
   select id,
          case id
             when -1 then '-1'
             when 0 then '0'
             else mo_cd
          end as mo_cd,
          okato_id,
          coalesce(tfoms_id, -1) as tfoms_id,
          coalesce(vedpri_id, -1) as vedpri_id,
          nam_mop,
          nam_mok,
          ogrn,
          inn,
          kpp,
          start_dt,
          end_dt
     from dds.nsi_f003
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
),
f15 as
(
   select id,
          cd,
          name,
          start_dt,
          end_dt
     from dds.nsi_f015
)
select case
          when mo.id is null and f10.region_cd <> '0' then (f10.region_cd || '0000')::integer * -1
          when mo.id is null and f10.region_cd = '0' then -1000000
          else mo.id
       end as lpu_id,
       case
          when mo.mo_cd is null and f10.region_cd <> '0' then f10.region_cd || '0000'
          when mo.mo_cd is null and f10.region_cd = '0' then '000000'
          else mo.mo_cd
       end as lpu_cd,
       mo.ogrn,
       mo.inn,
       coalesce(mo.kpp, '---------') as kpp,
       coalesce(mo.nam_mok, 'Не заполнено') as lpu_short_name,
       coalesce(mo.nam_mop, 'Не заполнено') as lpu_full_name,
       --- ОКАТО
       o2.ter_cd,
       o2.cd_1,
       o2.cd_2,
       o2.cd_3,
       o2.razdel_cd,
       o2.ter_cd || o2.cd_1 || o2.cd_2 || o2.cd_3 as okato_cd,
       coalesce(o2.centrum, 'Не заполнено') as centrum,
       o2.status,
       o2.name as okato_name,
       --- ТФОМС
       f1.region_cd as tfoms_region_cd,
       f1.tf_ogrn as tfoms_ogrn,
       f1.name_tfk as tfoms_short_name,
       f1.name_tfp as tfoms_full_name,
       --- регион
       case
          when mo.tfoms_id = -1 and mo.tfoms_cd = '99' then '-99'
          else f10.region_cd
       end as region_cd,         -- Код региона/субъекта РФ (NSI_F010)
       case
          when mo.tfoms_id = -1 and mo.tfoms_cd = '99' then 'Федеральное МО'
          else f10.name
       end region_name,          -- Наименование субъекта РФ (NSI_F010)
       case
          when mo.tfoms_id = -1 and mo.tfoms_cd = '99' then 'Федеральное МО'
          else mtr.subject
       end region_name_alt,      -- Наименование субъекта РФ - Альтернативное (OKRUG_MTR)
       --- округ
       case
          when mo.tfoms_id = -1 and mo.tfoms_cd = '99' then '99'
          else f15.cd::varchar(2)
       end as okrug_cd,          -- Код федерального округа (NSI_F015)
       case
          when mo.tfoms_id = -1 and mo.tfoms_cd = '99' then 'МО федерального подчинения'
          else f15.name
       end as okrug_name,        -- Наименование федерального округа (NSI_F015)
       --- Ведомство
       f7.id as vedom_id,
       f7.b_id as vedom_cd,
       f7.name as vedom_name,
       ---
       coalesce(mo.start_dt, '2018-01-01') as start_dt,
       coalesce(mo.end_dt, '2999-01-01') as end_dt
  from dds.nsi_mo as mo             -- Реестр медицинских организаций (синтетический справочник) - Основные атрибута МО
       join dds.nsi_o002 as o2 on (mo.okato_id = o2.id)           -- ОКАТО
       join f1 on (f1.id = mo.tfoms_id)                           -- Справочник ТФОМС
       join dds.nsi_oktmo as oktmo on (mo.oktmo_id = oktmo.id)    -- ОКТМО
       join f10 on (f10.id = f1.region_id)
       join f15 on (f15.id = f10.okrug_id)
       left join w_okrug_mtr as mtr on (mtr.region::bigint = f1.region_cd::bigint)
       left join f3 on (f3.mo_cd = mo.b_id)
       left join dds.nsi_f007 as f7 on (f3.vedpri_id = f7.id)
 where '{{params.cur_date_dds}}'::date between
                                      case
                                         when mo.id is null then f10.start_dt
                                         else mo.start_dt
                                      end and
                                      case
                                         when mo.id is null then f10.end_dt
                                         else mo.end_dt
                                      end
 order by mo.id;
