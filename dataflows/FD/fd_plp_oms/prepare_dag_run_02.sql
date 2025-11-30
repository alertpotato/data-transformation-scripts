/*
   Подготовка таблиц для работы DAG в схеме dma_lek (часть 2)
   Версия: 4
   Дата: 28.11.2023
   Автор: Богословский О.
   Изменения:
      версия: 5.0 - 22.01.2024 - Богословский О. - добавлена таблица piton_ppls_statistic_grp_code_df
      версия: 6.0 - 07.02.2024 - Борисенко Ю. - KMP-2652 -заменить npolis на master_person_id
      версия: 7.0 - 04.06.2024 - Борисенко Ю. - Добавлена таблица ppls_anthropometric_params, поле piton_ppls_ppls_forecast.sl_id
      версия: 8.0 - 13.06.2024 - Богословский О - исправлено определение поля piton_ppls_onk_rez_length.insert_dttm
      версия: 9.0 - 26.06.2024 - Борисенко Ю. - KMP-3739 - Изменить шаги потока fd_plp_oms
*/

set search_path to dma_lek;

/*
drop table if exists piton_ppls_df;
drop table if exists piton_ppls_dfg;
drop table if exists piton_ppls_dfgg;
drop table if exists piton_ppls_rez_count;
drop table if exists piton_ppls_dfg_transition;
drop table if exists piton_ppls_df_et;
drop table if exists piton_ppls_onk_plan_dose;
drop table if exists piton_ppls_onk_rez_length;
drop table if exists piton_ppls_ptp;
drop table if exists piton_ppls_future_df;
drop table if exists piton_ppls_future_df_transition;
drop table if exists piton_ppls_future_df_transition_sheme;
drop table if exists piton_ppls_future_df_transition_final;
drop table if exists piton_ppls_new_patient;
drop table if exists piton_ppls_new_patient_shema;
drop table if exists piton_ppls_new_patient_shema_day;
drop table if exists piton_ppls_new_patient_shema_first;
drop table if exists piton_ppls_ppls_forecast;
drop table if exists piton_ppls_ppls_forecast_prices_pac;
drop table if exists piton_ppls_statistic_ds_df;
drop table if exists piton_ppls_statistic_hosp_ds_df;
drop table if exists piton_stat_death_df;
drop table if exists plp_dz_comb;
drop table if exists piton_ppls_statistic_hosp_ds_pac;
drop table if exists piton_ppls_statistic_grp_code_df;
drop table if exists ppls_anthropometric_params;
drop table if exists piton_ppls_newbie_df_transition;
drop table if exists piton_ppls_newbie_df_transition_sheme;
drop table if exists piton_ppls_newbie_df_transition_final;
*/


---


create table piton_ppls_df (
   id                   bigint               null,
   region_cd            integer              null,
   ds                   text                 null,
   grp_code             text                 null,
   master_person_id     bigint               null,
   cycle_sh             text                 null,
   in_dt                date                 null,
   sl_id                numeric(38,0)        null,
   out_dt_max           date                 null,
   wei                  numeric(4,1)         null,
   hei                  numeric(3,0)         null,
   bsa                  numeric(3,2)         null,
   usl_ok_cd            integer              null,
   death_dt             date                 null,
   is_valid             boolean              null,
   insert_dttm          timestamp            not null default localtimestamp
);

comment on table piton_ppls_df is 'ППЛП — Начальная выборка для дальнейших расчетов';
comment on column piton_ppls_df.id is 'Идентификатор. Источник plp_dds_treatment';
comment on column piton_ppls_df.region_cd is 'Код территориального ФОМС';
comment on column piton_ppls_df.ds is 'Диагноз основной (рубрика)';
comment on column piton_ppls_df.grp_code is 'Код клинического сегмента (группы) пациента. Источник plp_dds_treatment';
comment on column piton_ppls_df.master_person_id is 'Идентификатор личности. Соответствует master_person_id из plp_dds_treatment';
comment on column piton_ppls_df.cycle_sh is 'Схема полного цикла. Код схемы в текущей версии модели';
comment on column piton_ppls_df.in_dt is 'Дата начала лечения';
comment on column piton_ppls_df.sl_id is 'Идентификатор случая dds.sl.id';
comment on column piton_ppls_df.out_dt_max is 'Дата окончания лечения';
comment on column piton_ppls_df.wei is 'Масса тела пациента (кг)';
comment on column piton_ppls_df.hei is 'Рост пациента (см)';
comment on column piton_ppls_df.bsa is 'Площадь поверхности тела пациента (м2)';
comment on column piton_ppls_df.usl_ok_cd is 'Код условий оказания медицинской помощи по справочнику V006';
comment on column piton_ppls_df.death_dt is 'Дата смерти';
comment on column piton_ppls_df.is_valid is 'Флаг соответствия лечения клиническим рекомендациям (по схеме и диагнозу)';
comment on column piton_ppls_df.insert_dttm is 'Дата создания записи';


/*==============================================================*/
/* Table: piton_ppls_df_et                                      */
/*==============================================================*/
create table piton_ppls_df_et (
   a_grp                text                 null,
   sh_code              text                 null,
   cycle_num            integer              null,
   insert_dttm          timestamp            not null default localtimestamp
);

comment on table piton_ppls_df_et is 'ППЛП — Эталон длительности схем (количество повторений) по синтетическим группам пациентов.';
comment on column piton_ppls_df_et.a_grp is 'Код клинического сегмента (группы) пациента';
comment on column piton_ppls_df_et.sh_code is 'Схема ПОЛТ полного цикла в соответствии с КР';
comment on column piton_ppls_df_et.cycle_num is 'Число циклов применения схемы ПОЛТ';
comment on column piton_ppls_df_et.insert_dttm is 'Штамп времени вставки записи';


/*==============================================================*/
/* Table: piton_ppls_dfg                                        */
/*==============================================================*/
create table piton_ppls_dfg (
   region_cd            integer              null,
   ds                   text                 null,
   grp_code             text                 null,
   master_person_id     bigint               null,
   cycle_sh             text                 null,
   out_dt_max           date                 null,
   death_dt             date                 null,
   qty_sheme            bigint               null,
   rank_sheme           bigint               null,
   insert_dttm          timestamp            not null default localtimestamp
);

