insert into kmp.dm_sl_f
select 
	st.*,
	f2.tfoms_id as nsi_f002_tfoms_id,
	f1.id as nsi_f001_id,
	kk.ksg_id,
	nsi_v002.b_id as nsi_v002_b_id,
	nsi_v006.b_id as nsi_v006_b_id,
	nsi_v008.b_id AS nsi_v008_b_id,
	nsi_v009.b_id AS nsi_v009_b_id,
	nsi_v014.b_id as nsi_v014_b_id,
	nsi_v019.b_id as nsi_v019_b_id,
	nsi_v023.cd as nsi_v023_cd,
	nsi_v027.b_id as nsi_v027_b_id
from 
	kmp.st_sl_f  st
	left outer join dds.nsi_f001 f1 on (f1.region_cd::numeric = st.region_cd and f1.end_dt='2999-01-01'::date)
	left outer join dds.ksg_kpg as kk on kk.master_person_id = st.master_person_id  and kk.sl_id = st.sl_id
	inner join dds.nsi_f002 f2 on f2.id = st.plat_id 
	inner join dds.nsi_v002 on st.profil_id = nsi_v002.id
	inner join dds.nsi_v006 on st.usl_ok_id = nsi_v006.id
	left outer join dds.nsi_v008 on st.vidpom_id = nsi_v008.id
	inner join dds.nsi_v009 ON st.rslt_id = nsi_v009.id
	inner join dds.nsi_v014 on st.for_pom_id = nsi_v014.id 
	inner join dds.nsi_v019 on st.metod_hmp_id = nsi_v019.id
	LEFT OUTER JOIN dds.nsi_v023 on nsi_v023.id = kk.ksg_id
	inner join dds.nsi_v027 on nsi_v027.id = st.c_zab_id
where 
	st.period_cd = {{ params.period_cd }}
