/*
   Проверка процентного изменения количества ЗЛ по регионам по отношению к предыдущему периоду
*/

insert into dma_calc.w_erzl_check_log
(
  check_period,
  check_name,
  check_result
)
select '{{params.period}}',
       'DQ_check_ins_percent_increase.sql',
       'OKATO = ' || t.okato_cd || '  old = ' || t.cnt_old::varchar ||
                     '  new = ' || t.cnt_new::varchar ||
                     '  % = ' || t.new_percent::varchar
  from (
with stat_old as
(
select f.smo_okato,
       count(1) cnt_old
  from dma_pre_oms.w_erzl_insured_fs as f
 where f.period = to_char('{{params.period}}'::date - interval '1 month', 'yyyy-mm-dd')
 group by f.smo_okato
),
stat_new as
(
select f.smo_okato,
       count(1) cnt_new
  from dma_pre_oms.w_erzl_insured_fs f
 where f.period = '{{params.period}}'
 group by f.smo_okato
)
select coalesce(n.smo_okato, o.smo_okato) as okato_cd,
       o.cnt_old,
       n.cnt_new,
       (coalesce(n.cnt_new, 0)::numeric / coalesce(o.cnt_old, n.cnt_new)::numeric) * 100 as new_percent
  from stat_new as n
       full join stat_old as o on (o.smo_okato = n.smo_okato)
) t
 where t.new_percent not between 98 and 102;