comment on table piton_ppls_dfg is 'ППЛП — Таблица последовательности цепочек лечения пациентов, продолжающих ХТ';
comment on column piton_ppls_dfg.region_cd is 'Код территориального ФОМС';
comment on column piton_ppls_dfg.ds is 'Диагноз основной (рубрика)';
comment on column piton_ppls_dfg.grp_code is 'Код клинического сегмента (группы) пациента. Источник plp_dds_treatment';
comment on column piton_ppls_dfg.master_person_id is 'Идентификатор личности. Соответствует master_person_id из plp_dds_treatment';
comment on column piton_ppls_dfg.cycle_sh is 'Схема полного цикла. Код схемы в текущей версии модели из plp_dds_treatment';
comment on column piton_ppls_dfg.out_dt_max is 'Дата окончания лечения';
comment on column piton_ppls_dfg.death_dt is 'Дата смерти';
comment on column piton_ppls_dfg.qty_sheme is 'Число циклов схемы ПОЛТ у пациента';
comment on column piton_ppls_dfg.rank_sheme is 'Последовательность циклов схемы ПОЛТ у пациента';
comment on column piton_ppls_dfg.insert_dttm is 'Штамп времени вставки записи';


/*==============================================================*/
/* Table: piton_ppls_dfg_transition                             */
/*==============================================================*/
create table piton_ppls_dfg_transition (
   region_cd            integer              null,
   ds                   text                 null,
   grp_code             text                 null,
   qty_patient_first    numeric              null,
   qty_patient_second   numeric              null,
   sheme_share_segment  numeric              null,
   insert_dttm          timestamp            not null default localtimestamp
);

comment on table piton_ppls_dfg_transition is 'ППЛП — Статистические данные - Доля переходящих пациентов с первой на вторую схему';
comment on column piton_ppls_dfg_transition.region_cd is 'Код территориального ФОМС';
comment on column piton_ppls_dfg_transition.ds is 'Диагноз основной (рубрика)';
comment on column piton_ppls_dfg_transition.grp_code is 'Код клинического сегмента (группы) пациента. Источник plp_dds_treatment';
comment on column piton_ppls_dfg_transition.qty_patient_first is 'Число пациентов с определённой первой схемой ПОЛТ';
comment on column piton_ppls_dfg_transition.qty_patient_second is 'Число пациентов с определённой второй схемой ПОЛТ';
comment on column piton_ppls_dfg_transition.sheme_share_segment is 'Доля пациентов, переходящих с первой на вторую схемы';
comment on column piton_ppls_dfg_transition.insert_dttm is 'Штамп времени вставки записи';


/*==============================================================*/
/* Table: piton_ppls_dfgg                                       */
/*==============================================================*/
create table piton_ppls_dfgg (
   region_cd            integer              null,
   grp_code             text                 null,
   ds                   text                 null,
   cycle_sh             text                 null,
   qty_sheme_first      numeric              null,
   qty_sheme_avg_first  numeric              null,
   qty_patient_first    bigint               null,
   qty_sheme_second     numeric              null,
   qty_sheme_avg_second numeric              null,
   qty_patient_second   bigint               null,
   insert_dttm          timestamp            not null default localtimestamp
);

comment on table piton_ppls_dfgg is 'ППЛП - Распределение первых и вторых схем лечения пациентов, продолжающих ХТ';
comment on column piton_ppls_dfgg.region_cd is 'Код территориального ФОМС';
comment on column piton_ppls_dfgg.grp_code is 'Код клинического сегмента (группы) пациента. Источник plp_dds_treatment';
comment on column piton_ppls_dfgg.ds is 'Диагноз основной (рубрика)';
comment on column piton_ppls_dfgg.cycle_sh is 'Схема полного цикла. Код схемы в текущей версии модели из plp_dds_treatment';
comment on column piton_ppls_dfgg.qty_sheme_first is 'Число циклов применения первой схемы у пациентов';
comment on column piton_ppls_dfgg.qty_sheme_avg_first is 'Среднее количество циклов применения первой схемы';
comment on column piton_ppls_dfgg.qty_patient_first is 'Число пациентов с определённой первой схемой ПОЛТ';
comment on column piton_ppls_dfgg.qty_sheme_second is 'Число циклов применения второй схемы у пациентов';
comment on column piton_ppls_dfgg.qty_sheme_avg_second is 'Среднее количество циклов применения второй схемы';
comment on column piton_ppls_dfgg.qty_patient_second is 'Число пациентов с определённой второй схемой ПОЛТ';
comment on column piton_ppls_dfgg.insert_dttm is 'Штамп времени вставки записи';


/*==============================================================*/
/* Table: piton_ppls_future_df                                  */
/*==============================================================*/
create table piton_ppls_future_df (
   region_cd            integer              null,
   grp_code             text                 null,
   ds                   text                 null,
   master_person_id     bigint               null,
   cycle_sh             text                 null,
   start_date           date                 null,
   out_dt_max           date                 null,
   i                    numeric              null,
   d                    integer              null,
   insert_dttm          timestamp            not null default localtimestamp
);


/*==============================================================*/
/* Table: piton_ppls_future_df_transition                       */
/*==============================================================*/
create table piton_ppls_future_df_transition (
   region_cd            integer              null,
   grp_code             text                 null,
   ds                   text                 null,
   master_person_id     bigint               null,
   future_start_date_first_sheme date        null,
   rn                   bigint               null,
   qty_patient_long     numeric              null,
   insert_dttm          timestamp            not null default localtimestamp
);

/*==============================================================*/
/* Table: piton_ppls_future_df_transition_final                 */
/*==============================================================*/
create table piton_ppls_future_df_transition_final (
   region_cd            integer              null,
   grp_code             text                 null,
   ds                   text                 null,
   master_person_id     bigint               null,
   future_start_date_second_sheme date       null,
   cycle_sh             text                 null,
   i                    numeric              null,
   d                    integer              null,
   insert_dttm          timestamp            not null default localtimestamp
);

