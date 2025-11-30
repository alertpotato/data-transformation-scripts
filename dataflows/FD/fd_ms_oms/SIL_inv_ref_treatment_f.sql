/*
   Заполнение таблицы фактов w_inv_ref_treatment_f - Сведения об оформлении направления
   Версия: 1
   Дата: 12.03.2024
   Автор: Борисенко Ю.
   Изменения:
      версия: 2.0 - 18.03.2024 - Богословский О. - инкрементальное обновление
      версия: 3.0 - 27.06.2024 - Богословский О. - KMP-3768 - Изменить расчет поля smo_region_cd в w_inv_mcare_f
*/

set search_path to dma_pre_oms, dma_calc;

truncate table w_napr_id_tmp;

insert into w_napr_id_tmp
(
   napr_id,
   insert_dttm
)
select f.napr_id,
       f.insert_dttm
  from w_inv_ref_treatment_f as f
 where exists (select 1
                 from w_inv_ref_treatment_fs as s
                where s.napr_id = f.napr_id);


analyze w_napr_id_tmp;

---

delete from w_inv_ref_treatment_f as f
 where exists (select 1
                 from w_napr_id_tmp as t
                where t.napr_id = f.napr_id);


analyze w_inv_ref_treatment_f;

---

insert into w_inv_ref_treatment_f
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
   mo_w_id,
   mo_id,
   mo_cd,
   from_lpu_w_id,
   from_lpu_id,
   from_lpu_cd,
   to_lpu_w_id,
   to_lpu_id,
   to_lpu_cd,
   v001_w_id,
   v001_id,
   v001_cd,
   v002_w_id,
   v002_id,
   v002_cd,
   v028_w_id,
   v028_id,
   v028_cd,
   v029_w_id,
   v029_id,
   v029_cd,
   v020_w_id,
   v020_id,
   v020_cd,
   napr_id,
   sl_id,
   dokt_id,
   napr_n,
   napr_sp_id,
   pmp_u_id,
   napr_num,
   napr_mo_s_id,
   tal_num,
   tal_dt,
   tal_p_dt,
   start_dt,
   end_dt,
   active_flg,
   deleted_flg,
   insert_dttm,
   datasource
)
with napr_lpu_null as
(
   select w_id,
          lpu_id,
          lpu_cd
     from w_lpu_d
    where lpu_id = 0
),
mperson_null as
(
   select w_id,
          mperson_id,
          enp_hash
     from w_mperson_d
    where mperson_id = 0
),
v002_null as
(
   select w_id,
          id,
          business_key as cd
     from w_nsi_v002_d
    where id = 0
)
select to_date(xx.period_cd || '01', 'yyyymmdd')::varchar(10) as period,
       dt.dt_id as dt_id,
       dt.day_dt as day_dt,
       coalesce(mp.w_id, mperson_null.w_id) as master_person_w_id,
       coalesce(mp.mperson_id, mperson_null.mperson_id) as master_person_id,
       coalesce(mp.enp_hash, mperson_null.enp_hash) as master_person_enp_hash,
       mcr.smo_region_cd,
       mcr.smo_w_id,
       mcr.smo_id,
       mcr.smo_cd,
       mcr.mo_w_id,
       mcr.mo_id,
       mcr.mo_cd,
       mcr.lpu_w_id,
       mcr.lpu_id,
       mcr.lpu_cd,
       coalesce(napr_lpu.w_id, napr_lpu_null.w_id) as to_lpu_w_id,
       coalesce(napr_lpu.lpu_id, napr_lpu_null.lpu_id) as to_lpu_id,
       coalesce(napr_lpu.lpu_cd, napr_lpu_null.lpu_cd) as to_lpu_cd,
       v001.w_id as v001_w_id,         -- Медицинская услуга (код), указанная в направлении
       v001.id as v001_id,
       v001.cd as v001_cd,
       coalesce(v002.w_id, v002_null.w_id) as v002_w_id,    -- Профиль медицинской помощи.
       coalesce(v002.id, v002_null.id) as v002_id,
       coalesce(v002.business_key, v002_null.cd) as v002_cd,
       v028.w_id as v028_w_id,         -- Вид направления
       v028.id as v028_id,
       v028.business_key as v028_cd,
       v029.w_id as v029_w_id,         -- Метод диагностического исследования
       v029.id as v029_id,
       v029.business_key as v029_cd,
       v020.w_id as v020_w_id,
       v020.id as v020_id,
       v020.business_key as v020_cd,
       xx.napr_id,
       xx.sl_id,
       xx.dokt_id,
       xx.napr_n,
       xx.napr_sp_id,
       xx.pmp_u_id,
       xx.napr_num,
       xx.napr_mo_s_id,
       xx.tal_num,         -- Номер талона для ВМП
       xx.tal_dt,          -- Дата выдачи талона для ВМП
       xx.tal_p_dt,        -- Дата планируемой госпитализации
       dt.day_dt as start_dt,
       dt.day_dt as end_dt,
       'Y' as active_flg,
       'N' as deleted_flg,
       coalesce(stmp.insert_dttm, localtimestamp) as insert_dttm,
       'w_inv_ref_treatment_fs' as datasource
  from w_inv_ref_treatment_fs as xx
       join w_inv_mcare_f as mcr on (xx.sl_id = mcr.sl_id)
       join w_day_d as dt on (dt.day_dt = xx.napr_dt)
       join mperson_null on true
       join v002_null on true
       join napr_lpu_null on true
       left join w_napr_id_tmp as stmp on (stmp.napr_id = xx.napr_id)
       left join w_mperson_d as mp on (xx.master_person_id = mp.mperson_id
                                   and xx.napr_dt between mp.start_dt and mp.end_dt)
       left join w_lpu_d as napr_lpu on (xx.napr_mo_id = napr_lpu.lpu_id
                                     and xx.napr_dt between napr_lpu.start_dt and napr_lpu.end_dt)
       join w_nsi_v001_d as v001 on (xx.napr_usl_id = v001.id
                                 and xx.napr_dt between v001.start_dt and v001.end_dt)
       join w_nsi_v020_d as v020 on (xx.pk_id = v020.id
                                 and xx.napr_dt between v020.start_dt and v020.end_dt)
       join w_nsi_v028_d as v028 on (xx.napr_v_id = v028.id
                                 and xx.napr_dt between v028.start_dt and v028.end_dt)
       join w_nsi_v029_d as v029 on (xx.met_issl_id = v029.id
                                 and xx.napr_dt between v029.start_dt and v029.end_dt)
       left join w_nsi_v002_d as v002 on (xx.pmp_id = v002.id
                                      and xx.napr_dt between v002.start_dt and v002.end_dt)
;


analyze w_inv_ref_treatment_f;
