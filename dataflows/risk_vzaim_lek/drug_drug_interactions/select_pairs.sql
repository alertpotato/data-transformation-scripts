select
    cd1,
    name1,
    cd2,
    name2
from
    stage.risk_vzaim_lek_drug_drug_crossover_{{ params.period_cd }}
group by
    cd1,
    name1,
    cd2,
    name2