/*
   Поток загрузки данных ФЕРЗЛ - Загрузка данных о прикрепленных к МО в источники для потока
   Версия: 2
   Дата: 23.11.2023
   Автор: Богословский О.
   Изменения:
*/

insert into ods_erzl.oms_attach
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
select period,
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
  from ods_erzl.oms_attach_csv
 where period = '{{params.period}}';


-- Query OK, 175979676 rows affected (execution time: 00:41:43; total time: 00:41:45) -- 26.10.2023
