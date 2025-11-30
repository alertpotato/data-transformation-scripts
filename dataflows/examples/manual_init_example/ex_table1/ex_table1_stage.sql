create table stage.{{ params.table_name }} as
select '{{ params.my_param }}' as mycol