/*==============================================================*/
/* Table: piton_ppls_future_df_transition_sheme                 */
/*==============================================================*/
create table piton_ppls_future_df_transition_sheme (
   region_cd            integer              null,
   grp_code             text                 null,
   ds                   text                 null,
   master_person_id     bigint               null,
   future_start_date_first_sheme date        null,
   cycle_sh             text                 null,
   qty                  integer              null,
   insert_dttm          timestamp            not null default localtimestamp
);


/*==============================================================*/
/* Table: piton_ppls_new_patient                                */
/*==============================================================*/
create table piton_ppls_new_patient (
   region_cd            integer              null,
   ds                   text                 null,
   grp_code             text                 null,
   interval_month       double precision     null,
   qty_new_patient      double precision     null,
   insert_dttm          timestamp            not null default localtimestamp
);

comment on table piton_ppls_new_patient is 'ППЛП  — количество новых пациентов по регионам и синтетическим группам';
comment on column piton_ppls_new_patient.region_cd is 'Код территориального ФОМС';
comment on column piton_ppls_new_patient.ds is 'Диагноз основной (рубрика)';
comment on column piton_ppls_new_patient.grp_code is 'Код клинического сегмента (группы) пациента';
comment on column piton_ppls_new_patient.interval_month is 'Интервал, месяцы';
comment on column piton_ppls_new_patient.qty_new_patient is 'Количество пациентов в регионе по клиническим сегментам';
comment on column piton_ppls_new_patient.insert_dttm is 'Штамп времени вставки записи';


/*==============================================================*/
/* Table: piton_ppls_new_patient_shema                          */
/*==============================================================*/
create table piton_ppls_new_patient_shema (
   region_cd            integer              null,
   ds                   text                 null,
   grp_code             text                 null,
   cycle_sh             text                 null,
   qty_new_patient_sheme double precision    null,
   i                    numeric              null,
   d                    integer              null,
   future_start_date_first_sheme date        null,
   qty_new_patient_sheme_death double precision     null,
   i_death              numeric              null,
   insert_dttm          timestamp            not null default localtimestamp
);

comment on table piton_ppls_new_patient_shema is 'ППЛП - количество новых пациентов по регионам и синтетическим группам с распределением по схемам (+ количество циклов)';
comment on column piton_ppls_new_patient_shema.region_cd is 'Код территориального ФОМС';
comment on column piton_ppls_new_patient_shema.ds is 'Диагноз основной (рубрика)';
comment on column piton_ppls_new_patient_shema.grp_code is 'Код клинического сегмента (группы) пациента';
comment on column piton_ppls_new_patient_shema.cycle_sh is 'Схема полного цикла. Код схемы в текущей версии в соответствии с V024';
comment on column piton_ppls_new_patient_shema.qty_new_patient_sheme is 'Распределение по схемам ddth';
comment on column piton_ppls_new_patient_shema.i is 'Количество циклов ПОЛТ, назначаемых пациенту в прогнозируемом периоде';
comment on column piton_ppls_new_patient_shema.d is 'Продолжительность одного цикла схемы ПОЛТ';
comment on column piton_ppls_new_patient_shema.future_start_date_first_sheme is 'Дата отсчета нового цикла первой схемы ПОЛТ';
comment on column piton_ppls_new_patient_shema.qty_new_patient_sheme_death is 'Распределение умерших новых пациентов';
comment on column piton_ppls_new_patient_shema.i_death is 'Количество циклов ПОЛТ, назначаемых пациенту в прогнозируемом периоде до смерти';
comment on column piton_ppls_new_patient_shema.insert_dttm is 'Штамп времени вставки записи';


/*==============================================================*/
/* Table: piton_ppls_new_patient_shema_day                      */
/*==============================================================*/
create table piton_ppls_new_patient_shema_day (
   master_person_id     varchar(50)          null,
   rn                   integer              null,
   region_cd            integer              null,
   ds                   text                 null,
   grp_code             text                 null,
   cycle_sh             text                 null,
   future_start_date_first_sheme timestamp   null,
   minute_all           integer              null,
   qty_new              double precision     null,
   interval_minute      double precision     null,
   insert_dttm          timestamp            not null default localtimestamp
);

comment on table piton_ppls_new_patient_shema_day is 'ППЛП - расчет распределения пациентов по датам (дата применения)';
comment on column piton_ppls_new_patient_shema_day.master_person_id is 'Идентификатор личности пациента';
comment on column piton_ppls_new_patient_shema_day.rn is 'Ранг';
comment on column piton_ppls_new_patient_shema_day.region_cd is 'Код территориального ФОМС';
comment on column piton_ppls_new_patient_shema_day.ds is 'Диагноз основной (рубрика)';
comment on column piton_ppls_new_patient_shema_day.grp_code is 'Код клинического сегмента (группы) пациента';
comment on column piton_ppls_new_patient_shema_day.cycle_sh is 'Схема полного цикла. Код схемы в текущей версии в соответствии с V024';
comment on column piton_ppls_new_patient_shema_day.future_start_date_first_sheme is 'Дата отсчета нового цикла первой схемы ПОЛТ';
comment on column piton_ppls_new_patient_shema_day.minute_all is 'Количество дней планирования будущего';
comment on column piton_ppls_new_patient_shema_day.qty_new is 'Количество применений в группе';
comment on column piton_ppls_new_patient_shema_day.interval_minute is '1';
comment on column piton_ppls_new_patient_shema_day.insert_dttm is 'Штамп времени вставки записи';


/*==============================================================*/
/* Table: piton_ppls_new_patient_shema_first                    */
/*==============================================================*/
create table piton_ppls_new_patient_shema_first (
   master_person_id     varchar(50)          null,
   region_cd            integer              null,
   ds                   text                 null,
   grp_code             text                 null,
   cycle_sh             text                 null,
   rn                   integer              null,
   loading_inj_flg      integer              null,
   future_start_date_first_sheme timestamp   null,
   i                    numeric              null,
   d                    integer              null,
   insert_dttm          timestamp            not null default localtimestamp
);

