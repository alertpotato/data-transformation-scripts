/*
   Поток загрузки данных ФЕРЗЛ - Загрузка данных о застрахованных в источники для потока
   Версия: 2
   Дата: 23.11.2023
   Автор: Богословский О.
   Изменения:
*/

insert into ods_erzl.oms_zl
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
select period,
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
  from ods_erzl.oms_zl_csv
 where period = '{{params.period}}';


-- Query OK, 145639017 rows affected (execution time: 00:30:29; total time: 00:30:29) -- 26.10.2023
