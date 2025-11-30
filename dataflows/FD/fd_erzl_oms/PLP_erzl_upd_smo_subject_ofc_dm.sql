
update dma_oms.w_erzl_insured_dm up
   set smo_subject_ofc = up.subject
 where up.period = '{{params.period}}'::date;


-- '2023-07-01' -- Query OK, 455554 rows affected (execution time: 281 ms; total time: 281 ms)

