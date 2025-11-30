/*
   Поток загрузки данных ФЕРЗЛ - Загрузка данных о прикрепленных к МО в буферный источник для потока
   Версия: 1
   Дата: 21.11.2023
   Автор: Богословский О.
   Изменения:
*/

truncate table erzl_csv.oms_attach_csv;


insert into erzl_csv.oms_attach_csv
(
  period,
  attach_id,
  oip,
  smo,
  smo_okato,
  gender,
  age,
  mo_code,
  mo_id,
  mo_okato,
  mo_f_id,
  attach_type,
  area_type,
  attach_method,
  date_attach_b,
  date_attach_e,
  doctor_id,
  snils_doctor,
  doctor_since,
  attach_status,
  birth_date,
  birth_year,
  enp
)
select to_char(period, 'yyyy-mm-dd'),
       attach_id,
       oip,
       smo,
       smo_okato,
       gender::varchar,
       age,
       mo_code,
       mo_id,
       mo_okato,
       mo_f_id,
       attach_type,
       area_type,
       attach_method::varchar,
       to_char(date_attach_b, 'yyyy-mm-dd'),
       to_char(date_attach_e, 'yyyy-mm-dd'),
       doctor_id,
       snils_doctor,
       to_char(doctor_since, 'yyyy-mm-dd'),
       attach_status,
       to_char(birth_date, 'yyyy-mm-dd'),
       birth_year,
       enp
  from public.mv_attached
 where date_insert = (select max(date_insert)
                       from public.mv_attached);

-- Query OK, 176580585 rows affected (execution time: 00:27:01; total time: 00:27:01)