/*==============================================================*/
/* Table: piton_ppls_onk_plan_dose                              */
/*==============================================================*/
create table piton_ppls_onk_plan_dose (
   year_sh              text                 null,
   code_sh              text                 null,
   dur_sh               integer              null,
   insert_dttm          timestamp            not null default localtimestamp
);

comment on table piton_ppls_onk_plan_dose is 'ППЛП — Нормы длительности промежутка между случаями применения схемы';
comment on column piton_ppls_onk_plan_dose.year_sh is 'Год действия схемы лекарственной терапии';
comment on column piton_ppls_onk_plan_dose.code_sh is 'Код схемы ПОЛТ';
comment on column piton_ppls_onk_plan_dose.dur_sh is 'Продолжительность одного цикла схемы ПОЛТ';
comment on column piton_ppls_onk_plan_dose.insert_dttm is 'Штамп времени вставки записи';


/*==============================================================*/
/* Table: piton_ppls_onk_rez_length                             */
/*==============================================================*/
create table piton_ppls_onk_rez_length (
   region_cd            integer              null,
   ds                   text                 null,
   grp_code             text                 null,
   cycle_sh             text                 null,
   cycle_num_first      numeric              null,
   cycle_num_second     numeric              null,
   insert_dttm          timestamp            not null default localtimestamp
);

comment on table piton_ppls_onk_rez_length is 'ППЛП — Длительности схем по группам с учетом эталона piton_ppls_gt_et';
comment on column piton_ppls_onk_rez_length.region_cd is 'Код территориального ФОМС';
comment on column piton_ppls_onk_rez_length.ds is 'Диагноз основной (рубрика)';
comment on column piton_ppls_onk_rez_length.grp_code is 'Код клинического сегмента (группы) пациента';
comment on column piton_ppls_onk_rez_length.cycle_sh is 'Схема полного цикла. Код схемы в текущей версии в соответствии с V024';
comment on column piton_ppls_onk_rez_length.cycle_num_first is 'Число циклов применения первой схемы ПОЛТ';
comment on column piton_ppls_onk_rez_length.cycle_num_second is 'Число циклов применения второй схемы ПОЛТ';
comment on column piton_ppls_onk_rez_length.insert_dttm is 'Штамп времени вставки записи';


/*==============================================================*/
/* Table: piton_ppls_ppls_forecast                              */
/*==============================================================*/
create table piton_ppls_ppls_forecast (
   src                  text                 null,
   region_cd            integer              null,
   ds                   text                 null,
   grp_code             text                 null,
   master_person_id     varchar(50)          null,
   cycle_sh             text                 null,
   start_date           timestamp            null,
   code_sh              text                 null,
   ed_izm               text                 null,
   regnum               text                 null,
   mnn                  text                 null,
   daily_dose_max       numeric(14,7)        null,
   loading_dose         integer              null,
   loading_inj_flg      integer              null,
   qty_inj_all          integer              null,
   qty_inj_no_loading_dose integer           null,
   wei                  numeric              null,
   bsa                  numeric              null,
   dose_all_mlg         double precision     null,
   price_1ed_median     numeric(17,3)        null,
   cost_all_mlg         numeric(17,3)        null,
   route_adm            varchar(1000)        null,
   sl_id                bigint               null,
   insert_dttm          timestamp            not null default localtimestamp
);

comment on table piton_ppls_ppls_forecast is 'ППЛП — Персональный расчет потребления ЛП в мг';
comment on column piton_ppls_ppls_forecast.src is 'Эпоха (1 - Пациенты ХТ (факт), 2 - Пациенты, продолжающие ХТ, 3 - Пациенты, продолжающие ХТ, переход, 4 - Пациенты ХТ (прогноз) )';
comment on column piton_ppls_ppls_forecast.region_cd is 'Регион';
comment on column piton_ppls_ppls_forecast.ds is 'Нозология';
comment on column piton_ppls_ppls_forecast.grp_code is 'Синтетическая группа пациентов';
comment on column piton_ppls_ppls_forecast.master_person_id is 'Идентификатор пациента';
comment on column piton_ppls_ppls_forecast.cycle_sh is 'Схема лечения';
comment on column piton_ppls_ppls_forecast.start_date is 'Дата окончания случая';
comment on column piton_ppls_ppls_forecast.code_sh is 'Примененная схема';
comment on column piton_ppls_ppls_forecast.ed_izm is 'Единицы назначения';
comment on column piton_ppls_ppls_forecast.regnum is 'Идентификатор ЛП ссылка на словарь';
comment on column piton_ppls_ppls_forecast.mnn is 'Международное непатентованное наименование (МНН)';
comment on column piton_ppls_ppls_forecast.daily_dose_max is 'Суточная доза в день введения в цикле (MAX)';
comment on column piton_ppls_ppls_forecast.loading_dose is 'Нагрузочная доза';
comment on column piton_ppls_ppls_forecast.loading_inj_flg is 'флаг первого применения (введения) первой схемой для пациента. цикл (схемы) -> Nслучай -> Nвведение';
comment on column piton_ppls_ppls_forecast.qty_inj_all is 'Количество введений в случае по справочнику';
comment on column piton_ppls_ppls_forecast.qty_inj_no_loading_dose is 'Количество введений без нагрузочной дозы';
comment on column piton_ppls_ppls_forecast.wei is 'Вес пациента. При отсутствии заполняется константой';
comment on column piton_ppls_ppls_forecast.bsa is 'Площадь поверхности тела пациента. При отсутствии заполняется константой';
comment on column piton_ppls_ppls_forecast.dose_all_mlg is 'использование препарата при введении в миллиграммах';
comment on column piton_ppls_ppls_forecast.price_1ed_median is 'Медианная стоимость мг среди данного МНН';
comment on column piton_ppls_ppls_forecast.cost_all_mlg is 'Стоимость затраченного препарата';
comment on column piton_ppls_ppls_forecast.route_adm is 'Путь введения';
comment on column piton_ppls_ppls_forecast.insert_dttm is 'Штамп времени вставки записи';
comment on column piton_ppls_ppls_forecast.sl_id is 'Идентификатор случая';


