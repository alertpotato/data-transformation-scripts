/*
   Заполнение вспомогательной таблицы w_nsi_v021_ds - Классификатор медицинских специальностей
   Версия: 1
   Дата: 17.10.2023
   Автор: Богословский О.
   Изменения:
      версия: 2.0 - 12.04.2024 - Богословский О. - переход на инкрементальное обновление
*/

set search_path to dma_pre_oms, dma_calc;

truncate table w_nsi_v021_ds;

insert into w_nsi_v021_ds
(
	id,
	business_key,
	specialty_name,
	position_name,
	position_cd,
	start_dt,
	end_dt
)
select id,
       b_id,
       name,
       postname,
       idpost_mz,
       start_dt,
       end_dt
  from dds.nsi_v021
 where '{{params.cur_date_dds}}'::date between start_dt and end_dt
 order by id;
