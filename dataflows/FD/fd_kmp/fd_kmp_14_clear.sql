/*
   Витрина: Проект показателей для информационной панели "КЭМ"
   вкладка Достижение показателей
   Версия: 1
   Дата: 11.12.2023
   Автор: Каменев Д.В.
   Описание: Предварительная чистка данных из dma.kmp_indicator_mo_profil перед вставкой.
*/
delete from dma.kmp_indicator_mo_profil k
where k."period" = {{params.period_cd}}
    and k.region_filter = {{params.region_cd}}
;