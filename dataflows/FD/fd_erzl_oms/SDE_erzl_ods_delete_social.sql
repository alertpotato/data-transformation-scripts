/*
   Поток загрузки данных ФЕРЗЛ - Очистка старых данных о социальном статусе в ODS
   Версия: 1
   Дата: 18.06.2024
   Автор: Богословский О.
   Изменения:
*/

select localtimestamp;

/*
delete from ods_erzl.oms_social_status as s
 where s.period = (select v.period
                     from ods_erzl.oms_social_status_csv as v
                    limit 1)
   and s.period = '{{params.period}}';

*/