/*==============================================================*/
/* Table: piton_ppls_ppls_forecast_prices_pac                   */
/*==============================================================*/
create table piton_ppls_ppls_forecast_prices_pac (
   day_dt_forecast      date                 null,
   src                  text                 null,
   smo_region_cd        integer              null,
   ds                   text                 null,
   grp_code             text                 null,
   master_person_id     varchar(50)          null,
   cycle_sh             text                 null,
   start_date           date                 null,
   price_reg_dt         date                 null,
   manufacturer_country_name varchar(600)    null,
   manufacturer_name    varchar(600)         null,
   regnum               text                 null,
   mnn                  text                 null,
   mnn_in_unit          numeric(17,3)        null,
   dose_all_mlg         double precision     null,
   price_one_dose       numeric(17,3)        null,
   lek_form_norm_name   varchar(2000)        null,
   qty_active_substance real                 null,
   volime_active_substance varchar           null,
   dose_mlg             bigint               null,
   dose_in_mlg          bigint               null,
   dose_remained_mlg    bigint               null,
   in_pak               bigint               null,
   in_pak_mlg           bigint               null,
   price_dose           numeric(17,3)        null,
   min_price_dose_flg   varchar(1)           null,
   sl_id                bigint               null,
   id_prices            integer              null,
   usl_ok_cd            bigint               null,
   is_valid             boolean              null,
   insert_dttm          timestamp            not null default localtimestamp
);

comment on table piton_ppls_ppls_forecast_prices_pac is 'ППЛП — Персональный расчет потребления ЛП в мг — распределение упаковок';
comment on column piton_ppls_ppls_forecast_prices_pac.day_dt_forecast is 'Дата начала прогнозируемого периода';
comment on column piton_ppls_ppls_forecast_prices_pac.src is 'Источник пациента';
comment on column piton_ppls_ppls_forecast_prices_pac.smo_region_cd is 'Регион';
comment on column piton_ppls_ppls_forecast_prices_pac.ds is 'Диагноз';
comment on column piton_ppls_ppls_forecast_prices_pac.grp_code is 'Синтетическая группа онко-пациентов';
comment on column piton_ppls_ppls_forecast_prices_pac.master_person_id is 'Пациент';
comment on column piton_ppls_ppls_forecast_prices_pac.cycle_sh is 'Схема лечения';
comment on column piton_ppls_ppls_forecast_prices_pac.start_date is 'Дата введения (случая)';
comment on column piton_ppls_ppls_forecast_prices_pac.price_reg_dt is 'Дата регистрации предельной отпускной цены';
comment on column piton_ppls_ppls_forecast_prices_pac.manufacturer_country_name is 'Наименование страны производителя';
comment on column piton_ppls_ppls_forecast_prices_pac.manufacturer_name is 'Наименование производителя готовой лекарственной формы';
comment on column piton_ppls_ppls_forecast_prices_pac.regnum is 'Регистрационный номер МНН';
comment on column piton_ppls_ppls_forecast_prices_pac.mnn is 'Нормализованное международное непатентованное наименование (химическое, группировочное) на русском языке';
comment on column piton_ppls_ppls_forecast_prices_pac.mnn_in_unit is 'Количество действующего вещества в единице потребления (таблетке, флаконе и т.д.)';
comment on column piton_ppls_ppls_forecast_prices_pac.dose_all_mlg is 'Доза ЛП, требуется ввести пациенту ЛП (всего)';
comment on column piton_ppls_ppls_forecast_prices_pac.price_one_dose is 'Расчет цены на 1 единицу объема.';
comment on column piton_ppls_ppls_forecast_prices_pac.lek_form_norm_name is 'Наименование лекарственной формы';
comment on column piton_ppls_ppls_forecast_prices_pac.qty_active_substance is 'Кол-во действующего вещества';
comment on column piton_ppls_ppls_forecast_prices_pac.volime_active_substance is 'Объем действующего вещества';
comment on column piton_ppls_ppls_forecast_prices_pac.dose_mlg is 'Доза ЛП, требуется ввести пациенту ЛП (всего) к удалению';
comment on column piton_ppls_ppls_forecast_prices_pac.dose_in_mlg is 'Ввели мг';
comment on column piton_ppls_ppls_forecast_prices_pac.dose_remained_mlg is 'Осталось ввести';
comment on column piton_ppls_ppls_forecast_prices_pac.in_pak is 'Количество использованных упаковок';
comment on column piton_ppls_ppls_forecast_prices_pac.in_pak_mlg is 'Ввели мг из упаковки';
comment on column piton_ppls_ppls_forecast_prices_pac.price_dose is 'Цена использованных упаковок ЛП';
comment on column piton_ppls_ppls_forecast_prices_pac.min_price_dose_flg is 'Флаг определения производителя с минимальной ценой упаковок';
comment on column piton_ppls_ppls_forecast_prices_pac.sl_id is 'Идентификатор случая';
comment on column piton_ppls_ppls_forecast_prices_pac.id_prices is 'Идентификатор записи esklp_prices';
comment on column piton_ppls_ppls_forecast_prices_pac.usl_ok_cd is 'Код условий оказания (V006)';
comment on column piton_ppls_ppls_forecast_prices_pac.is_valid is 'Флаг соответствия лечения клиническим рекомендациям (по схеме и диагнозу)';
comment on column piton_ppls_ppls_forecast_prices_pac.insert_dttm is 'Дата создания записи';


/*==============================================================*/
/* Table: piton_ppls_ptp                                        */
/*==============================================================*/
create table piton_ppls_ptp (
   region_cd            integer              null,
   grp_code             text                 null,
   ds                   text                 null,
   master_person_id     bigint               null,
   cycle_sh             text                 null,
   out_dt_max           date                 null,
   stat_cycle_num_first numeric              null,
   stat_cycle_num_second numeric             null,
   dur_sh               integer              null,
   qty_sheme_first      numeric              null,
   qty_sheme_second     numeric              null,
   insert_dttm          timestamp            not null default localtimestamp
);

