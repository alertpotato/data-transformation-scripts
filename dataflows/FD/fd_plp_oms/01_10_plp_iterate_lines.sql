/*
   Обновление вспомогательной таблицы расчета прогноза ПЛП - plp_tmp_un_ct_s
   Версия: 2
   Дата: 13.11.2023
   Автор: Борисенко Ю., Богословский О.
*/

set search_path to dma_lek;


do $$
   declare
      r                record;
      i                int;
      new_l2_code      int;
      rad_sl_found     bool = false;
      declare ids      bigint[];
      declare delta2sr int = 64; -- перерыв лечения в днях, после которого линия вероятно будет сменена

      curs cursor for
         with np_of_interest as
         (
            select master_person_id,
                   string_agg(distinct l2, '' order by l2)
              from plp_tmp_un_ct_s as tucs
             group by master_person_id
            having string_agg(distinct l2, '' order by l2) like '%_R'
         )
         select tucs.id,
                tucs.l2,
                row_number() over np_ds1_dt_up as rn_up,
                ((tucs.out_dt - (lag(tucs.out_dt) over np_ds1_dt_up)) < delta2sr) as out_dt_down_delta_lt
           from plp_tmp_un_ct_s as tucs
                inner join np_of_interest on (tucs.master_person_id = np_of_interest.master_person_id)
          where tucs.cycle_sh is not null
         window np_ds1_dt_up as (partition by tucs.master_person_id, ds1 order by out_dt asc)
          order by tucs.master_person_id,
                   tucs.out_dt;

      curs2 cursor for
         with np_of_interest as
         (
            select master_person_id,
                   string_agg(distinct l2, '' order by l2)
              from plp_tmp_un_ct_s as tucs
             group by master_person_id
            having string_agg(distinct l2, '' order by l2) like '%_R'
          )
          select tucs.id,
                 tucs.l2,
                 row_number() over np_ds1_dt_down as rn_down,
                 (((lag(tucs.out_dt) over np_ds1_dt_down) - tucs.out_dt) < delta2sr) as out_dt_up_delta_lt,
                 tucs.l2n
            from plp_tmp_un_ct_s as tucs
                 inner join np_of_interest on (tucs.master_person_id = np_of_interest.master_person_id)
           where tucs.cycle_sh is not null
          window np_ds1_dt_down as (partition by tucs.master_person_id, ds1 order by out_dt desc)
           order by tucs.master_person_id,
                    tucs.out_dt desc;

   begin
      raise notice '-= work start %', clock_timestamp();
      raise notice 'adjuvant search start(%)', clock_timestamp();

      i:= 0;
      new_l2_code:= 6; -- адъювант

      open curs;
         loop
            fetch from curs into r;
            exit when not found;

            if r.rn_up = 1 then
                i:= i + 1;

                if (i % 2500) = 0 then
                    raise notice 'cur sl - % %', i, clock_timestamp();

                    update plp_tmp_un_ct_s
                       set l2n = new_l2_code
                     where id = any (ids) and l2 != 'R';

                    raise notice 'updated - % %', cardinality(ids), clock_timestamp();
                    ids := array []::bigint[];
                end if;

                rad_sl_found := false;
            end if;

            if r.l2 = 'R' then
               rad_sl_found := true;
               continue;
            end if;

            rad_sl_found := rad_sl_found and r.out_dt_down_delta_lt;

            if rad_sl_found then
               ids = array_append(ids, r.id);
            end if;

         end loop;

         update plp_tmp_un_ct_s
            set l2n = new_l2_code
          where id = any (ids) and l2 != 'R';

         raise notice 'tail updated - % %', cardinality(ids), clock_timestamp();

         ids:= array []::text[];

      close curs;

      ---

      raise notice 'neoadjuvant search start(%)', clock_timestamp();

      new_l2_code:= 5; -- неоадъювант
      i:= 0;

      open curs2;
         loop
            fetch from curs2 into r;
            exit when not found;

            if r.rn_down = 1 then
               i:= i + 1;

               if (i % 2500) = 0 then
                  raise notice 'cur sl - % %', i, clock_timestamp();

                  update plp_tmp_un_ct_s
                    set l2n = new_l2_code
                  where id = any (ids);

                  raise notice 'updated - % %', cardinality(ids), clock_timestamp();
                  ids:= array []::bigint[];
               end if;

                rad_sl_found = false;
            end if;

            if r.l2 = 'R' then
               rad_sl_found := true;
               continue;
            end if;

            rad_sl_found:= rad_sl_found and r.out_dt_up_delta_lt;

            if rad_sl_found and coalesce(r.l2n, 0) != 6 then
               ids = array_append(ids, r.id);
            end if;

         end loop;

         update plp_tmp_un_ct_s
            set l2n = new_l2_code
          where id = any (ids) and l2 != 'R';

         raise notice 'tail updated - % %', cardinality(ids), clock_timestamp();

      close curs2;

      raise notice '=- work done %', clock_timestamp();

   end
$$ language plpgsql;
