/*
   Обновление таблицы w_inv_mcf_predict_f
   Версия: 4
   Дата: 08.12.2023
   Автор: Богословский О.
      Версия: 5.0 - 14.12.2023 - Борисенко Ю. - исправления по задаче KMP-2235
*/

set search_path to dma_pre_oms, dma_calc;

-- обновление для первого случая ПЛТ
update w_inv_mcf_predict_f as upd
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
                                         from w_inv_mcf_predict_f as mcf2
                                        where mcf2.forecast_master_person_id = mcf.forecast_master_person_id
                                          and mcf2.n013_cd = mcf.n013_cd
                                          and mcf2.dt_id < mcf.dt_id
                                      ) then 'Y'
                      else 'N'
                   end
                  ) as dd
          from w_inv_mcf_predict_f as mcf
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


analyze w_inv_mcf_predict_f;
