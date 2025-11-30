-- Полная пересборка витрины
truncate table dma_oms.w_erzl_insured_dm;

insert into dma_oms.w_erzl_insured_dm
               select
                  coalesce(ins.period,att.period) period,         -- Дата факта
                  coalesce(ins.region, att.region) region,     -- Регион СМО где застраховано лицо
                  coalesce(ins.okato_id, att.okato_id) okato_id,     -- ОКАТО субъекта РФ в котором зарегистрировано СМО
                  coalesce(ins.subject, att.subject) subject,     -- Наименование субъекта РФ в котором зарегистрировано СМО.
                  coalesce(ins.gender, att.gender) gender,     --  Пол ЗЛ (застрахованного лица). 1-Мужской, 2-Женский.
                  coalesce(ins.age_y, att.age_y) age_y,        -- Количество полных лет ЗЛ
                  coalesce(ins.w_status, att.w_status) w_status,     -- Статус ЗЛ в экономике страны. 1 - Работающий, 0-Не работающий
                  coalesce(ins.rus, att.rus) rus,        --  Гражданство ЗЛ. 1 - РФ, 2 - не РФ
                  coalesce(ins.smo_cd, att.smo_cd) smo_cd,        -- Код СМО к которому прикреплено ЗЛ
                  coalesce(ins.nam_smok, att.nam_smok) nam_smok,     -- Название СМО, короткое
                  coalesce(ins.parent_id, att.parent_id) parent_id,     -- Код головной организации СМО
                  coalesce(ins.parent_name, att.parent_name) parent_name,  -- Название головной организации СМО
                  coalesce(ins.pcy_name,  att.pcy_name) pcy_name,     --  Тип полиса ЗЛ, название. Расшифровка кода типа полиса.
                  --считаем
                  coalesce(ins.qty_all,0) qty_all,    -- Количество - ЗЛ всего
                  coalesce(ins.qty_death,0) qty_death,      -- Количество - ЗЛ умерших.
--                0 qty_death,      -- Количество - ЗЛ умерших.
                  coalesce(ins.qty_nb,0) qty_nb,         -- Количество - ЗЛ новорожденных.
                  coalesce(att.qty_att,0) qty_att,       --  Количество -  Прикрепленных
                  coalesce(ins.qty_dudl,0) qty_dudl,     --  Количество - ЗЛ c ДУДЛ (документ удостоверяющий личность)
                  coalesce(att.qty_enp,0) qty_enp,       --  Количество -  ЗЛ прикреплённых к МО (медицинской организации)
                  coalesce(att.qty_doctor,0) qty_doctor,       --  Количество -  ЗЛ прикреплённых к врачам HРАНЬШЕ БЫЛО 0 (ноль), не считали
                  coalesce(ins.qty_snils,0) qty_snils,      --  Количество -  ЗЛ со СНИЛС
                  coalesce(ins.qty_birth,0) qty_birth    --  Количество -  ЗЛ рожденных в отчетный период
               from dma_calc.w_erzl_insured_a2 as ins
                    full join dma_calc.w_erzl_attached_a as att on
                         ins.period = att.period      --  Дата факта
                     and ins.region = att.region      -- Регион СМО где застраховано лицо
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
                     and ins.period = '{{params.period}}'::date
;


analyze dma_oms.w_erzl_insured_dm;
