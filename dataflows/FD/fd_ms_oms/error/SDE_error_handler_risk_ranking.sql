/*
   Обработка ошибочных записей таблицы err_risk_ranking_fs
   Версия: 1
   Дата: 19.07.2024
   Автор: Богословский О.
   Изменения:
*/

set search_path to dma_pre_oms, dma_calc;

--- 1 - удаление из таблицы ошибок записей с ключом, который присутствует в соответствующих STAGE-таблице или факте

delete from err_risk_ranking_fs as e
 where exists (select 1
                 from w_risk_ranking_fs as s
                where s.predict_pd = e.predict_pd
                  and s.attach_snils_doctor = e.attach_snils_doctor
                  and s.det_flag = e.det_flag
                  and s.mo_cd = e.mo_cd);


delete from err_risk_ranking_fs as e
 where exists (select 1
                 from w_risk_ranking_f as f
                where f.period = e.predict_pd
                  and f.area_num = e.attach_snils_doctor
                  and f.det_flag = e.det_flag
                  and f.mo_cd = e.mo_cd);


--- 2 - удаление из таблицы ошибок дубликатов ключей (остается последняя по времени попавшая в STAGE-таблицу)

with wcte as
(
select predict_pd,
       attach_snils_doctor,
       det_flag,
       mo_cd,
       insert_dttm
  from (select predict_pd,
               attach_snils_doctor,
               det_flag,
               mo_cd,
               insert_dttm,
               row_number() over (partition by predict_pd, attach_snils_doctor, det_flag, mo_cd order by insert_dttm desc) as rn
          from err_risk_ranking_fs
       ) as t
 where t.rn > 1
)
delete from err_risk_ranking_fs as s
 using wcte
 where s.predict_pd = wcte.predict_pd
   and s.attach_snils_doctor = wcte.attach_snils_doctor
   and s.det_flag = wcte.det_flag
   and s.mo_cd = wcte.mo_cd
   and s.insert_dttm = wcte.insert_dttm;


--- 3 - перемещение всех записей из таблицы ошибок в STAGE-таблицу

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
   risk_id,
   insert_dttm,
   update_dttm
)
select predict_pd,
       attach_snils_doctor,
       det_flag,
       nsi_mo_id,
       mo_cd,
       ranking_date,
       rank_value,
       risk_class,
       risk_id,
       insert_dttm,
       update_dttm
  from err_risk_ranking_fs;


analyze w_risk_ranking_fs;


--- 4 - очистка таблицы ошибок

truncate table err_risk_ranking_fs;
