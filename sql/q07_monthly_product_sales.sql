select
    date_trunc('month', orders.order_purchase_timestamp)::date as purchase_month,
    count(distinct orders.order_id) as delivered_orders,
    count(order_items.order_item_id) as items_count,
    sum(order_items.price) as product_sales,
    round(sum(order_items.price) / count(distinct orders.order_id), 2) as avg_product_value_per_order
from
    raw.orders join raw.order_items
    using(order_id)
where orders.order_purchase_timestamp >= '2017-01-01' and orders.order_purchase_timestamp < '2018-09-01' and orders.order_status = 'delivered'
group by purchase_month
ORDER BY purchase_month asc
