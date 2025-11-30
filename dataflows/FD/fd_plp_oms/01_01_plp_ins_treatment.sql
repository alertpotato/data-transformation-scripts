/*
   Заполнение таблицы расчета прогноза ПЛП - plp_dds_treatment
   Параметры: {{params.period_cd}}, {{params.region_cd}}, {{params.model_cd}}
   Версия: 3
   Дата: 10.11.2023
   Автор: Борисенко Ю., Богословский О.
   Изменения:
      - 28.11.2023 - версия 3 - Устинов К. - ограничение hei, wei и bsa
*/

set search_path to dma_lek;

truncate table plp_dds_treatment; -- данные накапливаются?


insert into plp_dds_treatment
(
    sl_id,
    region_cd,
    period_cd,
    usl_ok_cd,
    master_person_id,
    ds1,
    sh_v024_cd,
    model_ver,
    loading_dose,
    in_dt,
    out_dt,
    ds1_t_cd,
    hei,
    wei,
    bsa,
    stad_orig,
    onk_t_orig,
    onk_n_orig,
    onk_m_orig,
    mtstz_flg,
    usl_tip_cd,
    lek_tip_l_orig,
    lek_tip_v,
    sum_m,
    death_dt,
    is_valid
    )
with onk_usl_2_4 as
(
   select eou.onk_sl_id,
          nn013.b_id as usl_tip_cd,
          eou.id,
          eou.lek_tip_l_id,
          eou.lek_tip_v_id,
          row_number() over (partition by eou.onk_sl_id, eou.usl_tip_id order by eou.usl_tip_id, eou.id) as rn
     from dds.onk_usl as eou
          inner join dds.nsi_n013 as nn013 on (nn013.id = eou.usl_tip_id)
    where nn013.b_id = any ('{2, 4}')
),
crit as
(
   select esk.sl_id,
          nv024.b_id as sh_v024_cd,
          row_number() over (partition by esk.sl_id order by nv024.b_id, ekc.id) as rn
     from dds.ksg_kpg_crit as ekc
          join dds.ksg_kpg as esk on (esk.id = ekc.ksg_kpg_id)
          inner join dds.nsi_v024 as nv024 on (nv024.id = ekc.crit_id)
    where nv024.b_id like any('{sh%, mt%}')
)
select os.sl_id,
       os.region_cd,
       os.period_cd,
       nv006.b_id as usl_ok_cd,
       os.master_person_id,
       left(mkb1.cd, 3)::text as ds1,
       cr.sh_v024_cd,
       '{{params.model_cd}}' as model_ver, -- версия модели
       false as loading_dose,
       sl.in_dt,
       sl.out_dt,
       nn018.b_id as ds1_t_cd,
       case
          when os.hei between 50 and 250 then os.hei
          else null
       end as hei,
       case
          when os.wei between 25.0::numeric(4, 1) and 400.0::numeric(4, 1) then os.wei
          else null
       end as wei,
       case
          when os.bsa between 1.00::numeric(3, 2) and 2.50::numeric(3, 2) then os.bsa
          else null
       end as bsa,
       nn002.cd::text as stad_orig,
       nn003.cd::text as onk_t_orig,
       nn004.cd::text as onk_n_orig,
       nn005.cd::text as onk_m_orig,
       os.mtstz_flg,
       ou.usl_tip_cd,
       nn015.b_id as lek_tip_l_orig,
       nn016.b_id as lek_tip_v,
       sl.sum_m,
       mp.death_dt,
       false as is_valid
  from dds.onk_sl as os
       inner join dds.sl as sl on (sl.id = os.sl_id)
       inner join dds.z_sl as zsl on (zsl.id = sl.z_sl_id)
       inner join dds.nsi_v006 as nv006 on (nv006.id = zsl.usl_ok_id)
       inner join dds.sl_ds as ds1 on (ds1.sl_id = sl.id and ds1.ds_v_cd = 1::numeric)
       inner join dds.nsi_mkb10 as mkb1 on (mkb1.id = ds1.ds_id)
       inner join dds.nsi_n018 as nn018 on (nn018.id = os.ds1_t_id)
       inner join onk_usl_2_4 as ou on (ou.onk_sl_id = os.id  and ou.rn = 1)
       inner join crit as cr on (cr.sl_id = os.sl_id and cr.rn = 1)
       inner join dds.master_person as mp on (mp.id = os.master_person_id)
       left join dds.nsi_n002 as nn002 on (nn002.id = os.stad_id and os.stad_id > 0)
       left join dds.nsi_n003 as nn003 on (nn003.id = os.onk_t_id and os.onk_t_id > 0)
       left join dds.nsi_n004 as nn004 on (nn004.id = os.onk_n_id and os.onk_n_id > 0)
       left join dds.nsi_n005 as nn005 on (nn005.id = os.onk_m_id and os.onk_m_id > 0)
       left join dds.nsi_n015 as nn015 on (nn015.id = ou.lek_tip_l_id and ou.lek_tip_l_id > 0)
       left join dds.nsi_n016 as nn016 on (nn016.id = ou.lek_tip_v_id and ou.lek_tip_v_id > 0)
 where os.master_person_id > 0 -- пациент идентифицирован в Едином регистре застрахованных лиц
   and (zsl.oplata_cd = any('{1}')
    or zsl.sump >= 0.01::numeric) -- случай принят к оплате ТФОМС
   and nv006.b_id = any('{1, 2}') -- помощь оказана в условиях круглосуточного или дневного стационара;
   and mkb1.cd like any('{C50%, C61%, C34%, C16%, C18%, C19%}') -- основной диагноз относится к одной из рубрик МКБ-10
   and sl.det_flg = 0
   and os.period_cd = case {{params.period_cd}}
                         when 0 then os.period_cd
                         else {{params.period_cd}}
                      end
   and os.region_cd = case {{params.region_cd}}
                         when 0 then os.region_cd
                         else {{params.region_cd}}
                      end
;


analyze plp_dds_treatment;
