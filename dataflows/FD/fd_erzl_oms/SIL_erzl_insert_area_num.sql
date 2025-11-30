/*
   Подготовка промежуточной таблицы и заполнение информации о номере участка прикрепления
   Версия: 1
   Дата: 13.12.2023
   Изменения:
*/

truncate table dma_calc.w_area_tmp;


insert into dma_calc.w_area_tmp
select distinct on (t.mo_code, t.snils_doctor)
       dense_rank() over (partition by t.mo_code order by mo_code, snils_doctor) as area_num,
       t.*
  from (
         select distinct att.mo_code,
                att.snils_doctor,
                att.mo_code || '/' || att.snils_doctor as k
           from dma_pre_oms.w_erzl_attached_fs as att
          where att.snils_doctor is not null
            and att.period = '{{params.period}}'
          order by att.mo_code,
                   att.snils_doctor
       ) as t
 order by t.mo_code,
          t.snils_doctor
;

-- '2023-07-01' -- Query OK, 230324 rows affected (execution time: 43,313 sec; total time: 43,313 sec)


analyze dma_calc.w_area_tmp;


update dma_pre_oms.w_erzl_attached_fs upd
   set area_num = src.area_num
  from dma_calc.w_area_tmp src
 where upd.mo_code = src.mo_code
   and upd.snils_doctor = src.snils_doctor
   and upd.period = '{{params.period}}'
;

-- '2023-07-01' -- Query OK, 109981744 rows affected (execution time: 53,047 sec; total time: 53,047 sec)


update dma_pre_oms.w_erzl_attached_fs upd
   set area_num = 'Нет врача'
 where (upd.area_num is null
    or upd.area_num = '')
   and upd.period = '{{params.period}}'
;

-- '2023-07-01' -- Query OK, 77454779 rows affected (execution time: 32,469 sec; total time: 32,469 sec)


