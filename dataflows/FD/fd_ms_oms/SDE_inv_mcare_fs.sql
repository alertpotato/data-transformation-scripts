/*
   Заполнение stage-таблицы фактов w_inv_mcare_fs - Оказание медицинской помощи
   Версия: 3
   Дата: 11.01.2024
   Автор: Богословский О.
   Изменения:
      версия: 4.0 - 11.01.2024 - Богословский О. - адаптация к переносу на УС ОМС
      версия: 5.0 - 19.01.2024 - Богословский О. - удалено поле sl_b_id
      версия: 6.0 - 26.01.2024 - Борисенко Ю. - KMP-2492 Полные дубликаты записей в справочнике w_nsi_v018_d
      версия: 7.0 - 07.02.2024 - Богословский О. - инкрементальное обновление
      версия: 8.0 - 09.02.2024 - Борисенко Ю. - KMP-2655 Рефакторинг stage-таблицы w_inv_mcare_fs
      версия: 9.0 - 12.03.2024 - Борисенко Ю. - KMP-2734 - создание универсальной мультисферы для отчетов 260 приказа
      версия: 10.0 - 21.03.2024 - Богословский О. - устранение ошибок (dev.sl_ds_tmp)
      версия: 11.0 - 27.03.2024 - Богословский О. - KMP-2927 - оптимизация производительности, разделение на этапы
      версия: 12.0 - 22.05.2024 - Борисенко Ю. - KMP-3368 - Создать таблицу w_inv_mcare_fmo_dm и поставить на заполнение потоком
*/

set search_path to dma_pre_oms, dma_calc;

-- STAGE-таблица
truncate table w_inv_mcare_fs;

