/*
   Витрина Отчетность по Пр.137 МЗ РФ
   Версия: 1
   Дата: 17.10.2023
   Автор: Борисенко Ю.
   Изменения:
      Версия: 2 - 20.10.2023 - Богословский О.
*/

-- select localtimestamp;

set search_path to dma_oms, dma_pre_oms, dma_calc;

--- Пока полный пересчеи
truncate table w_inv_mcare_137_dm;


insert into w_inv_mcare_137_dm
(
  region_cd,
  sch_year,
  sch_month,
  sl_out_year,
  sl_out_month,
  usl_ok_id,
  mkb_cd,
  mkb_name,
  mkb_class_num,
  mkb_class,
  sl_cnt_p,
  cnt_pdf,
  sump_all,
  cnt_n,
  sump_n,
  cnt_y,
  sump_y
)
select case
          when length(smo.region_cd) < 1 then '0'
          else smo.region_cd
       end as region_cd,
       mc.sch_year,                                                     -- Отчетный год
       mc.sch_month,                                                    -- Отчетный месяц
       extract(year from mc.sl_out_dt )::integer as sl_out_year,        -- Год оказания услуги
       extract(month from sl_out_dt )::integer as sl_out_month,         -- Месяц оказания услуги
       mc.usl_ok_id,                                                    -- Условие оказания МП 1-Стационарно, 2-В дневном стационаре
       substring(m10.cd, 1, 3) as mkb_cd,                               -- Диагноз, код МКБ (до 3-х знаков)
       coalesce(m10.name, 'Не определено') as mkb_name,                 -- Диагноз основной --название диагноза берем из врторого уровня иначе name_class надо расширять
       coalesce(m10.parent_lvl_1_cd, 'Не определено') as mkb_class_num,
       coalesce(m10.parent_lvl_1_name, 'Не определено') as mkb_class,
       --агрегаты
       coalesce(count(distinct mc.sl_id) filter (where mc.usl_ok_id = 1 and mc.oplata_cd = 1 and mc.cost_add_fl = 0) +
                count(distinct mc.sl_id) filter (where mc.usl_ok_id = 2 and mc.oplata_cd = 1), 0) as sl_cnt_p,       -- количество случаев, принятых к оплате
       coalesce(count(distinct mc.sl_id) filter (where mc.oplata_cd = 1 and mc.sum_m = 0 ), 0) as cnt_pdf,           -- количество случаев, принятых к оплате за счет подушевого норматива финансирования
       coalesce(sum(coalesce(mc.sum_m, 0)) filter (where mc.oplata_cd = 1), 0) as sump_all,                          -- объем финансирования --объем финансирования (сумма, принятая к оплате плательщиком), без диализа + объем финансирования (сумма, принятая к оплате плательщиком), с диализом
       coalesce(count(distinct mc.sl_id) filter (where mc.cost_add_fl = 0 and mc.oplata_cd = 1), 0) as cnt_n,        -- количество случаев, принятых к оплате (без диализа)
       coalesce(sum(coalesce(mc.sum_m, 0)) filter (where mc.cost_add_fl = 0 and mc.oplata_cd = 1), 0) as sump_n,     -- объем финансирования (сумма, принятая к оплате плательщиком), без диализа
       coalesce(count(distinct mc.sl_id) filter (where mc.cost_add_fl = 1 and mc.oplata_cd = 1), 0) as cnt_y,        -- количество случаев, принятых к оплате (с диализом)
       coalesce(sum(coalesce(mc.sum_m, 0)) filter (where mc.cost_add_fl = 1 and mc.oplata_cd = 1), 0) as sump_y      -- сумма, принятая к оплате плательщиком (с диализом)
  from w_inv_137_2 as mc
       join w_nsi_mkb10_d as m10 on (m10.id = mc.ds_id)
       join w_smo_d as smo on (smo.smo_id = mc.smo_id)
       join w_nsi_v006_d as v006 on (mc.usl_ok_id = v006.id)
 where ds_v_cd = 1                                                                                             -- 1-Диагноз основной
   and usl_ok_id in (1, 2)                                                                                     -- 1-Стационарно, 2-В дневном стационаре
 group by
       case
          when length(smo.region_cd) < 1 then '0'
          else smo.region_cd
       end,
       mc.sch_year,
       mc.sch_month,
       extract(year from mc.sl_out_dt )::integer,
       extract(month from sl_out_dt )::integer,
       mc.usl_ok_id,
       substring(m10.cd, 1, 3),
       coalesce(m10.name, 'Не определено'),
       coalesce(m10.parent_lvl_1_cd, 'Не определено'),
       coalesce(m10.parent_lvl_1_name, 'Не определено');


analyze w_inv_mcare_137_dm;
