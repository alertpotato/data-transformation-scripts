/*
   Поток загрузки данных ФЕРЗЛ - Очистка источников ФЕРЗЛ после переноса данных в буферные источники для потока
   Версия: 1
   Дата: 21.11.2023
   Автор: Богословский О.
   Изменения:
      версия: 2.0 - 17.06.2024 - Богословский О. - добавлена очистка таблицы public.mv_social_fns
*/

select localtimestamp;

/*
truncate table public.mv_attached;

truncate table public.mv_insured;

truncate table public.mv_social_fns;
*/
