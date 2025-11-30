/*
   Заполнение вспомогательной таблицы w_nsi_v024_ds - Справочник классификационных критериев (схем лекарственной терапии)
   Версия: 1
   Дата: 23.10.2023
   Автор: Богословский О.
   Изменения:
      версия: 2.0 - 12.04.2024 - Богословский О. - переход на инкрементальное обновление
      версия: 3.0 - 24.04.2024 - Богословский О. - KMP-3050 Создать витрину для отчетной формы. Добавлено поле intro_type
*/

set search_path to dma_pre_oms, dma_calc;

truncate table w_nsi_v024_ds;

insert into w_nsi_v024_ds
(
   id,
   business_key,
   local_flg,
   region_cd,
   name,
   intro_type,
   start_dt,
   end_dt
)
select v024.id,
       v024.cd,
       case v024.local_flg
          when 1 then 'Y'
          else 'N'
       end,
       v024.region_cd,
       v024.name,
       coalesce (stp.sh_type, 'не определено для схемы') as intro_type,
       v024.start_dt,
       v024.end_dt
  from dds.nsi_v024 as v024
       left join dma_lek.plp_sh_types as stp on (v024.cd = stp.cd
                                             and v024.start_dt between stp.start_dt and stp.end_dt
                                             and v024.end_dt between stp.start_dt and stp.end_dt)
 where '{{params.cur_date_dds}}'::date between v024.start_dt and v024.end_dt
 order by v024.id;
