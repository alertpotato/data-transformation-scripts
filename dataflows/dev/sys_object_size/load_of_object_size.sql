do $$
/*

Контроль размерности таблиц и других объектов реализован как единый SQL блок без входных и выходных параметров.

Сценарий выполнения состоит из следующих основных пунктов:

    -- Получение текущего размера.
    -- Получение предыдущего размера.
    -- Расчет дельты по формуле: текущий размер - предыдущий размер
    -- Сохранение данных в таблицу dev.sys_object_size

Периодичность выполнения: один раз в день.
Время запуска: после окончания текущего рабочего дня, например с 19:00 до 23:50 МСК.


*/
declare 
    r record;
    m_pre_size_data        numeric[];
    m_pre_size_index       numeric[];
    m_pre_size_dataindex   numeric[];
    v_pre_size_data        numeric;
    v_pre_size_index       numeric;
    v_pre_size_dataindex   numeric;
    v_cur_size_data        numeric;
    v_cur_size_index       numeric;
    v_cur_size_dataindex   numeric;
    v_delta_data           numeric;
    v_delta_index          numeric;
    v_delta_dataindex      numeric;

    -- устанавливаем текущую дату для получения данных
    v_create_date date := current_date;
    is_create_date bool;

    -- предыдущая дата получения размера
    v_pre_create_date date := null;

    -- статус объекта: 1 new, 2 old, 3 del
    v_status int4;

    -- счетчик объектоа
    i int4 := 0; 
