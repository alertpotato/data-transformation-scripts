/*
   Заполнение временных таблиц - Витрина: Проект показателей для информационной панели "КЭМ"
   вкладка Достижение показателей
   Версия: 2
   Дата: 06.12.2023
   Автор: Каменев Д.В.
   Описание: Вычисляем регион и СМО по выбранному sl_id
*/
create table dma_calc.ins_{{params.temp_suffix}} (
    sl_id numeric(38) null,
    ins_smo_cd bpchar(5) null,
    ins_smo_name varchar(1000) null,
    ins_ter_cd varchar(2) null,
    ins_ter_name varchar(300) null
)
distributed by (sl_id);

insert into dma_calc.ins_{{params.temp_suffix}} (
    sl_id,
    ins_smo_cd,
    ins_smo_name,
    ins_ter_cd,
    ins_ter_name
)
select distinct 
    sl.id as sl_id,
    last_value(f002.smo_cd) over (partition by f002.end_dt desc) as ins_smo_cd,
    last_value(f002.nam_smop) over (partition by f002.end_dt desc) as ins_smo_name,
    no2.ter_cd as ins_ter_cd,
    no2.name as ins_ter_name
from dma_calc.ins1_{{params.temp_suffix}} as ins1
inner join dds.sl on (sl.id = ins1.sl_id)
inner join dds.ins_policy as ip on (ip.master_person_id = sl.master_person_id and sl.person_id = ip.person_id)
left join dds.nsi_f002 as f002 on (f002.id = ip.smo_id)
left join dds.nsi_o002 as no2 on (no2.id = f002.okato_id)
where sl.out_dt between ip.start_dt and ip.end_dt
    and ip.smo_id > 0
    and ip.insert_dttm = ins1.idate;

