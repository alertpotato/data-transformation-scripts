drop table if exists stage.schet_src_ids_del_{{params.temp_suffix}};

create table stage.schet_src_ids_del_{{params.temp_suffix}} as 
select d.schet_id, d.src01_zl_list_id, s.code, d.period_cd, s.id
from {{params.dds_schema}}.schet_src_ids d
inner join {{params.dds_schema}}.schet s on d.src01_zl_list_id = s.src01_zl_list_id 
inner join stage.src01_zl_list_{{params.temp_suffix}} stg on s.region_cd || '~'|| s.period_cd || '~'|| s.code = stg.b_id 
inner join meta.log_document_load ldl on ldl.doc_ods_id = stg.doc_ods_id
where ldl.etl_proc_id = {{params.etl_proc_id}}
    and ldl.etl_dq_status_cd in ('C', 'W')
distributed by (src01_zl_list_id);



drop table if exists stage.z_sl_src_ids_del_{{params.temp_suffix}} ;
create table stage.z_sl_src_ids_del_{{params.temp_suffix}} as 
select z_sl_id, d.period_cd
--,zs.master_person_id --!!
from stage.schet_src_ids_del_{{params.temp_suffix}} stg   
inner join {{params.dds_schema}}.z_sl_src_ids d on stg.src01_zl_list_id = d.src01_zl_list_id --!!
--inner join {{params.dds_schema}}.z_sl zs on  zs.id= d.z_sl_id
distributed by (z_sl_id);




drop table if exists stage.sank_exp_ids_del_{{params.temp_suffix}} ;
create table stage.sank_exp_ids_del_{{params.temp_suffix}} as 
select id, /*!!d.master_person_id,*/ d.period_cd from stage.z_sl_src_ids_del_{{params.temp_suffix}} stg
inner join {{params.dds_schema}}.sank d on /*!stg.master_person_id = d.master_person_id and */ d.z_sl_id = stg.z_sl_id
distributed by (id);



drop table if exists stage.patient_src_ids_del_{{params.temp_suffix}};
create table stage.patient_src_ids_del_{{params.temp_suffix}} as
select d.src01_zl_list_id,d.ins_policy_id,d.person_id,d.src01_zap_id, d.master_person_id, d.period_cd
from {{params.dds_schema}}.patient_src_ids d
inner join stage.schet_src_ids_del_{{params.temp_suffix}} s on d.src01_zl_list_id = s.src01_zl_list_id
distributed by (master_person_id);




insert into {{params.dds_schema}}.hist_schet_del(id, schet_id, schet_b_id , src01_zl_list_id, zglv_filename, period_cd, region_cd, etl_proc_id, insert_dttm, update_dttm)
select 
nextval('{{params.dds_schema}}.hist_schet_del_seq'::regclass) as id, 
t.id as schet_id, t.code, t.src01_zl_list_id, s.zglv_filename, s.period_cd, s.region_cd, {{params.etl_proc_id}}, now() insert_dttm, now() update_dttm   
from stage.schet_src_ids_del_{{params.temp_suffix}} t
left join {{params.dds_schema}}.src01_zl_list  s on s.id = t.src01_zl_list_id
;

drop table if exists hist_master_person_id_del_tmp;
create temp table hist_master_person_id_del_tmp as 
select distinct  m.master_person_id, 
s.id as hist_schet_del_id, m.period_cd
from stage.patient_src_ids_del_{{params.temp_suffix}} m
inner join {{params.dds_schema}}.hist_schet_del s on m.src01_zl_list_id  = s.src01_zl_list_id where master_person_id >0;

insert into {{params.dds_schema}}.hist_master_person_id_del(id, master_person_id, hist_schet_del_id, period_cd, region_cd,  insert_dttm, update_dttm)
select nextval('{{params.dds_schema}}.hist_master_person_id_del_seq'::regclass), master_person_id, hist_schet_del_id, period_cd, {{params.region_cd}}, now(), now()
from hist_master_person_id_del_tmp;


drop table if exists stage.sl_ids_del_{{params.temp_suffix}} ;

create table stage.sl_ids_del_{{params.temp_suffix}} as 
select d.id, d.master_person_id, d.period_cd
from stage.z_sl_src_ids_del_{{params.temp_suffix}} stg
inner join {{params.dds_schema}}.sl d  on /*!!stg.master_person_id = d.master_person_id and */ d.period_cd =stg.period_cd and  d.z_sl_id = stg.z_sl_id 
distributed by (master_person_id);

drop table if exists stage.usl_ids_del_{{params.temp_suffix}} ;
create table stage.usl_ids_del_{{params.temp_suffix}} as 
select d.id, d.master_person_id, d.period_cd from {{params.dds_schema}}.usl d
inner join  stage.sl_ids_del_{{params.temp_suffix}} stg on stg.master_person_id = d.master_person_id 
    and  d.period_cd = stg.period_cd
    and stg.id = d.sl_id
;


