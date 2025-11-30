/*
   Обновление таблицы расчета прогноза ПЛП - plp_dds_treatment
   Коррекция/преобразование кодов (стадия, onk_m) - если стадия уже существует, то сохранить ее,
   если нет - брать первую по хронологии из наиболее часто использующихся
   Параметры: {{params.period_cd}}, {{params.region_cd}}, {{params.model_cd}}
   Версия: 3
   Дата: 10.11.2023
   Автор: Борисенко Ю., Богословский О.
   Изменения:
      - 28.11.2023 - версия 4 - Устинов К. - для CTE np_stg_1 добавлено условие np_stg.onk_m_id > 0
      - 12.12.2023 - версия 5 - Каменев Д. - рефакторинг по задаче KMP-2230. Оптимизация скорости обработки.
*/

set search_path to dma_lek;


drop table if exists tmp_lek_trtmnt_pac_stage;

create temporary table tmp_lek_trtmnt_pac_stage
(
    master_person_id bigint,
    ds1              text,
    stad             text,
    onk_m            text
)
distributed by (master_person_id);


insert into tmp_lek_trtmnt_pac_stage
(
    master_person_id,
    ds1,
    stad,
    onk_m
)
select master_person_id,
       ds1,
       stad,
       onk_m
  from plp_dds_treatment
 where model_ver = '{{params.model_cd}}'  --'2023'
   and stad is not null
   and period_cd = case {{params.period_cd}}
                      when 0 then period_cd
                      else {{params.period_cd}}
                   end
   and region_cd = case {{params.region_cd}}
                      when 0 then region_cd
                      else {{params.region_cd}}
                   end
 group by master_person_id,
          ds1,
          stad,
          onk_m;

---

drop table if exists tmp_lek_onk_sl;

create temporary table tmp_lek_onk_sl
(
    master_person_id bigint,
    stad_id          bigint,
    onk_m_id         bigint,
    id               bigint,
    out_dt           date,
    z_sl_id          bigint
)
distributed by (master_person_id);


insert into tmp_lek_onk_sl
(
    master_person_id,
    stad_id,
    onk_m_id,
    id,
    out_dt,
    z_sl_id
)
select os.master_person_id,
       os.stad_id,
       os.onk_m_id,
       sl.id,
       sl.out_dt,
       sl.z_sl_id
  from dds.onk_sl as os
       join dds.sl as sl on (os.sl_id = sl.id
                         and os.stad_id > 0
                         and not exists (select 1
                                           from tmp_lek_trtmnt_pac_stage as s
                                          where s.master_person_id = os.master_person_id));

---

drop table if exists tmp_lek_np_stg;

create temporary table tmp_lek_np_stg
(
    master_person_id bigint,
    ds1              varchar(3),
    stad_id          bigint,
    onk_m_id         bigint,
    cnt_id           bigint,
    min_out_dt       date
)
distributed by (master_person_id);


insert into tmp_lek_np_stg
(
    master_person_id,
    ds1,
    stad_id,
    onk_m_id,
    cnt_id,
    min_out_dt
)
select os.master_person_id,
       left(mkb1.cd, 3) as ds1,
       os.stad_id,
       os.onk_m_id,
       count(os.id) as cnt_id,
       min(os.out_dt) as min_out_dt
  from tmp_lek_onk_sl as os
       join dds.z_sl as zsl on (zsl.id = os.z_sl_id and zsl.usl_ok_id = any ('{1,2}'))
       join dds.sl_ds as ds1 on (ds1.sl_id = os.id and ds1.ds_v_cd = 1::numeric)
       join dds.nsi_mkb10 as mkb1 on (mkb1.id = ds1.ds_id)
 where mkb1.cd like any ('{C50%,C61%,C34%,C16%,C18%,C19%}')
 group by os.master_person_id,
          left(mkb1.cd, 3),
          os.stad_id,
          os.onk_m_id;

---

with np_stg_1 as
(
    select np_stg.master_person_id,
           np_stg.ds1,
           ecs.gstad::text as stad,
           coalesce(ecm2.kod_m_enc, ecm.gmetastasis) as onk_m,
           sum(np_stg.cnt_id) as cnt_id,
           min(np_stg.min_out_dt) as min_out_dt
      from tmp_lek_np_stg as np_stg
           join dds.nsi_n002 as nn002 on (nn002.id = np_stg.stad_id)
           join enc_stad as ecs on (ecs.stad = nn002.cd)
           left join dds.nsi_n005 as nn005 on (nn005.id = np_stg.onk_m_id and np_stg.onk_m_id > 0)
           left join enc_metastasis as ecm on (ecm.metastasis = coalesce(nn005.cd, 'M0'))
           left join enc_m4ds_stage as ecm2 on (ecm2.mkb10r = np_stg.ds1
                                            and ecm2.stage_g = ecs.gstad
                                            and ecm2.kod_m = ecm.gmetastasis)
     group by np_stg.master_person_id,
              np_stg.ds1,
              ecs.gstad::text,
              coalesce(ecm2.kod_m_enc, ecm.gmetastasis)
),
np_stg_2 as
(
    select np_stg_1.master_person_id,
           np_stg_1.ds1,
           np_stg_1.stad,
           np_stg_1.onk_m::text as onk_m,
           row_number() over (partition by np_stg_1.master_person_id, np_stg_1.ds1 order by np_stg_1.cnt_id desc, np_stg_1.min_out_dt) as rn
      from np_stg_1
),
np_stg_3 as
(
    select t.id,
           tps.stad as tps_stad,
           nps.stad as nps_stad,
           tps.onk_m as tps_onk_m,
           nps.onk_m as nps_onk_m
      from plp_dds_treatment as t
           left join tmp_lek_trtmnt_pac_stage as tps on (t.master_person_id = tps.master_person_id
                                                     and t.ds1 = tps.ds1)
           left join np_stg_2 as nps on (t.master_person_id = nps.master_person_id
                                     and t.ds1 = nps.ds1 and nps.rn = 1)
     where t.model_ver = '{{params.model_cd}}'           -- '2023'
       and t.stad is null
       and t.period_cd = case {{params.period_cd}}
                          	 when 0 then t.period_cd
                            else {{params.period_cd}}
                         end
    	 and t.region_cd = case {{params.region_cd}}
                          	 when 0 then t.region_cd
                            else {{params.region_cd}}
                      	 end
)
update plp_dds_treatment t0
   set stad = coalesce(t.tps_stad, t.nps_stad),
       onk_m = coalesce(t.tps_onk_m, t.nps_onk_m),
       grp_code = null,                                  -- если стадия меняется, то группу требуется определить
       update_dttm = localtimestamp
  from np_stg_3 as t
 where t.id = t0.id;
