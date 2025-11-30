
truncate table dma_calc.w_erzl_insured_a2;


insert into dma_calc.w_erzl_insured_a2
               select
                  coalesce(ins.period, att.period) as period,         -- Дата факта
                  coalesce(ins.region, att.region) as region,     -- Регион СМО где застраховано лицо
                  coalesce(ins.okato_id, att.okato_id) as okato_id,     -- ОКАТО субъекта РФ в котором зарегистрировано СМО
                  coalesce(ins.subject, att.subject) as subject,     -- Наименование субъекта РФ в котором зарегистрировано СМО.
                  coalesce(ins.gender, att.gender) as gender,     --  Пол ЗЛ (застрахованного лица). 1-Мужской, 2-Женский.
                  coalesce(ins.age_y, att.age_y) as age_y,        -- Количество полных лет ЗЛ
                  coalesce(ins.w_status, att.w_status) as w_status,     -- Статус ЗЛ в экономике страны. 1 - Работающий, 0-Не работающий
                  coalesce(ins.rus, att.rus) as rus,        --  Гражданство ЗЛ. 1 - РФ, 2 - не РФ
                  coalesce(ins.smo_cd, att.smo_cd) as smo_cd,        -- Код СМО к которому прикреплено ЗЛ
                  coalesce(ins.nam_smok, att.nam_smok) as nam_smok,     -- Название СМО, короткое
                  coalesce(ins.parent_id, att.parent_id) as parent_id,     -- Код головной организации СМО
                  coalesce(ins.parent_name, att.parent_name) as parent_name,  -- Название головной организации СМО
                  coalesce(ins.pcy_name,  att.pcy_name) as pcy_name,    --  Тип полиса ЗЛ, название. Расшифровка кода типа полиса.
                  --считаем
                  coalesce(ins.qty_all, 0) as qty_all,    -- Количество - ЗЛ всего
                  coalesce(att.qty_death, 0) as qty_death,      -- Количество - ЗЛ умерших.
                  coalesce(ins.qty_nb, 0) as qty_nb,         -- Количество - ЗЛ новорожденных.
                  coalesce(ins.qty_dudl, 0) as qty_dudl,     --  Количество - ЗЛ c ДУДЛ (документ удостоверяющий личность)
                  coalesce(ins.qty_snils, 0) as qty_snils,      --  Количество -  ЗЛ со СНИЛС
                  coalesce(ins.qty_birth, 0) as qty_birth    --  Количество -  ЗЛ рожденных в отчетный период
               from dma_calc.w_erzl_insured_a as ins
                    full join dma_calc.w_erzl_death_a as att on
                                  ins.period       = att.period      --  Дата факта
                              and ins.region       = att.region      -- Регион СМО где застраховано лицо
                              and ins.okato_id  = att.okato_id       -- ОКАТО субъекта РФ в котором зарегистрировано СМО
                              and ins.subject   = att.subject     -- Наименование субъекта РФ в котором зарегистрировано СМО.
                              and ins.gender       = att.gender      --  Пол ЗЛ (застрахованного лица). 1-Мужской, 2-Женский.
                              and ins.age_y     = att.age_y       -- Количество полных лет ЗЛ
                              and ins.w_status  = att.w_status       -- Статус ЗЛ в экономике страны. 1 - Работающий, 0-Не работающий
                              and ins.rus       = att.rus         --  Гражданство ЗЛ. 1 - РФ, 2 - не РФ
                              and ins.smo_cd       = att.smo_cd      -- Код СМО к которому прикреплено ЗЛ
                              and ins.nam_smok  = att.nam_smok       -- Название СМО, короткое
                              and ins.parent_id    = att.parent_id      -- Код головной организации СМО
                              and ins.parent_name  = att.parent_name    -- Название головной организации СМО
                              and ins.pcy_name  = att.pcy_name       --  Тип полиса ЗЛ, название. Расшифровка кода типа полиса.
                              and att.period >='2023-01-01'::date
                              -- and ins.period = '{{params.period}}'::date
                              -- and att.period = '{{params.period}}'::date
;

analyze dma_calc.w_erzl_insured_a2;



delete from dma_calc.w_erzl_insured_a2 a2
 where a2.period < '2023-01-01'::date
    or a2.period > '{{params.period}}'::date
    or a2.period is null
;


