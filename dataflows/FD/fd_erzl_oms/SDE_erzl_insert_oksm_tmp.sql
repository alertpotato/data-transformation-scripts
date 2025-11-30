/*
   Подготовка промежуточных таблиц для информации о гражданстве и статусе работающего
   Версия: 1
   Дата: 13.12.2023
   Изменения:
*/

truncate table dma_calc.w_erzl_oksm_tmp;


insert into dma_calc.w_erzl_oksm_tmp
select distinct on (oip)
       period,
       oip,
       ins.ctzn_oksm,
       ins.add_ctzn_oksm,
       case
          when ins.ctzn_oksm = 'RUS' or  ins.add_ctzn_oksm = 'RUS' then 1
          else 0
       end rus_ctzn_oksm,
       ins.pcy_type
  from ods_erzl.oms_zl ins
 where period = '{{params.period}}'
;

-- '2023-07-01' -- Query OK, 145023136 rows affected (execution time: 00:02:13; total time: 00:02:13)

analyze dma_calc.w_erzl_oksm_tmp;


---

truncate table dma_calc.w_erzl_work_tmp;


insert into dma_calc.w_erzl_work_tmp
select distinct on (f.oip)
        f.oip,
        f.social_status
  from ods_erzl.oms_social_status f
 order by f.oip, f.period desc
;


analyze dma_calc.w_erzl_work_tmp;

