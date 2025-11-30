/*
   Поток загрузки данных ФЕРЗЛ - Загрузка данных о социальном статусе в источники для потока
   Версия: 1
   Дата: 18.06.2024
   Автор: Богословский О.
   Изменения:
*/

select localtimestamp;

/*
insert into ods_erzl.oms_social_status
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
select period,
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
  from ods_erzl.oms_social_status_csv
 where period = '{{params.period}}';

*/
