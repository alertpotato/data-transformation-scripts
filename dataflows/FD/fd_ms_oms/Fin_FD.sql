/*
   Завершение всего потока, перевод даты DMA на сутки вперед
   Версия: 2
   Дата: 15.02.2024
   Автор: Богословский О.
*/

-- select localtimestamp;

set search_path to dma_pre_oms;


update w_etl_param
   set param_value = to_char(param_value::date + 1, 'YYYY-MM-DD'),
       update_dttm = localtimestamp
 where param_name = 'cur_date_dma'
   and fd_name = 'fd_ms_oms';
