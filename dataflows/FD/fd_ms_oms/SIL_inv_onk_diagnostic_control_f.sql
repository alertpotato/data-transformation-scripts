/*
   Заполнение таблицы фактов w_inv_onk_diagnostic_control_f
   Версия: 1
   Дата: 07.03.2024
   Автор: Борисенко Ю
   Изменение:
      версия: 2.0 - 12.03.2024 - Богословский О. - корректировка для использования в составе DAG
*/

set search_path to dma_pre_oms, dma_calc;

truncate table w_inv_onk_diagnostic_control_f restart identity;

insert into w_inv_onk_diagnostic_control_f
(
   period,
   dt_id,
   day_dt,
   master_person_w_id,
   master_person_id,
   master_person_enp_hash,
   lpu_region_cd,
   lpu_w_id,
   lpu_id,
   lpu_сd,
   nosology_rubric_cd,
   nosology_rubric_name,
   n020_w_id,
   n020_id,
   asn020_cd,
   sl_id,
   esklp_id,
   direc_cd,
   direc_id,
   direc_name,
   rslt_diag_cd,
   rslt_diag_b_id,
   rslt_diag_name,
   start_dt,
   end_dt,
   active_flg,
   deleted_flg,
   datasource
)
with mnn_mgi as
(
select id,
       mkb_10_cd,
       unnest(string_to_array(translate(upper(mkb_10_cd), '; ', ',') , ',')) as mkb_10_cd_un,
       regnum,
       mnn,
       igh_kod as direc_cd,
       igh_id as direc_id,
       igh_name as direc_name,
       r_i_kod as rslt_diag_cd,
       r_i_id as rslt_diag_b_id,
       r_i_name as rslt_diag_name
  from dma_lek.mnn_mgi
)
select mcf.period,
       mcf.dt_id,
       mcf.day_dt,
       per.w_id as master_person_w_id,
       per.mperson_id as master_person_id,
       per.enp_hash as master_person_enp_hash,
       mcf.lpu_region_cd,
       mcf.lpu_w_id,
       mcf.lpu_id,
       mcf.lpu_сd,
       mcf.nosology_rubric_cd,
       mcf.nosology_rubric_name,
       mcf.n020_w_id,
       mcf.n020_id,
       mcf.n020_cd,
       mcf.sl_id,
       mcf.esklp_id,
       mnn_mgi.direc_cd,        -- Код маркера (N010.KOD_Igh)
       mnn_mgi.direc_id,         -- Идентификатор маркера (N010.ID_Igh)
       mnn_mgi.direc_name,       -- Наименование типа исследования (N010.NAME)
       mnn_mgi.rslt_diag_cd,     -- Значение результата (N011.KOD_R_I)
       mnn_mgi.rslt_diag_b_id,   -- Идентификатор результата (N011.ID_R_I)
       mnn_mgi.rslt_diag_name,   -- Результат исследования (N011.R_I_NAME)
       mcf.start_dt,
       mcf.end_dt,
       mcf.active_flg,
       mcf.deleted_flg,
       'dma_pre_oms.w_inv_mcf_f, dma_lek.mnn_mgi'
  from w_inv_mcf_f as mcf
       join mnn_mgi on (mcf.n020_cd = mnn_mgi.regnum
                    and mcf.nosology_rubric_cd = mnn_mgi.mkb_10_cd_un)
       left join w_mperson_d as per on (mcf.forecast_master_person_id::bigint = per.mperson_id
                                    and mcf.day_dt between per.start_dt and per.end_dt)
;


analyze w_inv_onk_diagnostic_control_f;
