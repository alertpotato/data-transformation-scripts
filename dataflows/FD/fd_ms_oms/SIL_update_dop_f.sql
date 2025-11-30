/*
   Обновление таблицы фактов Диспансерное наблюдение
   Версия: 1
   Дата: 18.10.2023
   Автор: Богословский О.
   Изменение:
      версия: 2.0 - 19.01.2024 - Борисенко Ю. - KMP-2518 вставить периоды от дат -> 01.06.2023 -> 01.11.2023
      версия: 3.0 - 26.02.2024 - Богословский О. - отмена задачи KMP-2518
*/

set search_path to dma_pre_oms, dma_calc;


update w_inv_dop_f as upd
   set comorbid = 1
 where upd.day_dt = '2023-01-01'::date
   and upd.master_person_id in (
                                select v.master_person_id
                                  from (
                                        select distinct f.master_person_id,
                                               f.group_rh_cd
                                          from w_inv_dop_f as f
                                         where f.day_dt = upd.day_dt
                                       ) v
                                 group by v.master_person_id
                                having count(v.group_rh_cd) > 1
                               );


analyze w_inv_dop_f;
