/*
   Витрина: Проект показателей для информационной панели "КЭМ"
   вкладка Достижение показателей
   Версия: 1
   Дата: 29.02.2024
   Автор: Каменев Д.В.
   Описание: Предварительная чистка данных из dma.kmp_doly_sanctions_group_cd перед вставкой.
*/
delete from dma.kmp_doly_sanctions_group_cd k
where k.region_cd = {{params.region_cd}}
    and k.period_int = {{params.period_cd}}
;