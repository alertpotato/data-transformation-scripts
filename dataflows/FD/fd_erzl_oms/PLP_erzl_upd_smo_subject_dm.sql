
update dma_oms.w_erzl_insured_dm up
   set subject = mtr.subject
  from dma_calc.w_okrug_mtr as mtr
 where substring(up.okato_id, 1, 5) = (mtr.tf_okato)::text
   and up.period = '{{params.period}}'::date;


-- '2023-07-01' -- Query OK, 423036 rows affected (execution time: 281 ms; total time: 281 ms)

