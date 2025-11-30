/*
   Заполнение таблицы w_mkb_scheme_lp - Измерение - Справочник клинических рекомендаций
   Версия: 1
   Дата: 17.10.2023
   Автор: Богословский О.
   Изменения:
      версия: 2.0 - 18.12.2023 - Борисенко Ю. - замена источников справочника
      версия: 3.0 - 27.05.2024 - Богословский О. - изменение скрипта заполнения справочника
*/

set search_path to dma_pre_oms, dma_calc;


insert into w_mkb_scheme_lp
(
   id,
   mkb_10,
   sh_code,
   sh_title,
   start_dt,
   end_dt,
   active_flg,
   deleted_flg,
   datasource
)
select distinct on (src.id, mkb.mkb_10, tgt.cd, src.end_dt)
       src.id,
       coalesce(mkb.mkb_10, 'Не заполнено') as mkb_10,
       tgt.cd,
       tgt.schema,
       src.start_dt,
       src.end_dt,
       case
          when src.end_dt >= current_date then 'Y'
          else 'N'
       end as active_flg,
       'N' as deleted_flg,
       'dma_lek: plp_sh2sh,plp_sh2sh_link,sh_reference'
  from dma_lek.plp_sh2sh as src
       join dma_lek.plp_sh2sh_link as lnk on (lnk.plp_sh2sh_id = src.id)
       join dma_lek.plp_sh2sh as tgt on (tgt.plp_sh2sh_link_id = lnk.id)
       left join (select distinct mkb_10,
                         sh_code,
                         start_dt,
                         end_dt
                    from dma_lek.sh_reference
                 ) as mkb on (tgt.cd = mkb.sh_code
                          and tgt.start_dt between mkb.start_dt and mkb.end_dt
                          and tgt.end_dt between mkb.start_dt and mkb.end_dt)
 order by src.id;


analyze w_mkb_scheme_lp;
