select
    cast(dateadd(day, row_number() over (order by seq4()) - 1, cast('2007-01-01' as date)) as date) as date_day
from table(generator(rowcount => 9132))