insert into w_inv_mcare_fs
(
   sl_master_person_id,
   sl_id,
   z_sl_id,
   vid_hmp_id,
   metod_hmp_id,
   profil_id,
   vbr_flg,
   p_cel_id,
   in_dt,
   out_dt,
   kd,
   wei,
   c_zab_id,
   dn_id,
   reab_flg,
   prvs_id,
   tarif,
   sum_m,
   region_cd,
   period_cd,
   disp_id,
   smo_id,
   plat_id,
   mo_id,
   mo_cd,
   p_disp2_flg,
   rslt_id,
   rslt_d_id,
   for_pom_id,
   oplata_cd,
   sump,
   sumv,
   usl_ok_id,
   vidpom_id,
   sp_id,
   lpu_id,
   ds_id,
   osl_id,
   osl_stad_id,
   osl_reason_treatment,
   ksg_id,
   kpg_id,
   ver_ksg,
   ksg_pg_flg,
   koef_z,
   koef_up,
   bztsz,
   koef_d,
   koef_u,
   sl_k_flg,
   it_sl,
   xml_filename,
   vid_hmp_u_id,
   onk_t_id,
   onk_n_id,
   onk_m_id,
   mtstz_flg,
   sod,
   k_fr,
   osl_wei,
   hei,
   bsa,
   model_ver,
   model_sh_cd,
   cycle_sh,
   stad,
   onk_t,
   onk_n,
   onk_m,
   lek_tip_l_orig,
   lek_tip_l,
   grp_code,
   sh_v024_cd,
   solid_sh_flg,
   ccl_num,
   sl_ccl_num,
   loading_dose,
   lek_tip_v,
   ccl_sum_m,
   is_valid,
   -- новые поля по KMP-2734
   nhistory,
   p_otk_flg,
   p_per_cd,
   profile_k_id,
   det_flg,
   tal_p_dt,
   ds_onk_flg,
   ishod_id,
   dokt_id,
   npr_dt,
   z_sl_in_dt,
   z_sl_out_dt,
   vb_p_flg,
   ed_col,
   ---
   ds_osn_first_flg,
   ds_per,
   ds_osn,
   ds_sop,
   ds_osl,
   qty_ds_per,
   qty_ds_osn,
   qty_ds_sop,
   qty_ds_osl,
   ---
   os_sl_cd,
   sch_year,
   sch_month,
   vmp_tal_dt,
   vmp_tal_num,
   kmk_cd
)
select sl.master_person_id as sl_master_person_id,
       sl.id,
       sl.z_sl_id,
       sl.vid_hmp_id,
       sl.metod_hmp_id,
       sl.profil_id,
       case
          when z_sl.vbr_flg = 1 then 'Y'
          else 'N'
       end as vbr_flg,
       coalesce(sl.p_cel_id, 0) as p_cel_id,
       coalesce(sl.in_dt, '0001-01-01'::date) as in_dt,     --date Дата начала активности записи
       coalesce(sl.out_dt, '2999-01-01'::date) as out_dt,   --date Дата окончания  активности записи
       sl.kd,
       sl.wei,
       sl.c_zab_id,
       sl.dn_id,
       case
          when sl.reab_flg = 1 then 'Y'
          else 'N'
       end as reab_flg,
       sl.prvs_id,
       coalesce(sl.tarif, 0) as tarif,   -- Тариф (Случай)
       coalesce(sl.sum_m, 0) as sum_m,    -- Стоимость случая, выставленная к оплате
       sl.region_cd,
       sl.period_cd,
       coalesce(sch.disp_id, 0) as disp_id,
       coalesce(inc.smo_id,  0) as smo_id,            -- КМП-3047
       coalesce(sch.plat_id, 0) as plat_id,
       coalesce(sch.mo_id, 0) as mo_id,
       coalesce(mo.mo_code, '0') as mo_cd,            -- КМП-3047  МО-прикрепления
       case
          when z_sl.p_disp2_flg = 1 then 'Y'
          else 'N'
       end as p_disp2_flg,
       z_sl.rslt_id,
       z_sl.rslt_d_id,
       coalesce(z_sl.for_pom_id, 0) as for_pom_id,
       coalesce(z_sl.oplata_cd, 0) as oplata_cd,
       coalesce(z_sl.sump, 0) as sump,
       coalesce(z_sl.sumv, 0) as sumv,
       z_sl.usl_ok_id,
       z_sl.vidpom_id,
       z_sl.sp_id,
       -- z_sl.lpu_id,
       z_sl.mo_s_id as lpu_id,                       -- КМП-3047  ЛПУ ФОМС
       coalesce(sds.ds_id, 0) as ds_id,
       coalesce(o_sl.id, '0') as osl_id,
       o_sl.stad_id as osl_stad_id,                   -- для n002 стадии заболеваия
       o_sl.ds1_t_id as osl_reason_treatment,         -- для n018 причина обращения
       ksg.ksg_id,            -- для v023
       ksg.kpg_id,            -- Для v026
       ksg.ver_ksg,           -- Модель определения КСГ. Указывается версия модели определения КСГ (год)
       case
          when ksg.ksg_pg_flg = 1 then 'Y'
          else 'N'
       end as ksg_pg_flg,     -- Признак использования подгруппы КСГ. N – подгруппа КСГ не применялась; Y – подгруппа КСГ применялась
       ksg.koef_z,            -- Коэффициент затратоемкости
       ksg.koef_up,           -- Управленческий коэффициент
       ksg.bztsz,             -- Базовая ставка
       ksg.koef_d,            -- Коэффициент дифференциации
       ksg.koef_u,            -- Коэффициент уровня/подуровня оказания медицинской помощи
       case
          when ksg.sl_k_flg = 1 then 'Y'
          else 'N'
       end as sl_k_flg,       -- Признак использования КСЛП. N – КСЛП не применялся; Y – КСЛП применялся
       ksg.it_sl,             -- Применённый коэффициент сложности лечения пациента
       z_list.zglv_filename as xml_filename,  -- Название файла XML из подразделения    v(100)
       sl.vid_hmp_u_id,
       o_sl.onk_t_id,
       o_sl.onk_n_id,
       o_sl.onk_m_id,
       o_sl.mtstz_flg,
       o_sl.sod,
       o_sl.k_fr,
       o_sl.wei as osl_wei,
       o_sl.hei,
       o_sl.bsa,
       trd.model_ver,
       trd.model_sh_cd,
       trd.cycle_sh,
       trd.stad,
       trd.onk_t,
       trd.onk_n,
       trd.onk_m,
       trd.lek_tip_l_orig,
       trd.lek_tip_l,
       trd.grp_code,
       trd.sh_v024_cd,
       case
          when trd.solid_sh_flg then 'Y'
          else 'N'
       end as solid_sh_flg,     -- Флаг. Равен Y, если схема не разбивается на случаи
       trd.ccl_num,
       trd.sl_ccl_num,
       case
          when trd.loading_dose then 'Y'
          else 'N'
       end as loading_dose,     -- Флаг нагрузочной дозы
       trd.lek_tip_v,
       trd.ccl_sum_m,
       case
          when trd.is_valid then 'Y'
          else 'N'
       end as is_valid,          -- Флаг соответствия лечения клиническим рекомендациям (по схеме и диагнозу), Y - соответствует
       -- новые поля по KMP-2734
       sl.nhistory,
       z_sl.p_otk_flg,
       sl.p_per_cd,                                   -- Признак поступления/перевода: 1 – Самостоятельно; 2 – СМП; 3 – Перевод из другой МО; 4 – Перевод внутри МО с другого профиля
       sl.profil_k_id as profile_k_id,
       sl.det_flg,
       sl.tal_p_dt,                                   -- Дата планируемой госпитализации
       sl.ds_onk_flg,
       z_sl.ishod_id,
       sl.dokt_id,                                    -- Код лечащего врача/врача, закрывшего талон (историю болезни)
       z_sl.npr_dt,
       z_sl.z_1_dt as z_sl_in_dt,
       z_sl.z_2_dt as z_sl_out_dt,
       case z_sl.vb_p_flg
          when 1 then 'Y'
          else 'N'
       end as vb_p_flg,                               -- Признак внутрибольничного перевода
       sl.ed_col,
       --- Обновляются позже
       null as ds_osn_first_flg,
       null as ds_per,
       null as ds_osn,
       null as ds_sop,
       null as ds_osl,
       null as qty_ds_per,
       null as qty_ds_osn,
       null as qty_ds_sop,
       null as qty_ds_osl,
       ---
       coalesce(os_sl.os_sluch_cd, 0) as os_sl_cd,    -- Особый случай: 1 – МП оказана новорожденному до гос. регистрации рождения при многоплодных родах; 2 – в ДУЛ пациента/родителя отсутствует отчество
       sch.year as sch_year,
       sch.month as sch_month,
       sl.tal_dt as vmp_tal_dt,
       sl.tal_num as vmp_tal_num,
       sl.kmk_cd
  from dds.sl as sl
       join w_delta_sl_id as dlt on (dlt.sl_id = sl.id)
       join dds.z_sl as z_sl on (z_sl.id = sl.z_sl_id)
       join dds.schet as sch on (sch.id = z_sl.schet_id)
       join dds.ins_policy as inc on (inc.id = sl.ins_policy_id)
       join dds.sl_ds as sds on (sl.id = sds.sl_id
                             and sds.ds_v_cd = 1)
       left join dds.onk_sl as o_sl on (sl.id = o_sl.sl_id)
       left join dma_lek.plp_dds_treatment trd on (sl.id = trd.sl_id)
       left join dds.ksg_kpg as ksg on (sl.id = ksg.sl_id)
       left join dds.schet_src_ids as ids on (sch.id = ids.schet_id)
       left join dds.src01_zl_list as z_list on (z_list.id = ids.src01_zl_list_id)
       left join dds.z_sl_os_sluch as os_sl on (z_sl.id = os_sl.z_s_id)
       left join w_erzl_attached_f as mo on (mo.master_person_id = sl.master_person_id
                                         and coalesce(sl.out_dt, '2999-01-01'::date) between mo.start_dt and mo.end_dt) -- КМП-3047
;


analyze w_inv_mcare_fs;
