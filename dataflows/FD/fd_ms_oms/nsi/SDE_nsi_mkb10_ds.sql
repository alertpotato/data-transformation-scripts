/*
   Заполнение вспомогательной таблицы w_nsi_mkb10_ds - Измерение Справочник МКБ10
   Версия: 1
   Дата: 01.08.2023
   Автор: Богословский О.
   Изменения:
      версия: 2.0 - 25.03.2024 - Богословский О. - переход на инкрементальное обновление
*/

set search_path to dma_pre_oms, dma_calc;

truncate table w_nsi_mkb10_ds;

insert into w_nsi_mkb10_ds
(
   id,
   business_key,
   cd,
   name,
   nosology_rubric_cd,
   nosology_short_name,
   group_rh_id,
   group_rh,
   group_rh_name,
   hierarchy_lvl,
   ---
   parent_lvl_1_id,
   parent_lvl_1_cd,
   parent_lvl_1_name,
   parent_lvl_2_id,
   parent_lvl_2_cd,
   parent_lvl_2_name,
   parent_lvl_3_id,
   parent_lvl_3_cd,
   parent_lvl_3_name,
   parent_lvl_4_id,
   parent_lvl_4_cd,
   parent_lvl_4_name,
   parent_lvl_5_id,
   parent_lvl_5_cd,
   parent_lvl_5_name,
   ---
   start_dt,
   end_dt
)
select distinct on (vv.id)
       vv.id,
       vv.b_id as business_key,
       vv.cd,
       vv.name,
       coalesce(ws.rubric_cd, '0') as nosology_rubric_cd,
       coalesce(ws.short_name, 'Не заполнено') as nosology_short_name,
       coalesce(h.id, 0) as group_rh_id,
       coalesce(h.group_rh, 'Не заполнено'),
       coalesce(h.group_rh_name, 'Не заполнено'),
       vv.lvl,

       vv.parent_lvl_1_id,
       case vv.parent_lvl_1_id
          when 0 then 'Не заполнено'
          else (select m10.cd from dds.nsi_mkb10 m10 where m10.id = vv.parent_lvl_1_id)
       end as parent_lvl_1_cd,
       case vv.parent_lvl_1_id
          when 0 then 'Не заполнено'
          else (select m10.name from dds.nsi_mkb10 m10 where m10.id = vv.parent_lvl_1_id)
       end as parent_lvl_1_name,

       vv.parent_lvl_2_id,
       case vv.parent_lvl_2_id
          when 0 then 'Не заполнено'
          else (select m10.cd from dds.nsi_mkb10 m10 where m10.id = vv.parent_lvl_2_id)
       end as parent_lvl_2_cd,
       case vv.parent_lvl_2_id
          when 0 then 'Не заполнено'
          else (select m10.name from dds.nsi_mkb10 m10 where m10.id = vv.parent_lvl_2_id)
       end as parent_lvl_2_name,

       vv.parent_lvl_3_id,
       case vv.parent_lvl_3_id
          when 0 then 'Не заполнено'
          else (select m10.cd from dds.nsi_mkb10 m10 where m10.id = vv.parent_lvl_3_id)
       end as parent_lvl_3_cd,
       case vv.parent_lvl_3_id
          when 0 then 'Не заполнено'
          else (select m10.name from dds.nsi_mkb10 m10 where m10.id = vv.parent_lvl_3_id)
       end as parent_lvl_3_name,

       vv.parent_lvl_4_id,
       case vv.parent_lvl_4_id
          when 0 then 'Не заполнено'
          else (select m10.cd from dds.nsi_mkb10 m10 where m10.id = vv.parent_lvl_4_id)
       end as parent_lvl_4_cd,
       case vv.parent_lvl_4_id
          when 0 then 'Не заполнено'
          else (select m10.name from dds.nsi_mkb10 m10 where m10.id = vv.parent_lvl_4_id)
       end as parent_lvl_4_name,

       vv.parent_lvl_5_id,
       case vv.parent_lvl_5_id
          when 0 then 'Не заполнено'
          else (select m10.cd from dds.nsi_mkb10 m10 where m10.id = vv.parent_lvl_5_id)
       end as parent_lvl_5_cd,
       case vv.parent_lvl_5_id
          when 0 then 'Не заполнено'
          else (select m10.name from dds.nsi_mkb10 m10 where m10.id = vv.parent_lvl_5_id)
       end as parent_lvl_5_name,

       vv.start_dt,
       vv.end_dt
  from
(
with recursive spr_v (id, b_id, parent_id, cd, name, active_flg, start_dt, end_dt, lvl, pth) as
(
select m.id,
       m.b_id,
       m.parent_id,
       m.cd,
       m.name,
       m.active_flg,
       m.start_dt,
       m.end_dt,
       1 as lvl,
       m.parent_id::text as pth
  from dds.nsi_mkb10 as m
 where m.parent_id = -1
 union all
select m.id,
       m.b_id,
       m.parent_id,
       m.cd,
       m.name,
       m.active_flg,
       m.start_dt,
       m.end_dt,
       s.lvl + 1,
       concat(s.pth, ';', m.parent_id) as pth
  from dds.nsi_mkb10 as m
       join spr_v s on (s.id = m.parent_id)
)
select v.id,
       v.b_id,
       v.cd,
       v.name,
       v.active_flg,
       v.lvl,
       v.start_dt,
       v.end_dt,
       case
          when v.lvl > 1 then split_part(v.pth, ';', 2)::bigint
          else 0
       end as parent_lvl_1_id,
       case
          when v.lvl > 2 then split_part(v.pth, ';', 3)::bigint
          else 0
       end as parent_lvl_2_id,
       case
          when v.lvl > 3 then split_part(v.pth, ';', 4)::bigint
          else 0
       end as parent_lvl_3_id,
       case
          when v.lvl > 4 then split_part(v.pth, ';', 5)::bigint
          else 0
       end as parent_lvl_4_id,
       case
          when v.lvl > 5 then split_part(v.pth, ';', 6)::bigint
          else 0
       end as parent_lvl_5_id
  from spr_v as v
) vv
       left join dds.dma_nsi_ds_group as g on (g.ds_id = vv.id)
       left join dds.dma_nsi_group_rh as h on (h.id = g.group_rh_id)
       left join w_spr as ws on (ws.id_mkb10 = vv.id)
 where '{{params.cur_date_dds}}'::date between vv.start_dt and vv.end_dt
 union
select mv.id,
       mv.b_id,
       mv.cd,
       mv.name,
       '0' as nosology_rubric_cd,
       'Не заполнено' as nosology_short_name,
       0 as group_rh_id,
       'Не заполнено' as group_rh,
       'Не заполнено' as group_rh_name,
       0 as lvl,
       ---
       0,
       'Не заполнено',
       'Не заполнено',
       0,
       'Не заполнено',
       'Не заполнено',
       0,
       'Не заполнено',
       'Не заполнено',
       0,
       'Не заполнено',
       'Не заполнено',
       0,
       'Не заполнено',
       'Не заполнено',
       ---
       mv.start_dt,
       mv.end_dt
  from dds.nsi_mkb10 as mv
 where mv.id in (-1, 0)
 order by id;


analyze w_nsi_mkb10_ds;
