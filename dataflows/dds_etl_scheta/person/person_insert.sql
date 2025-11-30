INSERT INTO {{params.dds_schema}}.{{params.table_name}} ( 
    id, master_person_id, enp_num, snils_num, last_name, first_name, middle_name, pol_id, birth_dt, 
	death_dt,
    birth_place, country_id, start_dt, end_dt, insert_dttm, update_dttm, src_ods_id
)
select
    stg.id
	, stg.master_person_id
    , substr(stg.enp,1,100) as enp_num --?
    , substr(stg.snils_num,1,32)
    , substr(stg.last_name,1,100)
    , substr(stg.first_name,1,100)
    , substr(stg.middle_name,1,100)
    , stg.pol_id
    , stg.birth_dt
    , case when s.id is not null then zs.z_2_dt else stg.death_dt end death_dt
    , substr(stg.birth_place,1,2000)
    , stg.country_id
    , stg.start_dt
    , stg.end_dt
    , now()
    , now()
    , stg.ods_id
from stage.{{params.table_name}}_{{params.temp_suffix}} stg
inner join stage.doc_ods_id_for_ins_{{params.temp_suffix}} as dld on dld.doi = stg.doc_ods_id
left join stage.z_sl_{{params.temp_suffix}} zs on zs.person_id = stg.id
left join dds.nsi_v009 s on s.id = zs.rslt_id and s.cd in (105,106,205,206,405,406,313,411)