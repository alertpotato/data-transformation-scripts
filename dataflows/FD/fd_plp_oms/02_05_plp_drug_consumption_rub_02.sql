/*
   Этап 5, шаг 2 - Питон расчет прогноза - потребления ЛС в рублях
   Версия: 0.1
   Дата: 25.10.2023
   Автор: Борисенко Ю
   Изменения:
      версия: 3 - 17.11.2023 - Богословский О. - полный рефакторинг для DAG
      версия: 5 - 19.11.2023 - Богословский О. - разделение этапа на части
      версия: 6 - 29.11.2023 - Устинов К. - полное изменение логики
*/

set search_path to dma_lek;


--Шаг 2. Последовательная обработка
do $$
declare
   r                   record;
   i                   int;
   nn                  int; -- число номиналов в наборе
   mg_rmnd             numeric(12, 6);
   mg_rmnd1            numeric(12, 6);
   v_mnn_unit4doze_cor int;
   mnn_dz cursor for select is_max_mnn_in_unit,
                            mnn_in_unit,
                            mnn_unit_ratio,
                            num_mnn_units,
                            rmnd_cor,
                            uid,
                            regnum
                       from plp_dz_comb
                      where num_mnn_units > 1
                      order by regnum,
                               route_adm,
                               start_dt,
                               dose_all_mlg,
                               mnn_in_unit desc;
begin
    i = 0;
    open mnn_dz;
    loop
        fetch from mnn_dz into r;
        exit when not found;

        if r.is_max_mnn_in_unit then -- первый номинал в наборе
           nn = r.num_mnn_units - 1; -- число номиналов, которые нужно отработать
           mg_rmnd = r.rmnd_cor;

           if mg_rmnd = 0.0 then
              i = i + nn + 1;
              move forward nn from mnn_dz;
           else
              i = i + 1;
              nn = nn - 1;
              continue;
           end if;

        else -- следующий номинал
           v_mnn_unit4doze_cor = div(mg_rmnd::numeric, r.mnn_in_unit)::int; -- целое число упаковок в остатке
           mg_rmnd1 = mg_rmnd::numeric % r.mnn_in_unit; -- остаток от остатка

           if nn = 0 then -- последний номинал
              v_mnn_unit4doze_cor = case
                                       when round(mg_rmnd1 / r.mnn_in_unit, 3) <= 0.05 then greatest(1, v_mnn_unit4doze_cor) -- если меньше 5% от упаковки, то все равно 1 взять
                                       else 1 + v_mnn_unit4doze_cor
                                    end;
              mg_rmnd1 = 0.0;
           else v_mnn_unit4doze_cor = case
                                         when round(mg_rmnd1 / r.mnn_in_unit, 3) <= least(0.05, r.mnn_unit_ratio / 2.0) then v_mnn_unit4doze_cor -- меньше 5% или половины самой маленькой упаковки
                                         when round(mg_rmnd1 / r.mnn_in_unit, 3) >= 1 - greatest(0.05, r.mnn_unit_ratio / 2.0) then 1 + v_mnn_unit4doze_cor
                                         else v_mnn_unit4doze_cor
                                      end;
                mg_rmnd1 = case
                              when round(mg_rmnd1 / r.mnn_in_unit, 3) <= least(0.05, r.mnn_unit_ratio / 2.0) then 0.0
                              when round(mg_rmnd1 / r.mnn_in_unit, 3) >= 1 - greatest(0.05, r.mnn_unit_ratio / 2.0) then 0.0
                              else mg_rmnd1
                           end;
           end if;

           if v_mnn_unit4doze_cor >= 1 then
              mg_rmnd = mg_rmnd1;

              update plp_dz_comb
                 set mnn_unit4doze_cor = v_mnn_unit4doze_cor
               where uid = r.uid
                 and regnum = r.regnum;
           end if;

           if mg_rmnd = 0.0 and nn > 0 then
              i = i + nn;
              move forward nn from mnn_dz;
           end if;
        end if;

        i = i + 1;
        nn = nn - 1;
    end loop;
    close mnn_dz;
end;
$$ language plpgsql;
