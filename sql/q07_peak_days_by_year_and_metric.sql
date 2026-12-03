select
    peak_criterion,
    string_agg(purchase_day::text || ' — ' ||
case peak_criterion
    when 'orders' then delivered_orders::text
    when 'items' then items_count::text
    when 'sales' then 'R$ ' || round(product_sales::numeric, 2)::text
end,
    ',' order by purchase_day)
        filter (where extract(year from purchase_day) = 2017) as "2017",
    string_agg(purchase_day::text || ' — ' ||
case peak_criterion
    when 'orders' then delivered_orders::text
    when 'items' then items_count::text
    when 'sales' then 'R$ ' || round(product_sales::numeric, 2)::text
end,
    ',' order by purchase_day)
        filter (where extract(year from purchase_day) = 2018) as "2018"
from (
        (select
        'orders' as peak_criterion,
        date_trunc('day', orders.order_purchase_timestamp)::date as purchase_day,
        count(distinct orders.order_id) as delivered_orders,
        count(order_items.order_item_id) as items_count,
        sum(order_items.price) as product_sales,
        round(sum(order_items.price) / count(distinct orders.order_id), 2) as avg_product_value_per_order
from
    raw.orders join raw.order_items
    using(order_id)
where orders.order_purchase_timestamp >= '2017-01-01' and orders.order_purchase_timestamp < '2018-01-01' and orders.order_status = 'delivered'
group by purchase_day
order by delivered_orders desc
fetch first 1 row with ties)
        union all
        (select
                'items' as peak_criterion,
                date_trunc('day', orders.order_purchase_timestamp)::date as purchase_day,
                count(distinct orders.order_id) as delivered_orders,
                count(order_items.order_item_id) as items_count,
                sum(order_items.price) as product_sales,
                round(sum(order_items.price) / count(distinct orders.order_id), 2) as avg_product_value_per_order
        from
            raw.orders join raw.order_items
            using(order_id)
        where orders.order_purchase_timestamp >= '2017-01-01' and orders.order_purchase_timestamp < '2018-01-01' and orders.order_status = 'delivered'
        group by purchase_day
        order by items_count desc
        fetch first 1 row with ties)
        union all
        (select
                'sales' as peak_criterion,
                date_trunc('day', orders.order_purchase_timestamp)::date as purchase_day,
                count(distinct orders.order_id) as delivered_orders,
                count(order_items.order_item_id) as items_count,
                sum(order_items.price) as product_sales,
                round(sum(order_items.price) / count(distinct orders.order_id), 2) as avg_product_value_per_order
        from
            raw.orders join raw.order_items
            using(order_id)
        where orders.order_purchase_timestamp >= '2017-01-01' and orders.order_purchase_timestamp < '2018-01-01' and orders.order_status = 'delivered'
        group by purchase_day
        order by product_sales desc
        fetch first 1 row with ties)
        union all
        (select
                'orders' as peak_criterion,
                date_trunc('day', orders.order_purchase_timestamp)::date as purchase_day,
                count(distinct orders.order_id) as delivered_orders,
                count(order_items.order_item_id) as items_count,
                sum(order_items.price) as product_sales,
                round(sum(order_items.price) / count(distinct orders.order_id), 2) as avg_product_value_per_order
        from
            raw.orders join raw.order_items
            using(order_id)
        where orders.order_purchase_timestamp >= '2018-01-01' and orders.order_purchase_timestamp < '2018-09-01' and orders.order_status = 'delivered'
        group by purchase_day
        order by delivered_orders desc
        fetch first 1 row with ties)
        union all
        (select
                'items' as peak_criterion,
                date_trunc('day', orders.order_purchase_timestamp)::date as purchase_day,
                count(distinct orders.order_id) as delivered_orders,
                count(order_items.order_item_id) as items_count,
                sum(order_items.price) as product_sales,
                round(sum(order_items.price) / count(distinct orders.order_id), 2) as avg_product_value_per_order
        from
            raw.orders join raw.order_items
            using(order_id)
        where orders.order_purchase_timestamp >= '2018-01-01' and orders.order_purchase_timestamp < '2018-09-01' and orders.order_status = 'delivered'
        group by purchase_day
        order by items_count desc
        fetch first 1 row with ties)
        union all
        (select
                'sales' as peak_criterion,
                date_trunc('day', orders.order_purchase_timestamp)::date as purchase_day,
                count(distinct orders.order_id) as delivered_orders,
                count(order_items.order_item_id) as items_count,
                sum(order_items.price) as product_sales,
                round(sum(order_items.price) / count(distinct orders.order_id), 2) as avg_product_value_per_order
        from
            raw.orders join raw.order_items
            using(order_id)
        where orders.order_purchase_timestamp >= '2018-01-01' and orders.order_purchase_timestamp < '2018-09-01' and orders.order_status = 'delivered'
        group by purchase_day
        order by product_sales desc
        fetch first 1 row with ties)
     ) as peak_days
group by peak_criterion