comment on table piton_ppls_ptp is 'ППЛП — Пациенты ХТ (факт), которые не закончили лечение первой схемой';
comment on column piton_ppls_ptp.region_cd is 'Регион';
comment on column piton_ppls_ptp.grp_code is 'Синтетическая группа пациентов';
comment on column piton_ppls_ptp.ds is 'Диагноз основной (рубрика)';
comment on column piton_ppls_ptp.master_person_id is 'Пациент';
comment on column piton_ppls_ptp.cycle_sh is 'Схема лечения';
comment on column piton_ppls_ptp.out_dt_max is 'Последняя дата окончания случая в цепочке схем лечения';
comment on column piton_ppls_ptp.stat_cycle_num_first is 'Статистика (среденее число) первых схем';
comment on column piton_ppls_ptp.stat_cycle_num_second is 'Статистика (среденее число) вторых схем';
comment on column piton_ppls_ptp.dur_sh is 'количество инъекций в цикле (норма или факт если нет нормы)';
comment on column piton_ppls_ptp.qty_sheme_first is 'Кол-во циклов первой схемы';
comment on column piton_ppls_ptp.qty_sheme_second is 'Кол-во циклов второй схемы';
comment on column piton_ppls_ptp.insert_dttm is 'Штамп времени вставки записи';


/*==============================================================*/
/* Table: piton_ppls_rez_count                                  */
/*==============================================================*/
create table piton_ppls_rez_count (
   region_cd            integer              null,
   ds                   text                 null,
   grp_code             text                 null,
   cycle_sh             text                 null,
   qty_sheme_first      bigint               null,
   qty_sheme_first_all  numeric              null,
   pr_sheme_first       numeric              null,
   qty_sheme_second     bigint               null,
   qty_sheme_second_all numeric              null,
   pr_sheme_second      numeric              null,
   insert_dttm          timestamp            not null default localtimestamp
);

comment on table piton_ppls_rez_count is 'ППЛП — Статистика количества пациентов с делением схем на первая\вторая схема применения';
comment on column piton_ppls_rez_count.region_cd is 'Регион';
comment on column piton_ppls_rez_count.ds is 'Диагноз основной (рубрика)';
comment on column piton_ppls_rez_count.grp_code is 'Синтетическая группа пациентов';
comment on column piton_ppls_rez_count.cycle_sh is 'Схема лечения';
comment on column piton_ppls_rez_count.qty_sheme_first is 'Число пациентов пролеченных первой схемой';
comment on column piton_ppls_rez_count.qty_sheme_first_all is 'Число пациентов пролеченных первой схемой в группе';
comment on column piton_ppls_rez_count.pr_sheme_first is 'Доля пациентов пролеченных первой схемой от таковых в группе';
comment on column piton_ppls_rez_count.qty_sheme_second is 'Число пациентов пролеченных второй схемой';
comment on column piton_ppls_rez_count.qty_sheme_second_all is 'Число пациентов пролеченных второй схемой в группе';
comment on column piton_ppls_rez_count.pr_sheme_second is 'Доля пациентов пролеченных второй схемой от таковых в группе';
comment on column piton_ppls_rez_count.insert_dttm is 'Штамп времени вставки записи';


/*==============================================================*/
/* Table: piton_ppls_statistic_ds_df                            */
/*==============================================================*/
create table piton_ppls_statistic_ds_df (
   region_cd            integer              null,
   ds                   text                 null,
   min_out_dt           date                 null,
   max_out_dt           date                 null,
   interval_month_old   double precision     null,
   interval_month_future double precision    null,
   qty_patient          bigint               null,
   insert_dttm          timestamp            not null default localtimestamp
);

comment on table piton_ppls_statistic_ds_df is 'ППЛП — статистика количество месяцев в исcледуемом периоде по группе';
comment on column piton_ppls_statistic_ds_df.region_cd is 'Регион';
comment on column piton_ppls_statistic_ds_df.ds is 'Нозология';
comment on column piton_ppls_statistic_ds_df.min_out_dt is 'Начало данных';
comment on column piton_ppls_statistic_ds_df.max_out_dt is 'Окончание данных';
comment on column piton_ppls_statistic_ds_df.interval_month_old is 'Количество месяцев с данными в исследуемом периоде';
comment on column piton_ppls_statistic_ds_df.interval_month_future is 'Количество планируемых месяцев в прогнозируемом периоде';
comment on column piton_ppls_statistic_ds_df.qty_patient is 'Количество пациентов';
comment on column piton_ppls_statistic_ds_df.insert_dttm is 'Дата создания записи';


/*==============================================================*/
/* Table: piton_stat_death_df                                   */
/*==============================================================*/
create table piton_stat_death_df (
   region_cd            integer              null,
   ds                   text                 null,
   grp_code             text                 null,
   cycle_sh             text                 null,
   qty_patient          bigint               null,
   qty_patient_death    bigint               null,
   q_patient_death      numeric              null,
   qty_cycle_sh_death   bigint               null,
   avg_cycle_sh_death   numeric              null,
   insert_dttm          timestamp            not null default localtimestamp
);

comment on table piton_stat_death_df is 'ППЛП — статистика умерших';
comment on column piton_stat_death_df.region_cd is 'Код территориального ФОМС';
comment on column piton_stat_death_df.ds is 'Диагноз основной (рубрика)';
comment on column piton_stat_death_df.grp_code is 'Код клинического сегмента (группы) пациента. Источник plp_dds_treatment';
comment on column piton_stat_death_df.cycle_sh is 'Код схемы полного цикла лечения, в текущей версии модели';
comment on column piton_stat_death_df.qty_patient is 'Количество пациентов';
comment on column piton_stat_death_df.qty_patient_death is 'Количество умерших пациентов';
comment on column piton_stat_death_df.q_patient_death is 'Доля умерших';
comment on column piton_stat_death_df.qty_cycle_sh_death is 'Количество применения схем умерших пациентов';
comment on column piton_stat_death_df.avg_cycle_sh_death is 'Среднее кол-во применений схем у умерших пациентов';
comment on column piton_stat_death_df.insert_dttm is 'Дата создания записи';

