/*
   Подготовка таблиц для работы DAG в схеме dma_lek (часть 1)
   Версия: 3
   Дата: 17.11.2023
   Автор: Богословский О.
   Изменения:
      версия: 4.0 - 04.06.2024 - Борисенко Ю. - Добавлено поле plp_dds_treatment.cycle_orig_sh
*/

set search_path to dma_lek;

/*
drop table if exists plp_dds_treatment;
drop table if exists plp_tmp_un_ct_s;
drop table if exists enc_metastasis;
drop table if exists enc_m4ds_stage;
drop table if exists enc_stad;
*/

---

/*==============================================================*/
/* Table: plp_dds_treatment                                     */
/*==============================================================*/
create table plp_dds_treatment (
   id                   bigserial            not null,
   sl_id                bigint               not null,
   region_cd            integer              not null,
   period_cd            integer              not null,
   usl_ok_cd            integer              not null,
   master_person_id     bigint               null,
   ds1                  text                 not null,
   sh_v024_cd           text                 null,
   model_ver            text                 not null,
   model_sh_cd          text                 null,
   cycle_sh             text                 null,
   solid_sh_flg         boolean              null,
   ccl_num              integer              null,
   sl_ccl_num           integer              null,
   loading_dose         boolean              null,
   in_dt                date                 not null,
   out_dt               date                 not null,
   ds1_t_cd             integer              not null,
   hei                  integer              null,
   wei                  numeric(4, 1)        null,
   bsa                  numeric(3, 2)        null,
   stad_orig            text                 null,
   stad                 text                 null,
   onk_t_orig           text                 null,
   onk_t                text                 null,
   onk_n_orig           text                 null,
   onk_n                text                 null,
   onk_m_orig           text                 null,
   onk_m                text                 null,
   mtstz_flg            integer              null,
   usl_tip_cd           integer              not null,
   lek_tip_l_orig       integer              null,
   lek_tip_l            integer              null,
   lek_tip_v            integer              null,
   sum_m                numeric(17, 2)       not null,
   ccl_sum_m            numeric(17, 2),
   death_dt             date                 null,
   grp_code             text                 null,
   is_valid             boolean              null,
   cycle_orig_sh        text                 null,
   insert_dttm          timestamp            not null default localtimestamp,
   update_dttm          timestamp            not null default localtimestamp
)
with (
  appendonly = true,
  orientation = column,
  compresstype = zstd,
  compresslevel = 5
)
distributed by (id)
partition by range (period_cd)
(
partition year20 start (202001) inclusive,
partition year21 start (202101) inclusive,
partition year22 start (202201) inclusive,
partition year23 start (202301) inclusive,
partition year24 start (202401) inclusive,
partition year25 start (202501) inclusive end (202601) exclusive,
default partition year_all
);

