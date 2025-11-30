/*
   Проверка совпадения присланных кодов ОКАТО и рассчитанных по справочнику СМО
*/

insert into dma_calc.w_erzl_check_log
(
  check_period,
  check_name,
  check_result
)
select distinct '{{params.period}}',
       'DQ_check_ins_smo_okato.sql',
       'SMO = ' || t.smo ||
                   '  OKATO smo = ' || t.smo_okato ||
                   '  OKATO calc = ' || t.calc_okato
  from (
select f.smo,
       f.smo_okato,
       d.ter_cd || d.cd_1 as calc_okato
  from dma_pre_oms.w_erzl_insured_fs f
       join dma_pre_oms.w_smo_d d on (d.smo_cd = f.smo
                                  and f.day_dt between d.start_dt and d.end_dt)
 where f.smo <> '0'
   and f.period = '{{params.period}}'
 ) t
 where t.smo_okato <> t.calc_okato;

