create table stage.disease_contraindications_stage_{{ params.period_cd }}(
    mkb10_cd text null,
    mkb10_name text null,
    lek_cd text null,
    lek_name text null,
    severity_level numeric(1) null,
    severity_name text null
)