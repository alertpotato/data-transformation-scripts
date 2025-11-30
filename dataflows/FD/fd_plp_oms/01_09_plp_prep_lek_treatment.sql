/*
   Заполнение вспомогательной таблицы для расчета прогноза ПЛП - plp_tmp_un_ct_s
   Параметры: {{params.period_cd}}, {{params.region_cd}}
   Версия: 2
   Дата: 12.11.2023
   Автор: Борисенко Ю., Богословский О.
*/

set search_path to dma_lek;


truncate table plp_tmp_un_ct_s;


with dds_radical as
(
   select sl.id,
          ou.master_person_id,
          left(mkb1.cd, 3) as ds1,
          sl.in_dt::date + (sl.out_dt::date - sl.in_dt::date) / 2 as out_dt,
          nn018.b_id as ds1_t,
          'R'::text as l2,
          string_agg(concat('r', nn013.b_id::text, nn014.b_id::text, nn017.b_id::text), '_'::text) as cycle_sh
     from dds.onk_usl as ou
          inner join dds.onk_sl as os on (ou.onk_sl_id = os.id)
          inner join dds.sl as sl on (os.sl_id = sl.id)
          inner join dds.sl_ds ds1 on (ds1.sl_id = sl.id
                                   and ds1.ds_v_cd = 1::numeric)
          inner join dds.z_sl as zsl on (zsl.id = sl.z_sl_id)
          inner join dds.nsi_v006 as nv006 on (nv006.id = zsl.usl_ok_id)
          inner join dds.nsi_mkb10 as mkb1 on (mkb1.id = ds1.ds_id)
          inner join dds.nsi_n018 as nn018 on (nn018.id = os.ds1_t_id)
          inner join dds.nsi_n013 as nn013 on (nn013.id = ou.usl_tip_id
                                           and usl_tip_id > 0)
          left join dds.nsi_n014 as nn014 on (nn014.id = ou.hir_tip_id
                                          and ou.hir_tip_id > 0)
          left join dds.nsi_n017 as nn017 on (nn017.id = ou.luch_tip_id
                                          and ou.luch_tip_id > 0)
    where ou.master_person_id > 0
      and nn013.b_id = any('{1, 3}') -- хирургическое, лучевое
      and (zsl.oplata_cd = 1::numeric
       or zsl.sump >= 0.01::numeric) -- пока не проверим, что полная оплата проставлена корректно
      and nv006.b_id = any('{1, 2}') -- КС, ДС
      and mkb1.cd like any('{C50%, C61%, C34%, C16%, C18%, C19%}')
      and sl.det_flg = 0
      and os.period_cd = case {{params.period_cd}}
                            when 0 then os.period_cd
                            else {{params.period_cd}}
                         end
      and os.region_cd = case {{params.region_cd}}
                            when 0 then os.region_cd
                            else {{params.region_cd}}
                         end
    group by 1, 2, 3, 4, 5, 6
),
l2l (l1, l2) as
(
   values
   (1::int4, 1::text),
   (2::int4, 2::text),
   (3::int4, 3::text),
   (4::int4, 4::text),
   (5::int4, 5::text),
   (7::int4, 5::text),
   (6::int4, 6::text),
   (8::int4, 6::text)
), un_ct_s as
(
   select d.sl_id as id,
          d.master_person_id,
          d.ds1,
          d.out_dt,
          d.ds1_t_cd as ds1_t,
          l2l.l2,
          d.cycle_sh
     from plp_dds_treatment as d
          inner join l2l on (l2l.l1 = d.lek_tip_l_orig)
    where d.period_cd = case {{params.period_cd}}
                           when 0 then d.period_cd
                           else {{params.period_cd}}
                        end
      and d.region_cd = case {{params.region_cd}}
                           when 0 then d.region_cd
                           else {{params.region_cd}}
                        end
    union all
   select id,
          master_person_id,
          ds1,
          out_dt,
          ds1_t::int,
          l2,
          cycle_sh
     from dds_radical
    where cycle_sh != 'r13' -- искл. 3 Симптоматическое, реконструктивно-пластическое, хирургическая овариальная суперссия, прочее
)
insert into plp_tmp_un_ct_s
(
   id,
   master_person_id,
   ds1,
   out_dt,
   ds1_t,
   l2,
   cycle_sh
)
select un_ct_s.id,
       un_ct_s.master_person_id,
       un_ct_s.ds1,
       un_ct_s.out_dt,
       un_ct_s.ds1_t,
       un_ct_s.l2,
       un_ct_s.cycle_sh
  from un_ct_s;


analyze plp_tmp_un_ct_s;