drop table if exists stage.lek_pr_ids_del_{{params.temp_suffix}};
create table stage.lek_pr_ids_del_{{params.temp_suffix}} 
as select id, master_person_id, period_cd from {{params.dds_schema}}.lek_pr 
where sl_id in (select id from stage.sl_ids_del_{{params.temp_suffix}})
union
select id, master_person_id, period_cd from {{params.dds_schema}}.lek_pr where onk_usl_id in (select id from {{params.dds_schema}}.onk_usl 
where onk_sl_id in (select id from {{params.dds_schema}}.onk_sl where sl_id in (select id from stage.sl_ids_del_{{params.temp_suffix}}) ) ) ;




delete from 
{{params.dds_schema}}.lek_dose d
using stage.lek_pr_ids_del_{{params.temp_suffix}} s 
where d.master_person_id = s.master_person_id and s.period_cd = d.period_cd and d.lek_pr_id = s.id;


delete from 
{{params.dds_schema}}.lek_pr d
using stage.lek_pr_ids_del_{{params.temp_suffix}} s 
where d.master_person_id = s.master_person_id and d.period_cd = s.period_cd and d.id = s.id;




delete from 
{{params.dds_schema}}.mr_usl_n d
using stage.usl_ids_del_{{params.temp_suffix}} s 
where d.master_person_id = s.master_person_id and d.period_cd = s.period_cd and d.usl_id = s.id ;


--!!!dds
delete from 
{{params.dds_schema}}.sank_exp d
using stage.sank_exp_ids_del_{{params.temp_suffix}} s 
where /*!!d.master_person_id = s.master_person_id and*/ d.period_cd = s.period_cd and d.sank_id = s.id ;


delete from {{params.dds_schema}}.sl_code_mes1 d
using stage.sl_ids_del_{{params.temp_suffix}} s 
where d.master_person_id = s.master_person_id and d.period_cd = s.period_cd and d.sl_id = s.id ;



delete from 
{{params.dds_schema}}.sank d
using stage.z_sl_src_ids_del_{{params.temp_suffix}} s 
where /*d.period_cd = s.period_cd and*/ d.z_sl_id = s.z_sl_id ;--period_cd там экспертиз



delete from 
{{params.dds_schema}}.napr d
using stage.sl_ids_del_{{params.temp_suffix}} s 
where d.master_person_id = s.master_person_id and d.period_cd = s.period_cd and d.sl_id = s.id ;


delete from 
{{params.dds_schema}}.cons d
using stage.sl_ids_del_{{params.temp_suffix}} s 
where d.master_person_id = s.master_person_id and d.period_cd = s.period_cd and d.sl_id = s.id ;

   
   
drop table if exists sl_koef_id_01_{{params.temp_suffix}};
create temp table sl_koef_id_01_{{params.temp_suffix}} as
select d.id, d.master_person_id, d.period_cd  from {{params.dds_schema}}.ksg_kpg d
inner join stage.sl_ids_del_{{params.temp_suffix}} s on d.sl_id = s.id ;

delete from 
{{params.dds_schema}}.sl_koef d
using sl_koef_id_01_{{params.temp_suffix}} s 
where d.master_person_id = s.master_person_id and d.period_cd = s.period_cd and d.ksg_kpg_id = s.id ;


drop table if exists ksg_kpg_crit_01_{{params.temp_suffix}};

create temp table ksg_kpg_crit_01_{{params.temp_suffix}} as
select d.id, d.master_person_id, d.period_cd  from {{params.dds_schema}}.ksg_kpg d
inner join stage.sl_ids_del_{{params.temp_suffix}} s on d.sl_id = s.id ;

delete from 
{{params.dds_schema}}.ksg_kpg_crit d
using ksg_kpg_crit_01_{{params.temp_suffix}} s 
where  --period_cd и master_persin расскоментировать после обновления этих полей в dds
    /*d.master_person_id = s.master_person_id and d.period_cd = s.period_cd and */
    d.ksg_kpg_id = s.id ;



delete from 
{{params.dds_schema}}.ksg_kpg d
using stage.sl_ids_del_{{params.temp_suffix}} s 
where d.master_person_id = s.master_person_id and d.period_cd = s.period_cd and d.sl_id = s.id ;



delete from 
{{params.dds_schema}}.med_dev d
using stage.usl_ids_del_{{params.temp_suffix}} s 
where d.master_person_id = s.master_person_id and d.period_cd = s.period_cd and d.usl_id = s.id ;



delete from 
{{params.dds_schema}}.usl d
using stage.usl_ids_del_{{params.temp_suffix}} s 
where d.master_person_id = s.master_person_id and d.period_cd = s.period_cd and d.id = s.id ;


   
drop table if exists b_diag_01_{{params.temp_suffix}};

create temp table b_diag_01_{{params.temp_suffix}} as
select d.id, d.master_person_id, d.period_cd  from {{params.dds_schema}}.onk_sl d
inner join stage.sl_ids_del_{{params.temp_suffix}} s on d.sl_id = s.id ;