comment on table plp_dds_treatment is 'Сводная таблица данных о случаях применения схем противоопухолевой лекарственной терапии и химиолучевой терапии';
comment on column plp_dds_treatment.id is 'Идентификатор записи';
comment on column plp_dds_treatment.sl_id is 'Идентификатор случая dds.sl.id';
comment on column plp_dds_treatment.region_cd is 'Код территориального ФОМС';
comment on column plp_dds_treatment.period_cd is 'Код периода 6 знаков YYYYMM';
comment on column plp_dds_treatment.usl_ok_cd is 'Код условий оказания медицинской помощи по справочнику V006';
comment on column plp_dds_treatment.master_person_id is 'Идентификатор личности';
comment on column plp_dds_treatment.ds1 is 'Диагноз основной (рубрика)';
comment on column plp_dds_treatment.sh_v024_cd is 'Код схемы по справочнику v024';
comment on column plp_dds_treatment.model_ver is 'Версия модели прогноза, для которой используются данные';
comment on column plp_dds_treatment.model_sh_cd is 'Код схемы в текущей версии модели';
comment on column plp_dds_treatment.cycle_sh is 'Схема полного цикла. Код схемы в текущей версии модели';
comment on column plp_dds_treatment.solid_sh_flg is 'Флаг. Равен 1, если схема не разбивается на случаи';
comment on column plp_dds_treatment.ccl_num is 'Порядковый номер цикла';
comment on column plp_dds_treatment.sl_ccl_num is 'Порядковый номер случая в цикле';
comment on column plp_dds_treatment.loading_dose is 'Флаг нагрузочной дозы';
comment on column plp_dds_treatment.in_dt is 'Дата начала лечения';
comment on column plp_dds_treatment.out_dt is 'Дата окончания лечения';
comment on column plp_dds_treatment.ds1_t_cd is 'Повод обращения (код по справочнику N018)';
comment on column plp_dds_treatment.hei is 'Рост (см)';
comment on column plp_dds_treatment.wei is 'Масса тела (кг)';
comment on column plp_dds_treatment.bsa is 'Площадь поверхности тела (м2)';
comment on column plp_dds_treatment.stad_orig is 'Стадия заболевания (из случая лечения)';
comment on column plp_dds_treatment.stad is 'Стадия заболевания (для модели)';
comment on column plp_dds_treatment.onk_t_orig is 'Значение Tumor. Из случая. Заполняется в соответствии со справочником N003';
comment on column plp_dds_treatment.onk_t is 'Значение Tumor. Для модели';
comment on column plp_dds_treatment.onk_n_orig is 'Значение Nodus. Из случая. Заполняется в соответствии со справочником N004';
comment on column plp_dds_treatment.onk_n is 'Значение Nodus. Для модели';
comment on column plp_dds_treatment.onk_m_orig is 'Значение Metastasis. Из случая. Заполняется в соответствии со справочником N005';
comment on column plp_dds_treatment.onk_m is 'Значение Metastasis. Для модели';
comment on column plp_dds_treatment.mtstz_flg is 'Признак выявления отдалённых метастазов. При выявлении отдалённых метастазов обязательно к заполнению значением 1';
comment on column plp_dds_treatment.usl_tip_cd is 'Тип услуги. Заполняется в соответствии со справочником N013';
comment on column plp_dds_treatment.lek_tip_l_orig is 'Линия лекарственной терапии. Из случая.';
comment on column plp_dds_treatment.lek_tip_l is 'Линия лекарственной терапии. Для модели. При USL_TIP_CD=2 заполняется в соответствии со справочником N015';
comment on column plp_dds_treatment.lek_tip_v is 'Цикл лекарственной терапии. При USL_TIP_CD=2 заполняется в соответствии со справочником N016';
comment on column plp_dds_treatment.sum_m is 'Сумма случая, руб';
comment on column plp_dds_treatment.ccl_sum_m is 'Сумма случая при оплате за цикл, руб';
comment on column plp_dds_treatment.death_dt is 'Дата смерти';
comment on column plp_dds_treatment.grp_code is 'Код клинической группы для модели';
comment on column plp_dds_treatment.is_valid is 'Флаг соответствия лечения клиническим рекомендациям (по схеме и диагнозу)';
comment on column plp_dds_treatment.insert_dttm is 'Дата создания записи';
comment on column plp_dds_treatment.update_dttm is 'Дата последнего изменения записи';
comment on column plp_dds_treatment.cycle_orig_sh is 'Схема полного цикла. Код схемы в отчетном периоде';


---


/*==============================================================*/
/* Table: plp_tmp_un_ct_s                                       */
/*==============================================================*/
create table plp_tmp_un_ct_s (
   id                   bigint               not null,
   master_person_id     bigint               null,
   ds1                  text                 null,
   out_dt               date                 null,
   ds1_t                integer              null,
   l2                   text                 null,
   cycle_sh             text                 null,
   l2n                  integer              null
)
distributed by (id);

comment on table plp_tmp_un_ct_s is 'Временная таблица. Случаи хирургического лечения и лучевой терапии + случаи ПОЛТ';
comment on column plp_tmp_un_ct_s.id is 'Идентификатор случая';


