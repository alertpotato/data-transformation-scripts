/*
   Таблица фактов прикрепления к МО - w_erzl_attached_f
   Версия: 1
   Дата: 16.05.2024
   Автор: Борисенко Ю.
   Изменение:
      версия: 2.0 - 17.05.2024 - Богословский О. - адаптация для работы в потоке
*/

set search_path to dma_pre_oms, dma_calc;


delete from w_erzl_attached_f
 where period = '{{params.period}}';


insert into w_erzl_attached_f
(
   period,
   master_person_id,
   mo_code,
   start_dt,
   end_dt
)
select tab.period,
       tab.mperson_id,
       tab.mo_code,
       tab.start_dt,
       tab.end_dt
  from (
        select att.period,
               per.mperson_id,
               att.mo_code,
               (date_trunc('month', att.period::date) - interval '1 month')::date as start_dt,
               (date_trunc('month', att.period::date) - interval '1 day')::date as end_dt,
               row_number () over (partition by att.oip, att.period order by snils_doctor desc nulls last, att.date_attach_b desc, att.mo_code desc) as rnn
          from w_erzl_attached_fs as att
               left join w_mperson_d as per on (att.oip = per.oip
                                            and att.day_dt between per.start_dt and per.end_dt)
         where att.mo_code is not null
           and att.area_type = '1'     -- Прикрепление к терапиии
           and att.attach_type = '1'   -- новые регионы не присылают тип прикрепления (1- подушевое, 2 - не подушевоеб 0 - не определено)
           and att.period = '{{params.period}}'
         order by att.oip,
                  att.period,
                  att.date_attach_b desc,
                  att.mo_code
       ) as tab
 where tab.rnn = 1
 order by tab.mperson_id,
          tab.period;


analyze w_erzl_attached_f;


---


--шаг 2
update w_erzl_attached_f as upd
   set start_dt = src.start_dt
  from (
        select mo.period,
               mo.master_person_id,
               mo.mo_code,
               lag(mo.end_dt::date + 1, 1, '2018-01-01'::date) over (partition by mo.master_person_id order by mo.end_dt) as start_dt
          from w_erzl_attached_f as mo
        order by 2, 4
       ) as src
 where upd.period = src.period
   and upd.master_person_id = src.master_person_id;

