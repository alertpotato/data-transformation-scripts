create table stage.drug_drug_interactions_stage_{{ params.period_cd }} (
	cd1 bpchar(6) null,
	name1 varchar(300) null,
	cd2 bpchar(6) null,
	name2 varchar(300) null,
	risk numeric(38) null,
	days  numeric(38) null
)