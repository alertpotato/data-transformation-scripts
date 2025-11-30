/*
   Промежуточная таблица w_erzl_insured_a
   Версия: 1
   Дата: 22.12.2023
   Автор: Богословский О.
   Изменение:
      версия: 2.0 - 05.07.2024 - Богословский О. - KMP-3882 - Изменить алгоритм заполнения поля dma_oms.w_erzl_insured_dm.subject
*/

truncate table dma_calc.w_erzl_insured_a;


insert into dma_calc.w_erzl_insured_a
select ins.period::date as period,
       case
          when ins.smo_region = 'Не определено' then '-9999'
          when substring(ins.smo_region, 1, 1) = '0' then substring(ins.smo_region, 2, 1)
          else ins.smo_region
       end::numeric as region,
       case
          when ins.smo_okato != 'M9999' then ins.smo_okato || '000000'
          else ins.smo_okato
       end::text as okato_id,
       ins.smo_subject::varchar(300) as subject,
       case
          when ins.gender = 'Не определено' then '0'
          else ins.gender
       end::int4 as gender,
       ins.age_y::int4 age_y,
       case
          when ins.w_status = 'Не определено' then '0'
          else ins.w_status
       end::int4 as w_status,
       ins.ctzn as rus,
       ins.smo::varchar(250) as smo_cd,
       ins.smo_nam_mok::varchar(300) as nam_smok,
       case
          when ins.parent_id = 'Не определено' then '0'
          else ins.parent_id
       end::int8 as parent_id,
       ins.parent_name::varchar(300) as parent_name,
       ins.pcy_type2::varchar(255) as pcy_name,
       -- считаем
       sum(case
              when ins.status = '1' then 1
              else 0
           end
          )::bigint as qty_all,                       -- Количество ЗЛ всего
       0 as qty_death,                                -- Количество ЗЛ умерших.
       sum(ins.newborn_flg)::bigint as qty_nb,        -- Количество ЗЛ новорожденных.
       sum(case
              when (ins.dudl_type is not null or ins.add_dudl_type is not null) then 1
              else 0
           end)::bigint as qty_dudl,                  -- Количество ЗЛ c ДУДЛ
       sum(case
              when (ins.pers_okato is not null) then 1
              else 0
           end)::bigint as qty_snils,                 -- Количество ЗЛ со СНИЛС
       sum(case
              when (substring(period, 1, 4) || substring(period, 6, 2))::numeric - 1 = (substring(birth_date, 1, 4) || substring(birth_date, 6, 2))::numeric then 1
              else 0
           end
          )::bigint as qty_birth                      -- Количество ЗЛ рожденных в отчетный период
  from dma_pre_oms.w_erzl_insured_fs as ins
 group by ins.period::date,
          case
             when ins.smo_region = 'Не определено' then '-9999'
             when substring(ins.smo_region, 1, 1) = '0' then substring(ins.smo_region, 2, 1)
             else ins.smo_region
          end::numeric,
          case
             when ins.smo_okato != 'M9999' then ins.smo_okato || '000000'
             else ins.smo_okato
          end::text,
          ins.smo_subject::varchar(300),
          case
             when ins.gender = 'Не определено' then '0'
             else ins.gender
          end::int4,
          ins.age_y::int4,
          case
             when ins.w_status = 'Не определено' then '0'
             else ins.w_status
          end::int4,
          ins.ctzn,
          ins.smo::varchar(250),
          ins.smo_nam_mok::varchar(300),
          case
             when ins.parent_id = 'Не определено' then '0'
             else ins.parent_id
          end::int8,
          ins.parent_name::varchar(300),
          ins.pcy_type2::varchar(255)
;


analyze dma_calc.w_erzl_insured_a;

