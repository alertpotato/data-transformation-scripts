select distinct tt.table_name, tt.tn_ods, tt.regexp_split_to_array, tt.comm_table, coalesce(tt.tab_oid, 'foms__' || substring(tt.table_name, 5) || '__all_ext') tab_oid
, tt.full_sql_new_id, tt.full_sql, mf.sort_gr, mt.id dict_id, mf.end_dt
 from ( select distinct mf.table_name, t2.table_name || '_ext' tn_ods, (regexp_split_to_array(  pg_catalog.obj_description(pgc2.oid, 'pg_class'), ' '))[1],
            pg_catalog.obj_description(pgc.oid, 'pg_class') comm_table, 
        
       replace((regexp_split_to_array(replace(replace(regexp_replace(
        (regexp_matches(pg_catalog.obj_description(pgc.oid, 'pg_class'), '\(OID.*\)'))[1]
        , '\(OID\s*', 'rmz__'), ')', '__all'), '.', '_'), ', '))[1] ||  '__all', '__all__all', '__all')||'_ext' tab_oid
        , null full_sql_new_id, null full_sql FROM information_schema.tables t2
        INNER JOIN pg_catalog.pg_class pgc2 ON t2.table_name = pgc2.relname and pgc2.relname like '%_all_ext'
        join pg_namespace pn2 on pgc2.relnamespace = pn2.oid and t2.table_schema = pn2.nspname
        --left join meta.map_tables_ods_dds mt on mt.table_name_dds
        right join meta.map_fields_ods_dds mf on mf.table_name =
        (regexp_split_to_array(  pg_catalog.obj_description(pgc2.oid, 'pg_class'), ' '))[1]
        join pg_catalog.pg_class pgc on mf.table_name = pgc.relname 
        join pg_catalog.pg_namespace pn ON pgc.relnamespace = pn.oid and 'dds' = pn.nspname
        WHERE ((t2.table_type='BASE TABLE' --and d.description is not null
        AND t2.table_schema='ods_nsi'
        and (regexp_split_to_array(  pg_catalog.obj_description(pgc2.oid, 'pg_class'), ' '))[1] like 'nsi_rmz%'
        and mf.field_ods is not null)
        or (t2.table_name is null and mf.field_ods is not null) )
        and ( mf.table_name  like  'nsi_rmz%' )
        
        union all -- нестандартные справочники
        
              select distinct mf.table_name, t2.table_name tn_ods, (regexp_split_to_array(  pg_catalog.obj_description(pgc2.oid, 'pg_class'), ' '))[1],
            pg_catalog.obj_description(pgc.oid, 'pg_class') comm_table, 
        
         t2.table_name  tab_oid, mf.full_sql_new_id, mf.full_sql
        FROM information_schema.tables t2
        INNER JOIN pg_catalog.pg_class pgc2 ON t2.table_name = pgc2.relname and pgc2.relname like 'foms%_ext'
       
        
        join pg_namespace pn2 on pgc2.relnamespace = pn2.oid and t2.table_schema = pn2.nspname
        --left join meta.map_tables_ods_dds mt on mt.table_name_dds
        right join meta.map_fields_ods_dds mf on mf.table_name =
        (regexp_split_to_array(  pg_catalog.obj_description(pgc2.oid, 'pg_class'), ' '))[1]
        join pg_catalog.pg_class pgc on mf.table_name = pgc.relname 
        join pg_catalog.pg_namespace pn ON pgc.relnamespace = pn.oid and 'dds' = pn.nspname
        WHERE ((t2.table_type='BASE TABLE' --and d.description is not null
        AND t2.table_schema = 'ods_nsi'
      --  and lower(substring(pg_catalog.obj_description(pgc.oid, 'pg_class'),1,4)) like 'foms__f%'
        and mf.field_ods is not null and mf.field_dds = 'id'
        )
        or (t2.table_name is null and mf.field_ods is not null  and mf.field_dds = 'id') )
        and ( mf.table_name  like  'nsi_%' ) and full_sql_new_id is not null and ( t2.table_name is not null or mf.full_sql_new_id is not null
        )
          
     )tt
        inner join meta.map_fields_ods_dds mf on mf.table_name = tt.table_name and mf.field_dds  = 'id' and (mf.end_dt is null or mf.end_dt> now())
        inner join meta.mt_table mt on mt."name" = tt.table_name and (mt.end_dt is null or mt.end_dt> now())
		 inner join meta.nsi_last_update_date lu on lu.nsi_table_name = tt.table_name
       /* where
		--to_char(lu.nsi_max_timestamp, 'yyyy') < '2001'
		 ( tt.table_name like '%_99_2_713' ) 
	--where tt.table_name <> 'nsi_rmz_99_2_938'*/
      order by   mf.sort_gr;
      