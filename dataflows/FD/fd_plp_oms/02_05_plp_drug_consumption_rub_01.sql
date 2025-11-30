/*
   Этап 5, шаг 1 - Питон расчет прогноза - потребления ЛС в рублях
   Версия: 0.1
   Дата: 25.10.2023
   Автор: Борисенко Ю
   Изменения:
      версия: 3 - 17.11.2023 - Богословский О. - полный рефакторинг для DAG
      версия: 5 - 19.11.2023 - Богословский О. - разделение этапа на части
      версия: 6 - 29.11.2023 - Устинов К. - полное изменение логики
*/

set search_path to dma_lek;

truncate table plp_dz_comb;


-- Шаг 1.
with lf_norm_name2route_adm (a_lf_norm_name, route_adm) as
(
    values
     {% raw %}('{ТАБЛЕТКИ%,КАПСУЛЫ,КАПСУЛЫ МЯГКИЕ,%ДЛЯ ПРИЕМА ВНУТРЬ%}'::text[], 'внутрь'::text),
     ('{%ИНЪЕКЦИЙ%,%ИНФУЗИЙ%,%ВНУТРИСОСУДИСТОГО%,%ВНУТРИВЕННОГО%}', 'в/в'),
     ('{%ИНЪЕКЦИЙ%,%ВНУТРИМЫШЕЧНОГО%}', 'в/м'),
     ('{%ПОДКОЖНОГО%,ИМПЛАНТАТ}', 'п/к'),
     ('{%ИНЪЕКЦИЙ%,%ВНУТРИПУЗЫРНОГО%}', 'внутрипузырный'),
     ('{%ИНФУЗИЙ%}', 'интраперитонеальный'){% endraw %}
),
regnum_dozes as
(
   select distinct regnum,
                   route_adm,
                   dose_all_mlg
     from piton_ppls_ppls_forecast
),
prs as
(
   select id,
          klp_id,
          reg_dt,
          coalesce(reg_end_dt, '2999-01-01'::date) as reg_end_dt,
          owner_country_name,
          owner_name,
          manufacturer_country_name,
          manufacturer_name,
          mnn,
          regnum,
          trade_name,
          lf_norm_name,
          smnn_id,
          dosage_norm_name,
          dosage_dosage_num,
          dosage_unit_name,
          dosage_user_name,
          mass_volume_num,
          mass_volume_name,
          consumer_total,
          pack_1_name,
          pack_1_num,
          pack_2_name,
          pack_2_num,
          price_nds,
          price_one_dose,
          price_1ed,
          price_1ed_name,
          mnn_in_unit,
          mnn_in_pack,
          price_1ed_min,
          price_1ed_median,
          price_1ed_max,
          price_value,
          price_reg_dt,
          lead(price_reg_dt::date - 1, 1, '2999-01-01'::date) over item as price_end_dt
     from esklp_prices
          window item as (partition by reg_dt,
                                       coalesce(reg_end_dt, '2999-01-01'::date),
                                       owner_country_name,
                                       owner_name,
                                       manufacturer_country_name,
                                       manufacturer_name,
                                       regnum,
                                       trade_name,
                                       lf_norm_name,
                                       smnn_id,
                                       dosage_norm_name,
                                       mass_volume_num,
                                       mass_volume_name,
                                       consumer_total,
                                       pack_1_name,
                                       pack_1_num,
                                       pack_2_name,
                                       pack_2_num
                              order by price_reg_dt, id)
),
-- собрать все даты для каджого regnum
regnum_dates as
(
   select distinct prs.regnum,
                   prs.price_reg_dt as start_dt
     from prs
    union
   select distinct prs.regnum,
                   least(prs.reg_end_dt, prs.price_end_dt) + 1 as start_dt
     from prs
    where prs.price_end_dt < '2999-01-01'::date),
-- преобразовать последовательность дат в периоды
regnum_periods as
(
   select rd.regnum,
          rd.start_dt,
          lead(rd.start_dt - 1, 1, '2999-01-01'::date) over (partition by rd.regnum order by rd.start_dt) as end_dt
     from regnum_dates as rd
),
    -- в каждом периоде для регнум добавить производителя и его средневзвешенную стоимость единицы МНН
    -- для иносторанных производителей множитель 1000 + пути введения
