/*
   Обновление таблицы фактов w_risk_person_f - Риски пациентов
   Версия: 1
   Дата: 05.02.2024
   Автор: Борисенко Ю.
   Изменения:
      версия: 2.0 - 13.05.2024 - Богословский О. - адаптация для работы в ETL-потоке
*/

set search_path to dma_pre_oms, dma_calc;

/*
-- Выполнено единоразово 14.05.2024 на ПД15 УС ОМС (ДЕВ2 и ТЕСТ2)
-- Пересчет не имеет смысла:
    -- не совпадают даты получения данных
    -- полный объем данных не работает из-за нехватки ресурсов
    -- подход будет изменен после создания таблиц фактов ФЕРЗЛ
    -- подход будет изменен после переработки справочника МО

truncate w_risk_mo_tmp;

insert into w_risk_mo_tmp
(
   master_person_id,
   mo_w_id,
   mo_id,
   mo_cd,
   area_num
)
select distinct on (per.mperson_id)
       per.mperson_id as master_person_id,
       mo.w_id as mo_w_id,
       mo.mo_id,
       mo.mo_cd,
       coalesce (att.snils_doctor,'Нет врача')
  from w_erzl_attached_fs as att
       join w_mperson_d as per on att.oip = per.oip
       join w_mo_d as mo on att.mo_code = mo.mo_cd
 where att.area_type = '1'                         -- Прикрепление к терапиии
   and substring(att.attach_status, 1, 1) = 'Д'    -- только действующие полисы
   -- and att.period = '2023-12-01'
 order by per.mperson_id,
          att.period desc;

-- Query OK, 138833199 rows affected (execution time: 00:04:09; total time: 00:04:09) -- 14.05.2024 ('2023-12-01')
-- Query OK, 154934247 rows affected (execution time: 01:11:03; total time: 01:11:03) -- 17.07.2024 полный объем

analyze w_risk_mo_tmp;

*/


update w_risk_person_f as rsk
   set mo_w_id = tmp.mo_w_id,
       mo_id = tmp.mo_id,
       mo_cd = tmp.mo_cd,
       area_num = tmp.area_num
  from w_risk_mo_tmp as tmp
 where rsk.master_person_id = tmp.master_person_id
   and rsk.mo_id = 0;


analyze w_risk_person_f;