/*==============================================================*/
/* Table: piton_ppls_statistic_hosp_ds_df                       */
/*==============================================================*/
create table piton_ppls_statistic_hosp_ds_df (
   region_cd            integer              null,
   ds                   text                 null,
   grp_code             text                 null,
   cycle_sh             text                 null,
   qty_all              bigint               null,
   qty_full_hosp        bigint               null,
   qty_day_hosp         bigint               null,
   pr_full_hospital     numeric              null,
   pr_day_hospital      numeric              null,
   insert_dttm          timestamp            not null default localtimestamp
);

comment on table piton_ppls_statistic_hosp_ds_df is 'ППЛП — статистика стационара по региону и группе';
comment on column piton_ppls_statistic_hosp_ds_df.region_cd is 'Регион';
comment on column piton_ppls_statistic_hosp_ds_df.ds is 'Диагноз основной (рубрика)';
comment on column piton_ppls_statistic_hosp_ds_df.grp_code is 'Синтетическая группа пациентов';
comment on column piton_ppls_statistic_hosp_ds_df.cycle_sh is 'Схема лечения';
comment on column piton_ppls_statistic_hosp_ds_df.qty_all is 'Количество случаев всего';
comment on column piton_ppls_statistic_hosp_ds_df.qty_full_hosp is 'Количество случаев в условиях КС';
comment on column piton_ppls_statistic_hosp_ds_df.qty_day_hosp is 'Количество случаев в условиях ДС';
comment on column piton_ppls_statistic_hosp_ds_df.pr_full_hospital is 'Доля случаев в условиях КС';
comment on column piton_ppls_statistic_hosp_ds_df.pr_day_hospital is 'Доля случаев в условиях ДС';
comment on column piton_ppls_statistic_hosp_ds_df.insert_dttm is 'Дата создания записи';

/*==============================================================*/
/* Table: plp_dz_comb                                           */
/*==============================================================*/
create table plp_dz_comb (
   regnum               text                 null,
   route_adm            text                 null,
   dose_all_mlg         double precision     null,
   mnn_in_unit          numeric(17,3)        null,
   mnn_unit_ratio       numeric              null,
   num_mnn_units        bigint               null,
   is_max_mnn_in_unit   boolean              null,
   mnn_unit4doze        integer              null,
   rmnd                 numeric              null,
   rmnd_part            numeric              null,
   mnn_unit4doze_cor    integer              null,
   rmnd_cor             numeric              null,
   start_dt             date                 null,
   end_dt               date                 null,
   id                   integer              null,
   reg_dt               date                 null,
   reg_end_dt           date                 null,
   manufacturer_country_name varchar(600)    null,
   manufacturer_name    varchar(600)         null,
   mnn                  varchar(2000)        null,
   smnn_id              numeric(38,0)        null,
   pack_1_num           real                 null,
   pack_2_num           integer              null,
   price_nds            numeric(17,3)        null,
   price_one_dose       numeric(17,3)        null,
   price_1ed            numeric(17,3)        null,
   price_1ed_name       text                 null,
   mnn_in_pack          numeric(17,3)        null,
   price_1ed_min        numeric(17,3)        null,
   price_1ed_median     numeric(17,3)        null,
   price_1ed_max        numeric(17,3)        null,
   price_value          numeric(17,3)        null,
   price_reg_dt         date                 null,
   price_end_dt         date                 null,
   uid                  uuid                 null,
   lf_norm_name         varchar(2000)        null,
   dosage_dosage_num    real                 null,
   dosage_unit_name     varchar              null,
   insert_dttm          timestamp            not null default localtimestamp
);

comment on table plp_dz_comb is 'Комбинации дозировок. Отбор по производителям';
comment on column plp_dz_comb.regnum is 'Регистрационный номер МНН';
comment on column plp_dz_comb.route_adm is 'Путь введения';
comment on column plp_dz_comb.dose_all_mlg is 'Требуемая доза';
comment on column plp_dz_comb.mnn_in_unit is 'Количество действующего вещества в единице потребления (таблетке, флаконе и т.д.)';
comment on column plp_dz_comb.mnn_unit_ratio is 'Отношение количества минимального в ряду к действующему';
comment on column plp_dz_comb.num_mnn_units is 'Число уникальных номиналов в ряду';
comment on column plp_dz_comb.is_max_mnn_in_unit is 'Номинал максимальный для данного ряда';
comment on column plp_dz_comb.mnn_unit4doze is 'Предварительное количество единиц потребления';
comment on column plp_dz_comb.rmnd is 'Предварительный остаток';
comment on column plp_dz_comb.rmnd_part is 'Доля остатка от текущего номинала';
comment on column plp_dz_comb.mnn_unit4doze_cor is 'Итоговое количество единиц потребления';
comment on column plp_dz_comb.rmnd_cor is 'Итоговый остаток';
comment on column plp_dz_comb.start_dt is 'Дата начала действия записи';
comment on column plp_dz_comb.end_dt is 'Дата окончания действия записи';
comment on column plp_dz_comb.id is 'Идентификатор записи esklp_prices';
comment on column plp_dz_comb.reg_dt is 'Сведения о регистрационном удостоверении - начало действия регистрации';
comment on column plp_dz_comb.reg_end_dt is 'Сведения о регистрационном удостоверении - дата окончания действия регистрационного удостоверения';
comment on column plp_dz_comb.manufacturer_country_name is 'Наименование страны производителя готовой лекарственной формы';
comment on column plp_dz_comb.manufacturer_name is 'Наименование производителя готовой лекарственной формы';
comment on column plp_dz_comb.mnn is 'Нормализованное международное непатентованное наименование (химическое, группировочное) на русском языке';
comment on column plp_dz_comb.smnn_id is 'Идентификатор записи СМНН';
comment on column plp_dz_comb.pack_1_num is 'Количество лекарственной формы в первичной упаковке';
comment on column plp_dz_comb.pack_2_num is 'Количество первичных упаковок во вторичной (потребительской) упаковке';
comment on column plp_dz_comb.price_nds is 'Предельная отпускная цена из реестра предельных отпускных цен с учетом НДС (10% для лекарственных препаратов';
comment on column plp_dz_comb.price_one_dose is 'Расчет цены на 1 единицу объема';
comment on column plp_dz_comb.price_1ed is 'Расчет цены за 1 мг препарата';
comment on column plp_dz_comb.price_1ed_name is 'Единица измерения цены за 1 мг препарата (всегда в мг)';
comment on column plp_dz_comb.mnn_in_pack is 'Количество действующего вещества в упаковке';
comment on column plp_dz_comb.price_1ed_min is 'Минимальная стоимость мг среди данного МНН';
comment on column plp_dz_comb.price_1ed_median is 'Медианная стоимость мг среди данного МНН';
comment on column plp_dz_comb.price_1ed_max is 'Максимальная стоимость мг среди данного МНН';
comment on column plp_dz_comb.price_value is 'Предельная отпускная цена без НДС на позицию КЛП';
comment on column plp_dz_comb.price_reg_dt is 'Дата регистрации предельной отпускной цены';
comment on column plp_dz_comb.price_end_dt is 'Дата окончания действия предельной отпускной цены';
comment on column plp_dz_comb.uid is 'Уникальный идентификатор записи';
comment on column plp_dz_comb.lf_norm_name is 'Нормализованная лекарственная форма';
comment on column plp_dz_comb.dosage_dosage_num is 'Количество единиц измерения дозировки';
comment on column plp_dz_comb.dosage_unit_name is 'Сведения о единице измерения дозировки. Наименование фактической единицы измерения (уточняет единицу измерения ОКЕИ';
comment on column plp_dz_comb.insert_dttm is 'Дата создания записи';


