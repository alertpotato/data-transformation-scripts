/*
   Заполнение вспомогательной таблицы w_mperson_ds - Справочник пациентов
   Версия: 1
   Дата: 03.08.2023
   Автор: Богословский О.
   Изменения:
      версия: 2.0 - 03.06.2024 - Богословский О. - переход на инкрементальное обновление
      версия: 3.0 - 22.07.2024 - Богословский О. - KMP-3662 - Даты действия записи справочника w_mperson_d
*/

set search_path to dma_pre_oms, dma_calc;

truncate table w_mperson_ds;

insert into w_mperson_ds
(
   mperson_id,
   oip,
   enp_hash,
   gender,
   birth_dt,
   birth_year,
   death_dt,
   death_year,
   start_dt,
   end_dt
)
select id as mperson_id,
       oip,
       coalesce(enp_num, 'Не определено') as enp_hash,
       case pol_id
          when 1 then 'Мужской'
          when 2 then 'Женский'
          else 'Не определено'
       end as gender,
       birth_dt,
       extract(year from birth_dt) as birth_year,
       death_dt,
       extract(year from death_dt) as death_year,
       to_date('01.01.1000', 'dd.mm.yyyy') as start_dt,
       to_date('01.01.2999', 'dd.mm.yyyy') as end_dt
  from dds.master_person
 where '{{params.cur_date_dds}}'::date = update_dttm::date
 order by id;


analyze w_mperson_ds;

---

drop table if exists w_ctzn_tmp;

create temporary table w_ctzn_tmp as
select distinct on (z.oip)
       z.oip,
       case
          when (z.ctzn_oksm = 'RUS') or (z.add_ctzn_oksm = 'RUS') then 'Y'
          else 'N'
       end rus_ctzn
  from ods_erzl.oms_zl as z
       join w_mperson_ds as m on (m.oip = z.oip)
 where z.ctzn_oksm is not null
    or z.add_ctzn_oksm is not null
 order by z.oip,
          z.period desc;


drop table if exists w_social_tmp;

create temporary table w_social_tmp as
select distinct on (s.oip)
       s.oip,
       case s.social_status
          when '0' then 'Y'
          when '1' then 'N'
          else null
       end as soc_status
  from ods_erzl.oms_social_status as s
       join w_mperson_ds as m on (m.oip = s.oip)
 order by s.oip,
          s.period desc;

---

update w_mperson_ds as m
   set ctzn_rus_flg = t.rus_ctzn
  from w_ctzn_tmp as t
 where t.oip = m.oip;

update w_mperson_ds as m
   set status_wrk_flg = t.soc_status
  from w_social_tmp as t
 where t.oip = m.oip;


analyze w_mperson_ds;
