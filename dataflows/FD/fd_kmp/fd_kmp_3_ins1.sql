/*
   Заполнение временных таблиц - Витрина: Проект показателей для информационной панели "КЭМ"
   вкладка Достижение показателей
   Версия: 2
   Дата: 06.12.2023
   Автор: Каменев Д.В.
   Описание: Выгружаем sl_id с максимальной датой вставки insert_dttm
*/
create table dma_calc.ins1_{{params.temp_suffix}} (
    sl_id int4 null,
    idate timestamp null
)
distributed by (sl_id);

insert into dma_calc.ins1_{{params.temp_suffix}} (
    sl_id,
    idate
)
select
    s.sl_id,
    max(i.insert_dttm) idate
from dma_calc.s_{{params.temp_suffix}} as s
inner join dds.sl on sl.region_cd = s.region_cd 
    and sl.period_cd = s.period_cd 
    and sl.id = s.sl_id
inner join dds.ins_policy as i on i.master_person_id = sl.master_person_id
where sl.out_dt between i.start_dt and i.end_dt and i.smo_id > 0
group by s.sl_id;