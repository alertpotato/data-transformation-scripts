/*
   Этап 4 - Питон расчет прогноза - потребления ЛС в мг - Подготовка к расчету (ч.1)
   Версия: 0.1
   Дата: 14.10.2023
   Автор: Борисенко Ю
   Изменения:
      версия: 1 - 15.11.2023 - Богословский О. - полный рефакторинг для DAG
      версия: 2 - 21.11.2023 - Богословский О. - замена "union all" на "union"
      версия: 3 - 29.11.2023 - Устинов К.
      версия: 4 - 20.12.2023 - Борисенко Ю. - KMP-2310 1. строка 20-34 - ограничения на 4 таблицы, удаление даанных вне прогнозного периода
                                              следует исключить шаг 03_02_plp_delete_out_period.sql
      версия: 5 - 26.06.2024 - Борисенко Ю. - KMP-3739 - Изменить шаги потока fd_plp_oms
*/

set search_path to dma_lek;


-- '2024-12-31' - дата окончания прогнозируемого периода. Константа

-- 1 - Пациенты ХТ (факт)
delete from piton_ppls_df
 where out_dt_max > '2024-12-31'::date;

-- 2 - Пациенты, продолжающие ХТ
delete from piton_ppls_future_df
 where out_dt_max > '2024-12-31'::date;

-- 3 - Пациенты, продолжающие ХТ, переход
delete from piton_ppls_future_df_transition_final
 where future_start_date_second_sheme > '2024-12-31'::date;

-- 4 - Пациенты ХТ (прогноз)
delete from piton_ppls_new_patient_shema_first
 where future_start_date_first_sheme > '2024-12-31'::date;

-- 5 - Пациенты ХТ (прогноз), переход
delete from piton_ppls_newbie_df_transition_final
 where future_start_date_second_sheme is null
    or future_start_date_second_sheme > '2024-12-31'::date;


analyze piton_ppls_df;

analyze piton_ppls_future_df;

analyze piton_ppls_future_df_transition_final;

analyze piton_ppls_new_patient_shema_first;

analyze piton_ppls_newbie_df_transition_final;
