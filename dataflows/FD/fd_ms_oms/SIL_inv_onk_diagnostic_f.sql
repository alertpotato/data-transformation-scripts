/*
   Заполнение таблицы фактов w_inv_onk_diagnostic_f
   Версия: 1
   Дата: 07.03.2024
   Автор: Борисенко Ю
   Изменение:
      версия: 2.0 - 12.03.2024 - Богословский О. - корректировка для использования в составе DAG
      версия: 3.0 - 27.06.2024 - Богословский О. - KMP-3768 - Изменить расчет поля smo_region_cd в w_inv_mcare_f
*/

set search_path to dma_pre_oms, dma_calc;

truncate table w_diag_id_tmp;


insert into w_diag_id_tmp
(
   diag_id,
   insert_dttm
)
select f.diag_id,
       f.insert_dttm
  from w_inv_onk_diagnostic_f as f
 where exists (select 1
                 from w_inv_onk_diagnostic_fs as s
                where s.id = f.diag_id);


analyze w_diag_id_tmp;


---


delete from w_inv_onk_diagnostic_f as f
 where exists (select 1
                 from w_diag_id_tmp as t
                where t.diag_id = f.diag_id);


analyze w_inv_onk_diagnostic_f;


---


insert into w_inv_onk_diagnostic_f
(
   period,
   dt_id,
   day_dt,
   master_person_w_id,
   master_person_id,
   master_person_enp_hash,
   smo_region_cd,
   smo_w_id,
   smo_id,
   smo_cd,
   lpu_w_id,
   lpu_id,
   lpu_cd,
   mo_w_id,
   mo_id,
   mo_cd,
   diag_id,
   onk_sl_id,
   -- Блок направления
   diagnostic_type_сd,
   diagnostic_type_name,
   direct_id,
   direct_b_id,
   direct_cd,
   direct_name,
   -- Блок результатов
   rslt_flg,
   rslt_diag_id,
   rslt_diag_b_id,
   rslt_diag_cd,
   rslt_diag_name,
   start_dt,
   end_dt,
   active_flg,
   deleted_flg,
   datasource,
   insert_dttm
)
select to_char(to_date(bd.period_cd::text || '01', 'yyyymmdd'), 'yyyy-mm-dd') as period,
       dt.dt_id,
       dt.day_dt,
       mp.w_id as master_person_w_id,
       mp.mperson_id as master_person_id,
       mp.enp_hash as master_person_enp_hash,
       0 as smo_region_cd,
       0 as smo_w_id,
       0 as smo_id,
       '0' as smo_cd,
       0 as lpu_w_id,
       0 as lpu_id,
       '0' as lpu_cd,
       0 as mo_w_id,
       0 as mo_id,
       '0' as mo_cd,
       bd.id as diag_id,
       bd.onk_sl_id,
       -- Блок направления
       bd.diag_tip_cd as diagnostic_type_сd, -- Направление - Тип диагностического показателя
       case bd.diag_tip_cd
          when 1 then 'гистологический признак'
          when 2 then 'маркер (ИГХ)'
          else 'Не определено'
       end as diagnostic_type_name,
       case bd.diag_tip_cd
          when 1 then n007.id    -- 'гистологический признак'
          when 2 then n010.id    -- 'маркер (ИГХ)'
          else 0
       end as direct_id,
       case bd.diag_tip_cd
          when 1 then n007.b_id   -- 'гистологический признак'
          when 2 then n010.b_id   -- 'маркер (ИГХ)'
          else 0
       end as direct_b_id,
       case bd.diag_tip_cd
          when 1 then n007.cd::varchar(250)  -- 'гистологический признак'
          when 2 then n010.cd                -- 'маркер (ИГХ)'
          else 'Не определено'
       end as direct_cd,
       case bd.diag_tip_cd
          when 1 then n007.name   -- 'гистологический признак'
          when 2 then n010.name   -- 'маркер (ИГХ)'
          else 'Не определено'
       end as direct_name,
       -- Блок результатов
       case bd.rec_rslt_flg
          when 1 then 'Y'
          else 'N'
       end as rslt_flg,           -- Признак получения результата диагностики. Заполняется значением «1» в случае получения результата диагностики
       case bd.diag_tip_cd
          when 1 then n008.id     -- 'гистологический признак'
          when 2 then n011.id     -- 'маркер (ИГХ)'
          else 0
       end as rslt_diag_id,
       case bd.diag_tip_cd
          when 1 then n008.b_id   -- 'гистологический признак'
          when 2 then n011.b_id   -- 'маркер (ИГХ)'
          else 0
       end as rslt_diag_b_id,
       case bd.diag_tip_cd
          when 1 then n008.cd::varchar(250)  -- 'гистологический признак'
          when 2 then n011.cd                -- 'маркер (ИГХ)'
          else 'Не определено'
       end as rslt_diag_cd,
       case bd.diag_tip_cd
          when 1 then n008.name              -- 'гистологический признак'
          when 2 then n011.name              -- 'маркер (ИГХ)'
          else 'Не определено'
       end as rslt_diag_name,
       bd.diag_dt as start_dt,
       bd.diag_dt as end_dt,
       'Y' as active_flg,
       'N' as deleted_flg,
       'w_inv_onk_diagnostic_fs',
       coalesce(stmp.insert_dttm, localtimestamp) as insert_dttm
  from w_inv_onk_diagnostic_fs as bd
       left join w_diag_id_tmp as stmp on (stmp.diag_id = bd.id)
       join w_day_d as dt on (bd.diag_dt = dt.day_dt)
       left join w_mperson_d as mp on (bd.master_person_id = mp.mperson_id
                                   and bd.diag_dt between mp.start_dt and mp.end_dt)
       left join dds.nsi_n007 as n007 on (bd.diag_mrf_id = n007.id
                                      and bd.diag_dt between n007.start_dt and n007.end_dt)
       left join dds.nsi_n008 as n008 on (bd.diag_rslt_mrf_id = n008.id
                                      and bd.diag_dt between n008.start_dt and n008.end_dt)
       left join dds.nsi_n010 as n010 on (bd.diag_igh_id = n010.id
                                      and bd.diag_dt between n010.start_dt and n010.end_dt)
       left join dds.nsi_n011 as n011 on (bd.diag_rslt_igh_id = n011.id
                                      and bd.diag_dt between n011.start_dt and n011.end_dt)
;


analyze w_inv_onk_diagnostic_f;



set optimizer = off;

-- определение МО, СМО, ЛПУ по факту w_inv_mcare_onko_f
update w_inv_onk_diagnostic_f as xx
   set smo_w_id = src.smo_w_id,
       smo_id = src.smo_id,
       smo_cd = src.smo_cd,
       smo_region_cd = src.smo_region_cd,
       lpu_w_id = src.lpu_w_id,
       lpu_id = src.lpu_id,
       lpu_cd = src.lpu_cd,
       mo_w_id = src.mo_w_id,
       mo_id = src.mo_id,
       mo_cd = src.mo_сd
  from w_inv_mcare_onko_f as src
 where xx.onk_sl_id = src.o_sl_id
   and (xx.smo_w_id = 0
    or xx.lpu_w_id = 0
    or xx.mo_w_id = 0);
