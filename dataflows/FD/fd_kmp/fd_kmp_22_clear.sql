/*
   Витрина: Проект показателей для информационной панели "КЭМ"
   вкладка Достижение показателей
   Версия: 1
   Дата: 02.04.2024
   Автор: Каменев Д.В.
   Описание: Предварительная чистка данных из dma.kmp_defect_mo перед вставкой.
*/
delete from dma.kmp_defect_mo p
where p.region_cd = {{params.region_cd}}
    and p."period" = {{params.period_cd}}
;