/*==============================================================*/
/* Table: piton_ppls_statistic_hosp_ds_pac                      */
/*==============================================================*/
create table piton_ppls_statistic_hosp_ds_pac (
   day_dt_forecast      date                 null,
   smo_region_cd        integer              null,
   ds                   text                 null,
   grp_code             text                 null,
   cycle_sh             text                 null,
   qty_cheme            bigint               null,
   qty_full_hospital    numeric              null,
   qty_day_hospital     numeric              null,
   insert_dttm          timestamp            not null default localtimestamp
);

comment on column piton_ppls_statistic_hosp_ds_pac.insert_dttm is 'Дата создания записи';


/*==============================================================*/
/* Table: piton_ppls_statistic_grp_code_df                      */
/*==============================================================*/
create table piton_ppls_statistic_grp_code_df (
   region_cd            integer              null,
   ds                   text                 null,
   grp_code             text                 null,
   qty_ds               bigint               null,
   qty_grp_code         bigint               null,
   pr_grp_code          numeric              null,
   insert_dttm          timestamp            not null default localtimestamp
);

comment on table piton_ppls_statistic_grp_code_df is 'Статистика распределения весовых коэффициентов на каждую клиническую группу';
comment on column piton_ppls_statistic_grp_code_df.region_cd is 'Код региона лечения';
comment on column piton_ppls_statistic_grp_code_df.ds is 'Нозология';
comment on column piton_ppls_statistic_grp_code_df.grp_code is 'Синтетическая группа';
comment on column piton_ppls_statistic_grp_code_df.qty_ds is 'Количество уникальных пациентов в нозологии';
comment on column piton_ppls_statistic_grp_code_df.qty_grp_code is 'Количество уникальных пациентов в группе';
comment on column piton_ppls_statistic_grp_code_df.pr_grp_code is 'Доля пациентов в клинической группе от нозологии';
comment on column piton_ppls_statistic_grp_code_df.insert_dttm is 'Дата создания записи';


/*==============================================================*/
/* Table: ppls_anthropometric_params                            */
/*==============================================================*/
create table ppls_anthropometric_params (
   id                   integer              not null,
   wei                  numeric(4, 1)        not null,
   bsa                  numeric(3, 2)        not null,
   start_dt             date                 not null,
   end_dt               date                 not null
);

comment on table ppls_anthropometric_params is 'Антропометрические параметры, применяемые при расчете дозировок лекарственных препаратов';
comment on column ppls_anthropometric_params.wei is 'Масса тела (кг)';
comment on column ppls_anthropometric_params.bsa is 'Площадь поверхности тела (м2)';
comment on column ppls_anthropometric_params.start_dt is 'Дата начала действия записи';
comment on column ppls_anthropometric_params.end_dt is 'Дата окончания действия записи';


insert into ppls_anthropometric_params(id, wei, bsa, start_dt, end_dt)
values (1, 70.0, 1.79, '2018-01-01'::date, '2023-12-31'::date),
       (2, 72.3, 1.83, '2024-01-01'::date, '2999-01-01'::date);


/*==============================================================*/
/* Table: piton_ppls_newbie_df_transition                       */
/*==============================================================*/
create table piton_ppls_newbie_df_transition (
   region_cd            integer              null,
   grp_code             text                 null,
   ds                   text                 null,
   master_person_id     text                 null,
   future_start_date_first_sheme date        null,
   rn                   bigint               null,
   qty_patient_long     numeric              null,
   insert_dttm          timestamp            not null default localtimestamp
);


/*==============================================================*/
/* Table: piton_ppls_newbie_df_transition_sheme                 */
/*==============================================================*/
create table piton_ppls_newbie_df_transition_sheme (
   region_cd            integer              null,
   grp_code             text                 null,
   ds                   text                 null,
   master_person_id     text                 null,
   future_start_date_first_sheme date        null,
   cycle_sh             text                 null,
   qty                  integer              null,
   insert_dttm          timestamp            not null default localtimestamp
);


/*==============================================================*/
/* Table: piton_ppls_newbie_df_transition_final                 */
/*==============================================================*/
create table piton_ppls_newbie_df_transition_final (
   region_cd            integer              null,
   grp_code             text                 null,
   ds                   text                 null,
   master_person_id     text                 null,
   future_start_date_second_sheme date       null,
   cycle_sh             text                 null,
   i                    numeric              null,
   d                    integer              null,
   insert_dttm          timestamp            not null default localtimestamp
);


---


select meta.dwh_change_owner('dma_lek');