---


/*==============================================================*/
/* Table: enc_metastasis                                        */
/*==============================================================*/
create table enc_metastasis (
   id                   bigint               null,
   metastasis           text                 null,
   gmetastasis          text                 null
)
distributed by (id);

comment on table enc_metastasis is 'Таблица перекодировки детальных Metastasis в укрупненные';
comment on column enc_metastasis.id is 'Идентификатор';
comment on column enc_metastasis.metastasis is 'Общий код';


insert into enc_metastasis (id, metastasis, gmetastasis)
values (6, 'Нет', 'Нет'),
       (5, 'M1c', 'M1'),
       (3, 'M1a', 'M1'),
       (4, 'M1b', 'M1'),
       (2, 'M1', 'M1'),
       (1, 'M0', 'M0');


---


/*==============================================================*/
/* Table: enc_m4ds_stage                                        */
/*==============================================================*/
create table enc_m4ds_stage (
   id                   bigint               not null,
   mkb10r               varchar(10)          not null,
   stage_g              varchar(10)          not null,
   kod_m                varchar(10)          not null,
   kod_m_enc            varchar(10)          not null,
   comment              varchar              null
);

comment on table enc_m4ds_stage is 'Таблица перекодировки неверных Metastasis для рубрики и стадии';
comment on column enc_m4ds_stage.id is 'Идентификатор';
comment on column enc_m4ds_stage.mkb10r is 'Код МКБ-10 рубрики';
comment on column enc_m4ds_stage.stage_g is 'Стадия';
comment on column enc_m4ds_stage.kod_m is 'Код Metastasis исходный';
comment on column enc_m4ds_stage.kod_m_enc is 'Код Metastasis перекодированный';
comment on column enc_m4ds_stage.comment is 'Комментарий';


insert into enc_m4ds_stage (id, mkb10r, stage_g, kod_m, kod_m_enc, comment)
values (34, 'C56', 'III', 'M1', 'M0', null),
       (23, 'C43', '0', 'M1', 'M0', null),
       (50, 'C61', 'III', 'Нет', 'M0', 'fix'),
       (55, 'C50', 'IV', 'Нет', 'M0', 'fix'),
       (1, 'C16', '0', 'M1', 'M0', null),
       (13, 'C19', 'IV', 'M0', 'M1', null),
       (26, 'C43', 'III', 'M1', 'M0', null),
       (30, 'C50', 'III', 'M1', 'M0', null),
       (20, 'C34', 'II', 'M1', 'M0', null),
       (14, 'C20', '0', 'M1', 'M0', null),
       (29, 'C50', 'II', 'M1', 'M0', null),
       (45, 'C67', 'II', 'M1', 'M0', null),
       (45, 'C64', 'II', 'Нет', 'M0', 'fix'),
       (8, 'C18', 'III', 'M1', 'M0', null),
       (48, 'C61', 'I', 'Нет', 'M0', 'fix'),
       (25, 'C43', 'II', 'M1', 'M0', null),
       (2, 'C16', 'I', 'M1', 'M0', null),
       (24, 'C43', 'I', 'M1', 'M0', null),
       (54, 'C50', 'III', 'Нет', 'M0', 'fix'),
       (27, 'C50', '0', 'M1', 'M0', null),
       (51, 'C61', 'IV', 'Нет', 'M0', 'fix'),
       (7, 'C18', 'II', 'M1', 'M0', null),
       (11, 'C19', 'II', 'M1', 'M0', null),
       (19, 'C34', 'I', 'M1', 'M0', null),
       (40, 'C64', 'I', 'M1', 'M0', null),
       (36, 'C61', '0', 'M1', 'M0', null),
       (47, 'C64', 'IV', 'Нет', 'M0', 'fix'),
       (10, 'C19', 'I', 'M1', 'M0', null),
       (52, 'C50', 'I', 'Нет', 'M0', 'fix'),
       (9, 'C19', '0', 'M1', 'M0', null),
       (16, 'C20', 'II', 'M1', 'M0', null),
       (4, 'C16', 'III', 'M1', 'M0', null),
       (31, 'C50', 'IV', 'M0', 'M1', null),
       (46, 'C67', 'III', 'M1', 'M0', null),
       (46, 'C64', 'III', 'Нет', 'M0', 'fix'),
       (22, 'C34', 'IV', 'M0', 'M1', null),
       (12, 'C19', 'III', 'M1', 'M0', null),
       (49, 'C61', 'II', 'Нет', 'M0', 'fix'),
       (6, 'C18', 'I', 'M1', 'M0', null),
       (44, 'C67', 'I', 'M1', 'M0', null),
       (44, 'C64', 'I', 'Нет', 'M0', 'fix'),
       (5, 'C18', '0', 'M1', 'M0', null),
       (17, 'C20', 'III', 'M1', 'M0', null),
       (38, 'C61', 'II', 'M1', 'M0', null),
       (21, 'C34', 'III', 'M1', 'M0', null),
       (32, 'C56', 'I', 'M1', 'M0', null),
       (37, 'C61', 'I', 'M1', 'M0', null),
       (39, 'C61', 'III', 'M1', 'M0', null),
       (41, 'C64', 'II', 'M1', 'M0', null),
       (58, 'C16', 'IV', 'M0', 'M1', 'fix'),
       (33, 'C56', 'II', 'M1', 'M0', null),
       (42, 'C64', 'III', 'M1', 'M0', null),
       (53, 'C50', 'II', 'Нет', 'M0', 'fix'),
       (57, 'C18', 'IV', 'M0', 'M1', 'fix'),
       (56, 'C34', 'IV', 'Нет', 'M1', 'fix'),
       (15, 'C20', 'I', 'M1', 'M0', null),
       (35, 'C56', 'IV', 'M0', 'M1', null),
       (28, 'C50', 'I', 'M1', 'M0', null),
       (18, 'C34', '0', 'M1', 'M0', null),
       (43, 'C67', '0', 'M1', 'M0', null),
       (3, 'C16', 'II', 'M1', 'M0', null);



