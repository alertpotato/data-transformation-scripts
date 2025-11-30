/*
   Финализация ETL-процесса
   Версия: 1
   Дата: 13.12.2023
   Изменения:
*/

select localtimestamp;

/*
update dma_pre_oms.w_etl_param
   set param_value = to_char(param_value::date + interval '1 month', 'YYYY-MM-DD')
 where param_name = 'period'
   and fd_name = 'fd_erzl';
*/
