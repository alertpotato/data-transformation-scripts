/*
   Заполнение вспомогательной таблицы w_mkb_scheme_lps - Справочник клинических рекомендаций
   Версия: 1
   Дата: 17.10.2023
   Автор: Богословский О.
   Изменения:
*/

set search_path to dma_pre_oms, dma_calc;

truncate table w_mkb_scheme_lp restart identity;
