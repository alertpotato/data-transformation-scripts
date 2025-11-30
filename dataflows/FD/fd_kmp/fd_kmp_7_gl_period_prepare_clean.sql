/*
   Витрина: Проект показателей для информационной панели "КЭМ"
   вкладка Достижение показателей
   Версия: 1
   Дата: 06.12.2023
   Автор: Каменев Д.В.
   Описание: Удаление предрасчетных таблиц dma_calc.kmp_nums0_tmp_ и dma_calc.kmp_nums1_tmp_ с динамическим наименованием
*/
drop table dma_calc.kmp_nums0_tmp_{{params.temp_suffix}};
drop table dma_calc.kmp_nums1_tmp_{{params.temp_suffix}};