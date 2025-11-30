/*
   Поток загрузки данных ФЕРЗЛ - Загрузка данных о застрахованных в буферный источник для потока
   Версия: 1
   Дата: 21.11.2023
   Автор: Богословский О.
   Изменения:
*/

truncate table erzl_csv.oms_zl_csv;


insert into erzl_csv.oms_zl_csv
(
  period,
  oip,
  enp,
  pcy_type,
  gender,
  birth_year,
  age,
  smo,
  smo_ogrn,
  smo_okato,
  pers_okato,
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
  add_ctzn_oksm,
  status,
  pcy_date_b,
  pcy_date_e
)
select to_char(period, 'yyyy-mm-dd'),
       oip,
       enp,
       pcy_type,
       gender::varchar,
       birth_year::varchar,
       age,
       smo,
       smo_ogrn,
       smo_okato,
       pers_okato,
       to_char(dudl_date_b, 'yyyy-mm-dd'),
       to_char(dudl_date_e, 'yyyy-mm-dd'),
       dudl_type,
       ctzn_oksm,
       to_char(add_dudl_date_b, 'yyyy-mm-dd'),
       to_char(add_dudl_date_e, 'yyyy-mm-dd'),
       add_dudl_type,
       to_char(birth_date, 'yyyy-mm-dd'),
       ern_f::varchar,
       to_char(cancel_date, 'yyyy-mm-dd'),
       add_ctzn_oksm,
       status::varchar,
       to_char(pcy_date_b, 'yyyy-mm-dd'),
       to_char(pcy_date_e, 'yyyy-mm-dd')
  from public.mv_insured
 where date_insert = (select max(date_insert)
                        from public.mv_insured);

-- Query OK, 99018020 rows affected (execution time: 00:09:46; total time: 00:09:46)
