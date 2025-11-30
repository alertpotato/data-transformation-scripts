
-- Delete old records from dma.kmp_dashbord_gl_period for requested parameters

delete from dma.kmp_dashbord_gl_period k
where k.period_cd = {{params.period_cd}}
    and k.region_cd = {{params.region_cd}}
;