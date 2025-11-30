/*
   Удаление старых данных из таблицы dma.kmp_dashbord_gl_founder - по заданным параметрам
   Задача: KMP-2157
   Витрина: Проект показателей для информационной панели "КЭМ"
   Вкладка Достижение показателей 
   Версия: 4
   Дата: 11.12.2023
   Автор: Царапкин О.В.
*/

delete from dma.kmp_dashbord_gl_founder k
where k.period_cd = {{params.period_cd}}
    and k.region_cd = {{params.region_cd}}
;