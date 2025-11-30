create table stage.{{params.table_name}}_{{params.temp_suffix}} as
select * from (
    select 
        nextval('{{params.dds_schema}}.{{params.table_name}}_id_seq'::regclass) as id,
        zst.id as z_sl_id,
        zst.z_sl_id as src01_z_sl_id,
        zss.sl_id as sl_b_id,
        zst.ins_policy_id,
        zst.person_id,
        zst.master_person_id,
        case
            when zss.vid_hmp is null then 0
            when v018.id is null then -1
            else v018.id
        end as vid_hmp_id, 
        vid_hmp vid_hmp_id_ods,
        zss.vid_hmp as vid_hmp,
        case
            when zss.metod_hmp is null then 0
            when v019.id is null then -1
            else v019.id
        end as metod_hmp_id, 
        zss.metod_hmp metod_hmp_id_ods,
        zss.metod_hmp as metod_hmp,
        zss.lpu_1,
        zss.podr as podr_cd,
        cast(null as text) as podr_name,
        case
            when zss.profil is null then 0
            when v002.id is null then -1
            else v002.id
        end as profil_id, 
        zss.profil profil_id_ods,
        zss.profil::numeric as profil,
        case
            when zss.profil_k::numeric is null then 0
            when v020.id is null then -1
            else v020.id
        end as profil_k_id, 
        zss.profil_k::numeric profil_k_id_ods,
        zss.profil_k as profil_k,
        case
            when zss.det::numeric = 0 then 0
            when zss.det::numeric is null then 0
            else 1
        end as det_flg,
        zss.det::numeric as det,
        case
            when zss.p_cel is null then 0
            when v025.id is null then -1
            else v025.id
        end as p_cel_id,
        zss.p_cel as p_cel_id_ods,
        zss.tal_d::date as tal_dt,
        zss.tal_num,
        zss.tal_p::date as tal_p_dt,
        zss.nhistory,
        zss.p_per::numeric as p_per_cd,
        zss.date_1::date as in_dt,
        zss.date_2::date as out_dt,
        zss.kd::numeric as kd,
        zss.wei::numeric as wei,
        case
            when zss.c_zab::numeric is null then 0
            when v027.id is null then -1
            else v027.id
        end as c_zab_id, zss.c_zab::numeric c_zab_id_ods,
        zss.c_zab::numeric as c_zab,
        zss.ds_onk::numeric as ds_onk_flg,
        case
            when zst.type_dat_id in (3, 10) then case
                                                     when zss.pr_d_n::numeric is null then 0
                                                     when nd2.id is null then -1
                                                     else nd2.id
                                                 end
            else case
                    when zss.dn::numeric is null then 0
                    when nd.id is null then -1
                    else nd.id
                 end
        end as dn_id,
        case 
            when zst.type_dat_id in (3,10) and nd2.id is null then zss.pr_d_n::numeric 
            when nd.id is null then zss.dn::numeric 
            else coalesce(zss.pr_d_n::numeric,zss.dn::numeric) 
        end as dn_id_ods,
        zss.pr_d_n::numeric as pr_d_n,
        zss.dn::numeric as dn,
        zss.code_mes_2 as mes2_cd,
        zss.reab::numeric as reab_flg,
        case
            when zss.prvs::numeric is null then 0
            when v021.id is null then -1
            else v021.id
        end as prvs_id,  
        zss.prvs::numeric as prvs_id_ods,
        zss.vers_spec,
        zss.iddokt as dokt_id,
        zss.ed_col::numeric as ed_col,
        zss.tarif::numeric as tarif,
        zss.sum_m::numeric as sum_m,
        zss.commentsl,
        cast(null as numeric) as ill_act_cd /*рмп*/,
        cast(0 as numeric) as ill_reason_id /*рмп*/,
        case
            when zss.metod_hmp is null then 0
            when v019.hgr_num is null then -1
            else v019.hgr_num
        end as gr_hmp_id, 
        zss.metod_hmp gr_hmp_id_ods,
        v019.modp_id as model_hmp_id,
        cast(null as numeric) as lech_hmp_id /*рмп*/,
        cast(null as numeric) as dzp /*рмп*/,
        cast(null as numeric) as nfz /*рмп*/,
        zst.region_cd,
        {{params.period_cd}} as period_cd,
        zss.ods_id as slid,
        zst.zap_id,
        zss.ds0,
        zss.ds1,
        zss.ds1_pr::numeric as ds1_pr,
        zss.zl_list_id,
        l.period as period,
        zss.metod_hmp as metod_hmp_cd,
        zss.vid_hmp as vid_hmp_cd,
        zss.ods_id,
        zss.zl_list_id doc_ods_id,
        zss.disp disp_flg_src,
        case
            when zss.disp ~ '^[0-9]*\+$' then cast(zss.disp as numeric)
            when zss.disp is not null then 1
            else null
        end as disp_flg,
        row_number() over(partition by zss.ods_id , zss.metod_hmp, zss.vid_hmp, zss.ds1 order by v019.id) as rnk,
        zst.usl_ok_id,
		zss.dn_next_dt::date as dn_next_dt,
		zss.type_amb::numeric as type_amb_cd,
		zss.reab_score::numeric as reab_score

    from {{params.ods_schema}}.z_sl_sl zss
    inner join stage.head_zl_list_{{params.temp_suffix}} l on l.doc_ods_id = zss.zl_list_id
    inner join stage.z_sl_{{params.temp_suffix}} zst on (zst.z_sl_id = zss.z_sl_id)
    left join dds.nsi_v018 v018 on (v018.cd = zss.vid_hmp and zss.date_2::date between v018.start_dt and v018.end_dt)
    left join dds.nsi_v002 v002 on (
        v002.b_id = zss.profil::numeric and l.period between v002.start_dt and v002.end_dt
    )
    left join dds.nsi_v020 v020 on (
        v020.b_id = zss.profil_k::numeric and l.period between v020.start_dt and v020.end_dt
    )
    left join dds.nsi_v025 v025 on (v025.cd = zss.p_cel and l.period between v025.start_dt and v025.end_dt)
    left join dds.nsi_v027 v027 on (
        v027.b_id = zss.c_zab::numeric and l.period between v027.start_dt and v027.end_dt
    )
    left join dds.nsi_v021 v021 on (
        v021.b_id = zss.prvs::numeric and l.period between v021.start_dt and v021.end_dt
    )
    left join dds.nsi_dn nd on (nd.id = zss.dn::numeric and l.period between nd.start_dt and nd.end_dt)
    left join dds.nsi_dn nd2 on (nd2.id = zss.pr_d_n::numeric and l.period between nd2.start_dt and nd2.end_dt)
    left join (
        select distinct
            mv.b_id as id_method,
            cast(nv.b_id as text) as id_name,
            cast(vv.finance as numeric) as finance,
            vv.group_cd as hgr_num,
            vv.start_dt,
            vv.end_dt
        from dds.nsi_vid_vmp vv
        left join dds.nsi_method_vmp mv on mv.id = vv.method_vmp_id
        left join dds.nsi_name_vid_vmp nv on nv.id = vv.name_vid_vmp_id
        ) v on v.id_method::text = zss.metod_hmp
        and v.id_name = zss.vid_hmp
        and v.finance = round(zss.tarif::numeric)::int4
        and (l.period between v.start_dt and v.end_dt)
    left join dds.nsi_v019 v019 on (
                v019.b_id::text = zss.metod_hmp
            and v019.hvid_cd = zss.vid_hmp
            and v019.hgr_num = v.hgr_num
--по справочнику v_019 
--смотрим на диагноз основной в счете и проверяем по v019 по полю diag, берем min(id) из записей с таким вид+метод+диагноз:
            and v019.diag like '%'||zss.ds1||'%' 
            and l.period between v019.start_dt and v019.end_dt
    )
 ) t where rnk = 1 
 distributed by (doc_ods_id);
