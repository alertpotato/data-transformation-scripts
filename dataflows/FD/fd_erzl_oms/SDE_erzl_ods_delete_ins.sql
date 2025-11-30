/*
   Поток загрузки данных ФЕРЗЛ - Очистка старых данных о застрахованных в ODS
   Версия: 2
   Дата: 23.11.2023
   Автор: Богословский О.
   Изменения:
*/

delete from ods_erzl.oms_zl as z
 where z.period = (select v.period
                     from ods_erzl.oms_zl_csv as v
                    limit 1)
   and z.period = '{{params.period}}';
