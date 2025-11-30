/*
   Заполнение stage-таблицы фактов w_risk_ranking_fs - Организационные риски участков
   Версия: 1
   Дата: 18.07.2024
   Автор: Богословский О.
   Изменения:
*/

set search_path to dma_pre_oms, dma_calc;

truncate table w_risk_ranking_fs;

insert into w_risk_ranking_fs
(
   predict_pd,
   attach_snils_doctor,
   det_flag,
   nsi_mo_id,
   mo_cd,
   ranking_date,
   rank_value,
   risk_class,
   risk_id
)
select ranking_date::varchar(10) as predict_pd,
       coalesce(attach_snils_doctor, '0'),
       case
          when det_flag then 'Y'
          else 'N'
       end as det_flag,
       nsi_mo_id,
       mo_cd,
       ranking_date,
       rank_value,
       risk_class,
       id_risk as risk_id
  from ml.org_area_ranking
 where '{{params.cur_date_dds}}'::date = updated_at::date
   and ranking_date is not null
   and mo_cd is not null;


analyze w_risk_ranking_fs;