delete from 
{{params.dds_schema}}.b_diag d
using b_diag_01_{{params.temp_suffix}} s 
where d.master_person_id = s.master_person_id and d.period_cd = s.period_cd and d.onk_sl_id = s.id ;


drop table if exists b_prot_01_{{params.temp_suffix}};


create temp table b_prot_01_{{params.temp_suffix}} as
select d.id, d.master_person_id, d.period_cd  from {{params.dds_schema}}.onk_sl d
inner join stage.sl_ids_del_{{params.temp_suffix}} s on d.sl_id = s.id ;

delete from 
{{params.dds_schema}}.b_prot d
using b_prot_01_{{params.temp_suffix}} s 
where d.master_person_id = s.master_person_id and d.period_cd = s.period_cd and d.onk_sl_id = s.id ;


drop table if exists onk_usl_01_{{params.temp_suffix}};

create temp table onk_usl_01_{{params.temp_suffix}} as
select d.id, d.master_person_id, d.period_cd  from {{params.dds_schema}}.onk_sl d
inner join stage.sl_ids_del_{{params.temp_suffix}} s on d.sl_id = s.id ;

delete from 
{{params.dds_schema}}.onk_usl d
using onk_usl_01_{{params.temp_suffix}} s 
where d.master_person_id = s.master_person_id and d.period_cd = s.period_cd and d.onk_sl_id = s.id ;



delete from 
{{params.dds_schema}}.onk_sl d
using stage.sl_ids_del_{{params.temp_suffix}} s 
where d.master_person_id = s.master_person_id and d.period_cd = s.period_cd and d.sl_id = s.id ;



delete from 
{{params.dds_schema}}.sl_ds d
using stage.sl_ids_del_{{params.temp_suffix}} s 
where d.master_person_id = s.master_person_id and d.period_cd = s.period_cd and d.sl_id = s.id ;



delete from 
{{params.dds_schema}}.sl_src_ids d
using stage.sl_ids_del_{{params.temp_suffix}} s 
where d.period_cd = s.period_cd and d.sl_id = s.id ;



delete from 
{{params.dds_schema}}.sl d
using stage.sl_ids_del_{{params.temp_suffix}} s 
where d.master_person_id = s.master_person_id and d.period_cd = s.period_cd and d.id = s.id ;



delete from 
{{params.dds_schema}}.z_sl_os_sluch d
using stage.z_sl_src_ids_del_{{params.temp_suffix}} s 
where  d.period_cd = s.period_cd and d.z_s_id = s.z_sl_id ;


delete from 
{{params.dds_schema}}.z_sl_vnov_m d
using stage.z_sl_src_ids_del_{{params.temp_suffix}} s 
where  d.period_cd = s.period_cd and d.z_s_id = s.z_sl_id ;



delete from 
{{params.dds_schema}}.z_sl_src_ids d
using stage.schet_src_ids_del_{{params.temp_suffix}} s 
where  d.period_cd = s.period_cd and d.src01_zl_list_id = s.src01_zl_list_id ;



delete from 
{{params.dds_schema}}.z_sl d
using stage.z_sl_src_ids_del_{{params.temp_suffix}} s 
where/*!! d.master_person_id = s.master_person_id and*/ --!!!
d.period_cd = s.period_cd and d.id = s.z_sl_id ; 


analyze stage.patient_src_ids_del_{{params.temp_suffix}};

delete from {{params.dds_schema}}.patient_src_ids d
using stage.patient_src_ids_del_{{params.temp_suffix}} s 
where d.master_person_id = s.master_person_id and s.period_cd = d.period_cd and d.src01_zl_list_id = s.src01_zl_list_id; --! долго


delete from {{params.dds_schema}}.src01_zap d
using stage.patient_src_ids_del_{{params.temp_suffix}} s 
where s.period_cd = d.period_cd and d.id = s.src01_zap_id;


delete from {{params.dds_schema}}.person d
using stage.patient_src_ids_del_{{params.temp_suffix}} s 
where  d.master_person_id = s.master_person_id   and d.id = s.person_id;


delete from {{params.dds_schema}}.ins_policy d
using stage.patient_src_ids_del_{{params.temp_suffix}} s 
where d.master_person_id = s.master_person_id and d.id = s.ins_policy_id
;


delete from {{params.dds_schema}}.schet_src_ids d
using stage.schet_src_ids_del_{{params.temp_suffix}} s
where s.src01_zl_list_id = d.src01_zl_list_id and s.period_cd={{params.period_cd}} ;



delete from {{params.dds_schema}}.schet d
using stage.schet_src_ids_del_{{params.temp_suffix}} s
where s.schet_id = d.id and s.period_cd={{params.period_cd}} ;

   
   
delete from {{params.dds_schema}}.src01_zl_list d
using stage.schet_src_ids_del_{{params.temp_suffix}} s
where s.src01_zl_list_id = d.id and s.period_cd={{params.period_cd}} ;