begin
    -- сообщаем о начале выполнения
    raise notice 'Старт %', to_char(v_create_date,'dd.mm.yyyy');

    -- запрещаем загрузку прошлой датой. доб. 10.10.2023
    if v_create_date < current_date then
        raise notice 'загрузка прошлой датой запрещена';
        return;
    end if;

    raise notice 'проверяем наличие текущей загрузки';
    -- проверяем наличие текущей загрузки
    select exists(select * from dev.sys_object_size where create_date = v_create_date ) into is_create_date ;
    if is_create_date then
        raise notice 'загрузка уже выполнена. разрешен только один ежедневный запуск.';
        return;
    end if;

    raise notice 'проверяем наличие предыдущей загрузки';
    -- получаем дату предыдущей загрузки для определения дельты
    select max(create_date) into v_pre_create_date from dev.sys_object_size where create_date < v_create_date ;

    -- проверяем наличие предыдущей загрузки
    if v_pre_create_date is not null then
        raise notice 'цикл по данным предыдущей загрузки (сохраняем в массив)';
        -- организуем цикл по данным предыдущей загрузки
        for r in
            -- выполняем запрос
            select object_oid, size_data, size_index, size_dataindex from dev.sys_object_size where create_date = v_pre_create_date
        loop
            -- сохраняем в массив
            m_pre_size_data[r.object_oid]      := r.size_data;
            m_pre_size_index[r.object_oid]     := r.size_index;
            m_pre_size_dataindex[r.object_oid] := r.size_dataindex;
        end loop;
    end if;
    
    raise notice 'цикл по всем объектам хд на текущий момент (рассчитывем дельту и сохраняем в базу)';
    -- организуем цикл по всем объектам хд на текущий момент
    for r in 
        -- получаем размер всех пользовательских таблиц и представлений
        select
            n.nspname                                                 as schema_name,     -- имя схемы
            case c.relkind 
                 when 'r'  then 'Таблица'
                 when 'v'  then 'Представление'    
                 when 'm'  then 'Мат. представление' 
            end                                                       as object_kind,     -- вид объекта
            c.relname                                                 as object_name,     -- имя объекта
            c.oid                                                     as object_oid,      -- oid объекта
            pg_relation_size(c.oid)                                   as size_data,       -- размер данных
            pg_total_relation_size(c.oid)-pg_relation_size(c.oid)     as size_index,      -- размер индексов
            pg_total_relation_size(c.oid)                             as size_dataindex,  -- размер данных + индексы
            u.n_live_tup                                              as total_records    -- количество записей
        from 
            pg_class                      as c
            left join pg_namespace        as n on n.oid = c.relnamespace
            left join pg_stat_user_tables as u on u.relid = c.oid 
        where
            n.nspname not in ('pg_catalog', 'information_schema')
            and c.relkind in ('r','v','m')
            and n.nspname !~ '^pg_toast'
    loop
        begin
            -- счетчик объектов
            i := i + 1;
    
            -- переводим байты в gb
            v_cur_size_data        := r.size_data      / 1024.0 / 1024 / 1024;
            v_cur_size_index       := r.size_index     / 1024.0 / 1024 / 1024;
            v_cur_size_dataindex   := r.size_dataindex / 1024.0 / 1024 / 1024;
    
            -- определяем дельту
            -- получаем предыдущий размер объекта
            v_pre_size_data      := m_pre_size_data[r.object_oid]; 
            v_pre_size_index     := m_pre_size_index[r.object_oid];
            v_pre_size_dataindex := m_pre_size_dataindex[r.object_oid];
            -- проверяем предыдущий размер
            if v_pre_size_dataindex is null then
                -- устанавливаем статус объекта "new"
                v_status := 1;
                -- устанавливаем предыдущее значение размера равным нулю
                v_pre_size_data      := 0; 
                v_pre_size_index     := 0;
                v_pre_size_dataindex := 0;
            else
                -- устанавливаем статус объекта "old"
                v_status := 2;
            end if;
            -- вычисляем дельту по формуле: текущий размер - предыдущий размер
            v_delta_data       := v_cur_size_data      - v_pre_size_data;
            v_delta_index      := v_cur_size_index     - v_pre_size_index;
            v_delta_dataindex  := v_cur_size_dataindex - v_pre_size_dataindex;
    
            if i = 1        then raise notice 'сохраняем данные';       end if;
            if i % 1000 = 0 then raise notice 'обработано записей: %', i; end if;
    
            -- сохраняем данные
            -- сохраняем текущий объект
            insert into dev.sys_object_size 
            (
                create_date, 
                schema_name, 
                object_kind, 
                object_name, 
                object_oid, 
                size_data, 
                size_index, 
                size_dataindex, 
                delta_data, 
                delta_index, 
                delta_dataindex, 
                total_records,
                status
            )
            values
            (
                v_create_date, 
                r.schema_name, 
                r.object_kind, 
                r.object_name, 
                r.object_oid, 
                v_cur_size_data, 
                v_cur_size_index, 
                v_cur_size_dataindex, 
                v_delta_data, 
                v_delta_index, 
                v_delta_dataindex, 
                r.total_records,
                v_status
            );
    
        exception
            when others then
                raise exception 'Ошибка при сохранении текущего объекта. %', sqlerrm;    
        end;
    
    end loop;
    
    raise notice 'обработано записей: %',i;

    raise notice 'добавляем удаленные объекты';

    -- добавляем удаленные объекты (были раньше и нет сейчас)
    begin
        insert into dev.sys_object_size 
        (
            create_date, 
            schema_name, 
            object_kind, 
            object_name, 
            object_oid, 
            size_data, 
            size_index, 
            size_dataindex, 
            delta_data, 
            delta_index, 
            delta_dataindex, 
            total_records,
            status
        )
        select
            v_create_date, 
            schema_name, 
            object_kind, 
            object_name, 
            object_oid, 
            0 as size_data, 
            0 as size_index, 
            0 as size_dataindex, 
            size_data*(-1) as delta_data, 
            size_index*(-1) as delta_index, 
            size_dataindex*(-1) as delta_dataindex,
            total_records,
            3
        from dev.sys_object_size sos 
        where 
            create_date = v_pre_create_date 
            and status in (1,2)
            and object_oid not in (select object_oid from dev.sys_object_size sos where create_date = v_create_date);
    
    exception
        when others then
            raise exception 'Ошибка при сохранении удаленных объектов. %', sqlerrm;    
    end;

    raise notice 'Готово.';

exception
    when others then
        raise exception 'Ошибка в процессе выполнения процедуры. %', sqlerrm;    
end $$;