select coalesce(customers.customer_state, 'ВСЕГО'), count(*) as delivered_orders
from raw.customers inner join raw.orders on customers.customer_id = orders.customer_id
where orders.order_status = 'delivered'
group by rollup(customers.customer_state)
order by delivered_orders desc
