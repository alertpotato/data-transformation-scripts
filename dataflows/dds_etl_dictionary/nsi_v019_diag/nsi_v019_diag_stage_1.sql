CREATE table stage.nsi_v019_diag_tmp as 

with diagns as(
	select * from  --Теперь 57817 rows
		(select id as hm_id, 
			   unnest(string_to_array(regexp_replace(
			regexp_replace(regexp_replace(regexp_replace(regexp_replace(regexp_replace(case when diag like '%;' then left(diag,length(diag)-1) else diag end, '\s', '', 'g'), 'C42.2', '', 'g'), 'M1.8', '', 'g'), 'Т59', 'T59', 'g'), 'CC43.1', 'C43.1', 'g')
								   , ',', ';', 'g'), ';')) AS diag,
			start_dt, end_dt
		from dds.nsi_v019 as dds9
		) d 
	where diag != ''
)
SELECT  
	 v19.hm_id
	, case when v19.diag is null then 0   
			when mkb.id is null then mkb_split.id
			else mkb.id end as ds_id
/* -- дополнительно для проверки кода МКБ  
	, case when v19.diag is null then '0'   
			when mkb.id is null then mkb_split.cd
			else mkb.cd end as ds_cd
*/
	, v19.start_dt
	, v19.end_dt
FROM diagns as v19
LEFT JOIN (
		select id, b_id, cd from
			(select id, b_id, cd, RANK() OVER (PARTITION BY cd ORDER BY end_dt DESC) rank from dds.nsi_mkb10) mkb_rank
		where rank = 1 
		) mkb
	ON mkb.cd = v19.diag
---Для случая, когда указан диагноз верхнего уровня
left JOIN (
		select id, b_id, cd from
		(select id, b_id, cd, RANK() OVER (PARTITION BY cd ORDER BY end_dt DESC) rank from dds.nsi_mkb10) mkb_rank
		where rank = 1 
		) mkb_split
	ON mkb_split.cd = left(v19.diag, 3) and mkb.id is null 
order by hm_id, ds_id
;