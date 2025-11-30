/*
   Показатели 1 для Витрины Отчетность по Пр.137 МЗ РФ
   Версия: 1
   Дата: 17.10.2023
   Автор: Борисенко Ю.
   Изменения:
      Версия: 2 - 20.10.2023 - Богословский О.
*/

-- select localtimestamp;

set search_path to dma_oms, dma_pre_oms, dma_calc;

truncate table w_inv_137_1;


insert into w_inv_137_1
(
  sl_id,
  usl_count
)
select distinct usl.sl_id,
                1::bigint as usl_count      -- количество услуг повышающих стоимость
  from dds.usl as usl
       join w_nsi_v001_d as vid on (vid.id = usl.vid_vme_id
                                and (usl.out_dt between vid.start_dt and vid.end_dt)
                                and vid.cd in
                                             ( --перечень услуг закреплен в приказе это проблема нет в БД списка
                                             'A18.05.002',
                                             'A18.05.002.001',
                                             'A18.05.002.002',
                                             'A18.05.002.003',
                                             'A18.05.002.004',
                                             'A18.05.002.005',
                                             'A18.05.011',
                                             'A18.05.004',
                                             'A18.05.002.003',
                                             'A18.05.003',
                                             'A18.05.004.001',
                                             'A18.05.011.001',
                                             'A18.05.002.005',
                                             'A18.05.003.002',
                                             'A18.05.011.002',
                                             'A18.30.001',
                                             'A18.30.001.001',
                                             'A18.30.001.002',
                                             'A18.30.001.003',
                                             'A18.05.001.001',
                                             'A18.05.001.003',
                                             'A18.05.001.004',
                                             'A18.05.001.005',
                                             'A18.05.002.004',
                                             'A18.05.003.001',
                                             'A18.05.006.001',
                                             'A18.05.007',
                                             'A18.05.020.001',
                                             'A18.05.021.001'
                                             ))
 where usl.period_cd = (left('{{params.period_dt}}', 4) || substr('{{params.period_dt}}', 6, 2))::integer
;


analyze w_inv_137_1;
