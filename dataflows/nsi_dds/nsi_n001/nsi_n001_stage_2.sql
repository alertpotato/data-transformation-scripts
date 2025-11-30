drop table if exists stage.nsi_n001;

create table stage.nsi_n001 as
select t.*, b_id cd
from (
SELECT  o2.id, o2.idd, o1.__id src_id, o1.__version src_version, coalesce(cast(o1.id_prot as numeric),-1)b_id, 
coalesce(substr(cast(o1.prot_name as text),1,300 ),'') name  
, to_date(to_char( case when "__duplicate" = true then o1.__start_date else

coalesce(lag(o1."__end_date") over(partition by  o1.ID_PrOt  order by o1."__start_date"),
  cast(COALESCE(o1.datebeg,'01.01.2000') as date)) end, 'yyyy-mm-dd'), 'yyyy-mm-dd')  start_dt

, to_date(to_char(coalesce(lead(o1."__start_date") over(partition by  o1.ID_PrOt  order by o1."__start_date"),
  case when cast(COALESCE(o1.dateend,'01.01.2999') as date)>now() then '01.01.2999' else COALESCE(o1.dateend,'01.01.2999') end), 'yyyy-mm-dd'), 'yyyy-mm-dd') end_dt
FROM ods_nsi.foms__n001__all_ext o1
left join stage.t_nsi_n001 o2 on o1."__id" = o2."__id"
where o1.ID_PrOt in (select ID_PrOt from stage.t_nsi_n001) /*and o1."__duplicate" = false*/ 
--and ((o1."__duplicate" = true and o1."__start_date" is not null) or o1."__duplicate" = false)
) t
where  t.id is not null order by idd;