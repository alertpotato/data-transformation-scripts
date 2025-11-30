create table stage.nsi_f011_tmp as
SELECT iddoc b_id
     ,docname name
     ,docser doc_series_mask
     ,docnum doc_num_mask
,COALESCE(datebeg,'01.01.2000') start_dt
,case when cast(COALESCE(dateend,'01.01.2999') as date)>now() then '01.01.2999' else COALESCE(dateend,'01.01.2999') end as end_dt
FROM ods_nsi.nsi_f011
;