manufacturers_ranked as
(
   select rp.regnum,
          lnn2ra.route_adm,
          rp.start_dt,
          rp.end_dt,
          prs.mnn,
          prs.manufacturer_country_name,
          prs.manufacturer_name,
          prs.owner_country_name,
          round(sum(prs.price_nds) / sum(prs.mnn_in_pack), 3)::decimal(17, 3) as w_avg_price,
          min(prs.mnn_in_unit) as min_mnn_in_unit,
          rank() over (partition by rp.regnum, lnn2ra.route_adm, rp.start_dt
                       order by round(
                                      case
                                         when (prs.manufacturer_country_name = 'РОССИЯ' and prs.owner_country_name = 'РОССИЯ')
                                            then 1.00 -- полностью российские как есть
                                         else 1000.00 -- для иностранных производителей или владельцев искусственно увеличиваем стоимость
                                      end * sum(prs.price_nds) / sum(prs.mnn_in_pack), 3)::decimal(17, 3) asc,
                                prs.manufacturer_name) as rn
     from regnum_periods as rp
          inner join prs on (prs.regnum = rp.regnum
                         and (prs.price_reg_dt, least(prs.reg_end_dt, prs.price_end_dt)) overlaps (rp.start_dt, rp.end_dt))
          inner join lf_norm_name2route_adm as lnn2ra on prs.lf_norm_name like any(lnn2ra.a_lf_norm_name)
    where ('2019-01-01'::date, '2999-01-01'::date) overlaps (rp.start_dt, rp.end_dt)
      and coalesce(prs.price_nds, 0.00) > 0.00
      and coalesce(prs.mnn_in_pack, 0.0) > 0.0
    group by rp.regnum,
             lnn2ra.route_adm,
             rp.start_dt,
             rp.end_dt,
             prs.mnn,
             prs.manufacturer_country_name,
             prs.manufacturer_name,
             prs.owner_country_name
),
pre_comb_for_doze_all_mg as
(
   select fcs.regnum,
          fcs.route_adm,
          fcs.dose_all_mlg,
          mrnk.start_dt,
          mrnk.end_dt,
          rank() over w_pack2 as p2_rn, -- ранжируем для определения максимального значение среди pack_2_num
          row_number() over w_pack1 as p1_rn, -- При прочих равных, и одинаковом значении pack_2_num, выбирается наибольшее значение pack_1_num
          round(min(mnn_in_unit) over w_mnn / mnn_in_unit, 2) as mnn_unit_ratio, -- отношение текущего значения к минимальному.
          count(distinct mnn_in_unit) over w_mnn as num_mnn_units, -- число номиналов в наборе. если 1, то подбор не требуется
          (mnn_in_unit = max(mnn_in_unit) over w_mnn) as is_max_mnn_in_unit, -- флаг, строка соответствует максиальному значению
          prs.id,
          prs.klp_id,
          prs.reg_dt,
          prs.reg_end_dt,
          prs.owner_country_name,
          prs.owner_name,
          prs.manufacturer_country_name,
          prs.manufacturer_name,
          prs.mnn,
          prs.trade_name,
          prs.lf_norm_name,
          prs.smnn_id,
          prs.dosage_norm_name,
          prs.dosage_dosage_num,
          prs.dosage_unit_name,
          prs.dosage_user_name,
          prs.mass_volume_num,
          prs.mass_volume_name,
          prs.consumer_total,
          prs.pack_1_name,
          prs.pack_1_num,
          prs.pack_2_name,
          prs.pack_2_num,
          prs.price_nds,
          prs.price_one_dose,
          prs.price_1ed,
          prs.price_1ed_name,
          prs.mnn_in_unit,
          prs.mnn_in_pack,
          prs.price_1ed_min,
          prs.price_1ed_median,
          prs.price_1ed_max,
          prs.price_value,
          prs.price_reg_dt,
          prs.price_end_dt
     from regnum_dozes as fcs
          join prs as prs on (prs.regnum = fcs.regnum
                          and case
                                 when fcs.route_adm = 'внутрь' then prs.lf_norm_name like any {% raw %}('{ТАБЛЕТКИ%,КАПСУЛЫ,КАПСУЛЫ МЯГКИЕ,%ДЛЯ ПРИЕМА ВНУТРЬ%}'){% endraw %}
                                 when fcs.route_adm = 'в/в' then prs.lf_norm_name like any {% raw %}('{%ИНЪЕКЦИЙ%,%ИНФУЗИЙ%,%ВНУТРИСОСУДИСТОГО%,%ВНУТРИВЕННОГО%}'){% endraw %}
                                 when fcs.route_adm = 'в/м' then prs.lf_norm_name like any {% raw %}('{%ИНЪЕКЦИЙ%,%ВНУТРИМЫШЕЧНОГО%}'){% endraw %}
                                 when fcs.route_adm = 'п/к' then prs.lf_norm_name like any {% raw %}('{%ПОДКОЖНОГО%,ИМПЛАНТАТ}'){% endraw %}
                                 when fcs.route_adm = 'внутрипузырный' then prs.lf_norm_name like any {% raw %}('{%ИНЪЕКЦИЙ%,%ВНУТРИПУЗЫРНОГО%}'){% endraw %}
                                 when fcs.route_adm = 'интраперитонеальный' then prs.lf_norm_name like {% raw %}'%ИНФУЗИЙ%'{% endraw %}
                              end
                             )
          join manufacturers_ranked as mrnk on (mrnk.regnum = fcs.regnum
                                            and mrnk.route_adm = fcs.route_adm
                                            and mrnk.manufacturer_name = prs.manufacturer_name
                                            and mrnk.rn = 1
                                            and (mrnk.start_dt, mrnk.end_dt) overlaps (prs.price_reg_dt::date, least(prs.reg_end_dt::date, prs.price_end_dt::date)))
    where prs.mnn_in_unit is not null
      and prs.mnn_in_unit > 0
      and (fcs.dose_all_mlg * 1.05 >= prs.mnn_in_unit or prs.mnn_in_unit = mrnk.min_mnn_in_unit)
   window w_pack2 as (partition by fcs.regnum, fcs.route_adm, fcs.dose_all_mlg, mrnk.start_dt, prs.manufacturer_name, prs.mnn_in_unit
                      order by prs.pack_2_num desc),
          w_pack1 as (partition by fcs.regnum, fcs.route_adm, fcs.dose_all_mlg, mrnk.start_dt, prs.manufacturer_name, prs.mnn_in_unit, prs.pack_2_num
                      order by pack_1_num desc, price_reg_dt desc, id),
          w_mnn as (partition by fcs.regnum, fcs.route_adm, fcs.dose_all_mlg, mrnk.start_dt, prs.manufacturer_name)
    order by fcs.regnum,
             mrnk.start_dt,
             dose_all_mlg desc,
             mnn_in_unit desc,
             p2_rn,
             p1_rn
)
insert into plp_dz_comb
(
    regnum,
    route_adm,
    dose_all_mlg,
    mnn_in_unit,
    mnn_unit_ratio,
    num_mnn_units,
    is_max_mnn_in_unit,
    mnn_unit4doze,
    rmnd,
    rmnd_part,
    mnn_unit4doze_cor,
    rmnd_cor,
    start_dt,
    end_dt,
    id,
    reg_dt,
    reg_end_dt,
    manufacturer_country_name,
    manufacturer_name,
    mnn,
    smnn_id,
    pack_1_num,
    pack_2_num,
    price_nds,
    price_one_dose,
    price_1ed,
    price_1ed_name,
    mnn_in_pack,
    price_1ed_min,
    price_1ed_median,
    price_1ed_max,
    price_value,
    price_reg_dt,
    price_end_dt,
    uid,
    lf_norm_name,
    dosage_dosage_num,
    dosage_unit_name
)
select regnum,
       route_adm,
       dose_all_mlg,
       mnn_in_unit,
       mnn_unit_ratio,
       num_mnn_units,
       is_max_mnn_in_unit,
       div(dose_all_mlg::numeric, mnn_in_unit)::int                  as mnn_unit4doze,
       (dose_all_mlg::numeric % mnn_in_unit)                         as rmnd,
       round((dose_all_mlg::numeric % mnn_in_unit) / mnn_in_unit, 3) as rmnd_part,
       case
          when num_mnn_units = 1 then case
                                         when round((dose_all_mlg::numeric % mnn_in_unit) / mnn_in_unit, 3) <= 0.05 then
                                              greatest(1, div(dose_all_mlg::numeric, mnn_in_unit)::int) -- если меньше 5% от упаковки, то все равно 1 взять
                                         else 1 + div(dose_all_mlg::numeric, mnn_in_unit)::int
                                      end
          else case -- лишние операции, но пока для единообразия
                  when is_max_mnn_in_unit and round((dose_all_mlg::numeric % mnn_in_unit) / mnn_in_unit, 3) <= least(0.05, mnn_unit_ratio / 2.0) then
                       div(dose_all_mlg::numeric, mnn_in_unit)::int
                  when is_max_mnn_in_unit and round((dose_all_mlg::numeric % mnn_in_unit) / mnn_in_unit, 3) >= 1.0 - greatest(0.05, mnn_unit_ratio / 2.0) then
                       1 + div(dose_all_mlg::numeric, mnn_in_unit)::int
                  when is_max_mnn_in_unit then
                       div(dose_all_mlg::numeric, mnn_in_unit)::int
                  else 0
               end
          end as mnn_unit4doze_cor, -- скорректировать число упаковок
       case
          when num_mnn_units = 1 then 0 -- так или иначе для распределения остатка не будет
          else case
                  when is_max_mnn_in_unit and round((dose_all_mlg::numeric % mnn_in_unit) / mnn_in_unit, 3) <= least(0.05, mnn_unit_ratio / 2.0) then 0.0
                  when is_max_mnn_in_unit and round((dose_all_mlg::numeric % mnn_in_unit) / mnn_in_unit, 3) >= 1.0 - greatest(0.05, mnn_unit_ratio / 2.0) then 0.0
                  when is_max_mnn_in_unit then (dose_all_mlg::numeric % mnn_in_unit)
                  else 0.0
               end
       end as rmnd_cor,          -- скорректировать остаток
       start_dt,
       end_dt,
       id,
       reg_dt,
       reg_end_dt,
       manufacturer_country_name,
       manufacturer_name,
       mnn,
       smnn_id,
       pack_1_num,
       pack_2_num,
       price_nds,
       price_one_dose,
       price_1ed,
       price_1ed_name,
       mnn_in_pack,
       price_1ed_min,
       price_1ed_median,
       price_1ed_max,
       price_value,
       price_reg_dt,
       price_end_dt,
       public.gen_random_uuid() as uid,
       lf_norm_name,
       dosage_dosage_num,
       dosage_unit_name
  from pre_comb_for_doze_all_mg
  where p2_rn = 1
    and p1_rn = 1 -- отбор по критерию pack_2_num и pack_1_num
;


analyze plp_dz_comb;
