create table stage.{{params.table_name}}_{{params.temp_suffix}} as
select
    trim(ppcy.spolis) as spolis,
    trim(ppcy.npolis) as npolis,
    ppcy.ods_id,
    ppcy.tfoms,
    l.period AS period,
    ppcy.lpu_id,
    ppcy.zl_list_id,
    ppcy.zap_id,
    ppcy.pmp_patient_type::numeric AS pmp_patient_type,
    ppcy.pmp_patient_id,
    trim(ppcy.enp) as enp,
    ppcy.id_pac,
    ppcy.vpolis::numeric AS vpolis,
    ppcy.st_okato,
    ppcy.smo,
    ppcy.smo_ogrn,
    ppcy.smo_ok,
    ppcy.smo_nam,
    ppcy.inv::numeric AS inv,
    ppcy.mse::numeric AS mse,
    ppcy.novor,
    ppcy.vnov_d::numeric AS vnov_d,
    ppcy.dr::date as dr_pers,
    ppcy.w::numeric(1) as pol,
	ppcy.zl_list_id doc_ods_id,
	coalesce(tpcy.master_person_id, 0) master_person_id
from {{params.ods_schema}}.zap_patient ppcy
inner join stage.head_zl_list_{{params.temp_suffix}} l on l.doc_ods_id = ppcy.zl_list_id
left join stage.master_person_identification_{{params.temp_suffix}} tpcy 
    on ppcy.zl_list_id = tpcy.zl_list_id and ppcy.ods_id = tpcy.ods_id 
--left join {{params.ods_schema}}.pers_data pd on (coalesce(ppcy.enp, npolis) = pd.ods_id)
distributed by (doc_ods_id);
