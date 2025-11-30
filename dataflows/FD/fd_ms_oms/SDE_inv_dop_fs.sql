/*
   Заполнение stage-таблицы фактов Диспансерное наблюдение
   Версия: 3
   Дата: 02.02.2024
   Автор: Богословский О.
*/

select localtimestamp;

set search_path to {{params.scheme_list}};
