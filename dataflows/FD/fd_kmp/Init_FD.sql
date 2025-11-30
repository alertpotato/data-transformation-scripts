
select localtimestamp;

/*
create or replace function dma_pre.get_kmp_job_dttm (in param_name varchar(50)) returns timestamp as
$$
   declare
      v_dttm   timestamp;
      v_name   varchar(50):= lower(param_name);
   begin
      case
         when v_name in ('kmp_job_last_dttm', 'kmp_job_curr_dttm') then
            select p.param_value::timestamp
              into v_dttm
              from dma_pre.w_etl_param p
             where p.param_name = v_name;
      end case;

      return v_dttm;
   end;
$$
immutable
language 'plpgsql';


create or replace function dma_pre.set_kmp_job_dttm (in p_name varchar(50), in new_dttm timestamp) returns void as
$$
   declare
      v_name   varchar(50):= lower(p_name);
   begin
      case
         when v_name in ('kmp_job_last_dttm', 'kmp_job_curr_dttm') then
            update dma_pre.w_etl_param
               set param_value = to_char(new_dttm, 'YYYY-MM-DD HH24:MI:SS'),
                   update_dttm = localtimestamp
             where param_name = v_name;
      end case;
   end;
$$
language 'plpgsql';
*/

