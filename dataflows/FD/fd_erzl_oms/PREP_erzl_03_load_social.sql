/*
   Поток загрузки данных ФЕРЗЛ - Загрузка данных о социальном статусе в буферный источник для потока
   Версия: 1
   Дата: 17.06.2024
   Автор: Богословский О.
   Изменения:
*/

select localtimestamp;

/*
truncate table erzl_csv.oms_social_status;


insert into erzl_csv.oms_social_status
(
   period,
   oip,
   enp,
   pcy_type,
   gender,
   social_status,
   age,
   smo,
   smo_ogrn,
   smo_okato,
   okato_zl,
   dudl_date_b,
   dudl_date_e,
   dudl_type,
   ctzn_oksm,
   add_dudl_date_b,
   add_dudl_date_e,
   add_dudl_type,
   birth_date,
   ern_f,
   cancel_date,
   category_zl,
   status,
   region_fns
)
select to_char(period, 'yyyy-mm-dd'),
       oip,
       enp,
       pcy_type,
       gender::varchar,
       social_status::varchar,
       age,
       smo,
       smo_ogrn,
       smo_okato,
       okato_zl,
       to_char(dudl_date_b, 'yyyy-mm-dd'),
       to_char(dudl_date_e, 'yyyy-mm-dd'),
       dudl_type,
       ctzn_oksm,
       to_char(add_dudl_date_b, 'yyyy-mm-dd'),
       to_char(add_dudl_date_e, 'yyyy-mm-dd'),
       add_dudl_type,
       to_char(birth_date, 'yyyy-mm-dd'),
       ern_f,
       to_char(cancel_date, 'yyyy-mm-dd'),
       category_zl::varchar,
       status::varchar,
       region_fns
  from public.mv_social_fns
 where date_insert = (select max(date_insert)
                        from public.mv_social_fns);

*/
