
-- Delete old records from dma.kmp_result_job for requested parameters

delete from dma.kmp_result_job k
where k.period_cd = {{params.period_cd}}
    and k.region_cd = {{params.region_cd}}
    and k.rule_code in {{params.rules}};