/*==============================================================*/
/* Table: enc_stad                                              */
/*==============================================================*/
create table enc_stad (
   id                   bigint               null,
   stad                 varchar(10)          null,
   gstad                varchar(10)          null
)
distributed randomly;

comment on table enc_stad is 'Таблица перекодировки детальных стадий в укрупненные';
comment on column enc_stad.stad is 'Исходная стадия';
comment on column enc_stad.gstad is 'Группа';


insert into enc_stad (id, stad, gstad)
values (1, '0', '0'),
       (2, '0a', '0'),
       (3, '0is', '0'),
       (4, 'I', 'I'),
       (5, 'IA', 'I'),
       (6, 'IA1', 'I'),
       (7, 'IA2', 'I'),
       (8, 'IB', 'I'),
       (9, 'IB1', 'I'),
       (10, 'IB2', 'I'),
       (11, 'IC', 'I'),
       (12, 'II', 'II'),
       (13, 'IIA', 'II'),
       (14, 'IIA1', 'II'),
       (15, 'IIA2', 'II'),
       (16, 'IIB', 'II'),
       (17, 'IIC', 'II'),
       (18, 'III', 'III'),
       (19, 'IIIA', 'III'),
       (20, 'IIIA1', 'III'),
       (21, 'IIIA2', 'III'),
       (22, 'IIIB', 'III'),
       (23, 'IIIC', 'III'),
       (24, 'IV', 'IV'),
       (25, 'IVA', 'IV'),
       (26, 'IVB', 'IV'),
       (27, 'IVC', 'IV'),
       (28, 'Нет', 'Нет'),
       (29, 'IA3', 'I'),
       (30, 'IIID', 'III');


---


select meta.dwh_change_owner('dma_lek');

grant select, update, usage on plp_dds_treatment_id_seq to "Role_DMA";
