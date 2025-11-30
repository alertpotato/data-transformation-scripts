/*
   Обновление таблицы фактов Оказание медицинской помощи
   Версия: 2
   Дата: 19.10.2023
   Автор: Богословский О.
   Изменения:
      версия: 3.0 - 05.07.2024 - Богословский О. - KMP-3757 - Проверка и добавление амбулаторного типа приёма в витрину онко_случаев
*/

set search_path to dma_pre_oms, dma_calc;


update w_inv_mcare_f as xx
   set n013_w_id = coalesce(n13.n013_w_id, 2),
       n013_id = coalesce(n13.n013_id, 0),
       n013_cd = coalesce(n13.n013_business_key, -2),
       mcare_name = coalesce(n13.n013_name, 'Не заполнено')
  from w_inv_mcare_n013 as n13
 where n13.sl_id = xx.sl_id;


analyze w_inv_mcare_f;
