/*
   Заполнение временных таблиц - Витрина: Проект показателей для информационной панели "КЭМ"
   вкладка Достижение показателей
   Версия: 4
   Дата: 06.12.2023
   Автор: Каменев Д.В.
   Описание: Вставляем результирующий набор данных в целевую таблицу dma.kmp_result_job
   Изменение: 13.12.2023 Каменев Д.В. - добавлено условие в join (sl.out_dt between f006.start_dt and f006.end_dt)
              12.02.2024 Куличкова Л.В. - для некоторых полей изменён источник на kmp.dm_sl_f
              25.04.2024 Каменев Д.В. - поле mo_cd может быть пустое, добавили isnull с mo_s_cd
*/
insert into dma.kmp_result_job
(
    rule_code,
    rule_name,
    f006_cd,
    ctrl_name_f006,
    ctrl_tip,
    period_cd,
    region_cd,
    okrug_mo,
    region_mo,
    subject_mo,
    sl_id,
    kmk_cd,
    kmk_name_founder,
    ins_smo_cd,
    ins_smo_name,
    ins_ter_cd,
    ins_ter_name,
    novor,
    master_person_id,
    gender_cd,
    usl_ok_name,
    type_vidpom,
    vmp3,
    ksg_cd,
    sum_m,
    in_dt,
    out_dt,
    mo_cd,
    mkb_cd,
    vidpom_name,   -- old vmp_name
    profile_mp_name,
    tal_num,
    rlst_name,
    ishod_name,
    vid_hmp_name,
    patient_model,
    sh_id,
    nschet,
    schet_dt,
    schet_type,
    sl_b_id,
    zglv_filename,
    zap_id,
    z_sl_id,
    case_b_id,
    case_mis_b_id,
    nhistory
)
select
    s.rule_code, -- КОНТРОЛЬ
    kr.rule_name, -- правило проверки
    f006.b_id as f006_cd,
    f006.name as ctrl_name_f006,-- название контроля
    case
        when f006.b_id between 1 and 19 then 'МЭК'
        when (f006.b_id between 20 and 29 or f006.b_id between 50 and 59 or f006.b_id in (88,90,91,92,93)) then 'МЭЭ'
        when (f006.b_id between 30 and 49 or f006.b_id between 60 and 87 or f006.b_id in (89,94)) then 'ЭКМП'
        else 'не определено'
    end as ctrl_tip,
    d.period_cd, -- КОНТРОЛЬ
    d.region_cd, -- КОНТРОЛЬ
    mtr.okrug as okrug_mo,
    mtr.region as region_mo,
    mtr.subject as subject_mo,
    s.sl_id as sl_id,
    d.kmk_cd as kmk_cd,
    knf.name as kmk_name_founder, 
    ins.ins_smo_cd,
    ins.ins_smo_name,
    ins.ins_ter_cd,
    ins.ins_ter_name, -- СМО и Территория страхования
    case
        when (d.novor='0' or d.novor is null) then 0
        else 1
    end as novor, -- Признак новорождённого
    d.master_person_id,
    v5.b_id as gender_cd,
    v6.name as usl_ok_name,
    case
        when v8.b_id = 31 then 'СМП'
        when v8.b_id = 32 then 'ВМП'
        else '-'
    end as type_vidpom,
    case
        when substring(d.kmk_cd, 10, 1) in ('3','4','5','6','7','8') and v8.b_id = 32 then 1
        else 0
    end as vmp3,
    nsi_v023_cd as ksg_cd,
    d.sum_m,
    d.in_dt::text as in_dt,
    d.out_dt::text as out_dt,
    case when d.mo_cd != '' and d.mo_cd is not null then d.mo_cd else d.mo_s_cd end as mo_cd,
    d.mkb_1_cd as mkb_cd,
    v8.name as vidpom_name,
    v2.name as profile_mp_name,
    d.tal_num,
    v9.name as rlst_name,
    v12.name as ishod_name,
    d.nsi_vid_vmp_b_id as vid_hmp_name,    --v18.name as vid_hmp_name,
    d.model_hmp_u_id as patient_model,
    d.schet_id as sh_id,
    sh.nschet as nschet,
    sh.schet_dt as schet_dt,
    case
        when d.region_cd in (999, 99) then 'Счет ФМО'
        else 'Счет ТФОМС'
    end schet_type,
       -- поля из исходника
    d.sl_b_id, -- new
    null::varchar(36) as zglv_filename,
    null::numeric as zap_id,
    d.z_sl_id,
    d.case_b_id,
    null::varchar(36) as case_mis_b_id,
    d.nhistory
from dma_calc.s_{{params.temp_suffix}} as s
left join dma_calc.ins_{{params.temp_suffix}} as ins on ins.sl_id = s.sl_id
left join kmp.dm_sl_f as d on (d.sl_id = s.sl_id and d.period_cd = s.period_cd and d.region_cd = s.region_cd)
join dds.schet as sh on (d.schet_id = sh.id and d.period_cd = sh.period_cd and d.region_cd = sh.region_cd)
left join kmp.kmp_nsi_founder as knf on knf.kod = substr(d.kmk_cd, 1, 3)
left join 
(
    select
        knr.rule_id,
        max(knr.videxp_id) as videxp_id
    from kmp.kmp_nsi_rslt as knr
    group by knr.rule_id
) as knr on knr.rule_id = s.rule_code::int
left join dds.nsi_f006 as f006 on (f006.b_id = knr.videxp_id and d.out_dt between f006.start_dt and f006.end_dt)
left join kmp.kmp_rules as kr on kr.rule_code = s.rule_code
left join dds.nsi_mo m on (m.cd = case when d.mo_cd != '' and d.mo_cd is not null then d.mo_cd else d.mo_s_cd end)
left join kmp.okrug_mtr as mtr on mtr.region = left(m.kpp, 2)::numeric
left join dds.nsi_v005 as v5 on d.pol_id = v5.id
left join dds.nsi_v006 as v6 on d.usl_ok_id = v6.id
left join dds.nsi_v008 as v8 on d.vidpom_id = v8.id
left join dds.nsi_v002 as v2 on d.profil_id = v2.id
left join dds.nsi_v009 as v9 on d.rslt_id = v9.id
left join dds.nsi_v012 as v12 on d.ishod_id = v12.id;