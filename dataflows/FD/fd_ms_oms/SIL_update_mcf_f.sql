/*
   Обновление таблицы расчетных фактов ПЛС
   Версия: 3
   Дата: 07.12.2023
   Автор: Богословский О.
   Изменения:
      Версия: 6.0 - 14.12.2023 - Борисенко Ю. - исправления по задаче KMP-2235
      Версия: 7.0 - 22.12.2023 - Борисенко Ю. - исправления по задаче KMP-2366
*/

set search_path to dma_pre_oms, dma_calc;


update w_inv_mcf_f as upd
   set qty_mgi_norm = src.qty_mgi_norm,
       qty_mgi = src.qty_mgi
  from (
        with sm as
        (
         --- схемы ПОЛТ и диагнозы, для которых должны быть результаты МГИ
         select distinct  mm.igh_id,
                nn010.id as n010_id,
                mm.r_i_id,
                nn011.id as n011_id,
                nn021.cd as scheme,
                mkb.a as mkb_10_cd_a
           from dma_lek.mnn_mgi as mm --Проведение МГИ для назначения лекарственных препаратов
                join dds.nsi_n020 as nn020 on (nn020.cd = mm.regnum)
                join dds.nsi_n021 as nn021 on (nn021.lekp_id = nn020.id
                                           and nn021.cd like 'sh%')
                join dds.nsi_n010 as nn010 on (nn010.b_id = mm.igh_id)
                join dds.nsi_n011 as nn011 on (nn011.b_id = mm.r_i_id)
                left join lateral (
                                   select array_agg(distinct m || '%') as a
                                     from unnest(string_to_array(translate(upper(mm.mkb_10_cd), '; ', ',') , ',')) m
                                  ) as mkb on true
        ),
        dg as
        (
         select bd.master_person_id,
                bd.diag_igh_id,
                bd.diag_rslt_igh_id,
                min(sl.in_dt) as min_sl_dt,
                min(bd.diag_dt) as min_diag_dt
           from dds.b_diag as bd
                join dds.onk_sl as os on (bd.onk_sl_id = os.id)
                join dds.sl as sl on (sl.id = os.sl_id)
          where bd.rec_rslt_flg = 1
            and bd.diag_igh_id > 0
            and bd.diag_rslt_igh_id > 0
            and bd.master_person_id > 0
          group by bd.master_person_id,
                   bd.diag_igh_id,
                   bd.diag_rslt_igh_id
        )
        select tr.sl_id,
               tr.smo_region_cd,
               tr.master_person_id,
               tr.ds,
               tr.cycle_sh,
               count(distinct sm.r_i_id) as qty_mgi_norm,         -- кол-во необходимых исследований по справочнику,
               count(distinct dg.diag_rslt_igh_id) as qty_mgi,    -- проведено всего иследований c учетом справочника,
               (count(distinct sm.r_i_id) = count(distinct dg.diag_rslt_igh_id))::int as mgi_flg   -- проведено иследований в соответствии со справочником
          from dma_lek.piton_ppls_ppls_forecast_prices_pac as tr
               left join sm as sm on (sm.scheme = tr.cycle_sh
                                  and tr.ds like any(sm.mkb_10_cd_a))
               left join dg as dg on (dg.master_person_id = tr.master_person_id::bigint
                                  and dg.diag_igh_id = sm.n010_id
                                  and dg.diag_rslt_igh_id = sm.n011_id
                                  and dg.min_diag_dt <= tr.start_date)
         where tr.cycle_sh is not null
           and tr.sl_id > 0
         group by tr.sl_id,
                  tr.smo_region_cd,
                  tr.master_person_id,
                  tr.ds,
                  tr.cycle_sh
       ) as src
 where upd.sl_id = src.sl_id
;


-- обновление для первого случая ПЛТ
update w_inv_mcf_f as upd
   set first_plt_flg = src.dd
  from (
        select mcf.period,
               mcf.forecast_master_person_id,
               mcf.nosology_rubric_cd,
               mcf.n013_cd,
               mcf.sl_id,
               mcf.n020_w_id,
               max(
                   case
                      when not exists (select 1
                                         from w_inv_mcf_f as mcf2
                                        where mcf2.forecast_master_person_id = mcf.forecast_master_person_id
                                          and mcf2.n013_cd = mcf.n013_cd
                                          and mcf2.dt_id < mcf.dt_id
                                      ) then 'Y'
                      else 'N'
                   end
                  ) as dd
          from w_inv_mcf_f as mcf
         where mcf.n013_cd = 2
         group by mcf.period,
                  mcf.forecast_master_person_id,
                  mcf.nosology_rubric_cd,
                  mcf.n013_cd,
                  mcf.sl_id,
                  mcf.n020_w_id
       ) as src
 where upd.forecast_master_person_id = src.forecast_master_person_id
   and upd.nosology_rubric_cd = src.nosology_rubric_cd
   and upd.n013_cd = src.n013_cd
   and upd.sl_id = src.sl_id
   and upd.n020_w_id = src.n020_w_id
;


----------------- KMP-2366

update w_inv_mcf_f as upd
   set first_plt_flg = 'N'
 where first_plt_flg = 'X';


analyze w_inv_mcf_f;
