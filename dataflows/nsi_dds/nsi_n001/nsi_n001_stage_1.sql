drop table if exists stage.t_nsi_n001;

create table stage.t_nsi_n001 as
select
coalesce(d.id, nextval('dds.nsi_n001_id_seq'::regclass) ) id ,d.id idd, o."__id", o.ID_PrOt ,  d.src_version, o."__version"
from ods_nsi.foms__n001__all_ext o 
left join dds.nsi_n001 d on d.b_id = o.ID_PrOt and d.src_version = o."__version"
where
(o."__duplicate" = false or d.id is not null) and
to_timestamp(to_char(o."__update_date", 'yyyy-mm-dd hh24:mi:ss.ms'), 'yyyy-mm-dd hh24:mi:ss.ms') >
to_timestamp(to_char((select nsi_max_timestamp from meta.nsi_last_update_date where nsi_table_name = 'nsi_n001'), 'yyyy-mm-dd hh24:mi:ss.ms'), 'yyyy-mm-dd hh24:mi:ss.ms');
