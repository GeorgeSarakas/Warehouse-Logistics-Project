--Creating product catalog
CREATE TABLE products (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(100),
    category VARCHAR(50),
    unit_cost DECIMAL(10,2)
);

--Creating warehouse stock per zone
CREATE TABLE inventory_snapshots (
    snapshot_date DATE,
    product_id INT,
    quantity_on_hand INT,
    warehouse_zone VARCHAR(10)
);

--Creating Orders history
CREATE TABLE order_fulfillments (
    order_id INT,
    product_id INT,
    order_date DATE,
    picked_date DATE,
    shipped_date DATE,
    status VARCHAR(20),
    requested_quantity INT
);

--Now import the products
INSERT INTO products VALUES 
(101, 'Asus Monitor 24', 'Monitors', 150.00),
(102, 'Logitech G Pro Mouse', 'Peripherals', 80.00),
(103, 'HP ProDesk PC', 'Computers', 450.00),
(104, 'Kingston SSD 1TB', 'Storage', 60.00);

--Import stock(1 anomaly)
INSERT INTO inventory_snapshots VALUES 
('2026-05-01', 101, 50, 'Zone A'),
('2026-05-01', 102, -5, 'Zone B'), --<-- The first anomaly(-5) negative stock
('2026-05-01', 103, 12, 'Zone A'),
('2026-05-01', 104, 0, 'Zone C');

--Import orders(2 anomalies)
INSERT INTO order_fulfillments VALUES 
(1001, 101, '2026-05-10', '2026-05-10', '2026-05-11', 'Shipped', 2),
(1002, 103, '2026-05-11', NULL, '2026-05-13', 'Shipped', 1),        --<--Null picked_date but shipped
(1003, 104, '2026-05-01', '2026-05-28', '2026-05-29', 'Shipped', 5), --<--28 days delay due to 0 stock
(1004, 102, '2026-05-12', NULL, NULL, 'Pending', 1);

-- DATA AUDIT:Calculate stock value and flag data quality issues
SELECT 
    i.product_id,
    p.product_name,
    i.quantity_on_hand AS raw_stock,
    p.unit_cost,
    
    --ANOMALY FIX:If stock is negative, treat it as 0 for inventory valuation
    CASE 
        WHEN i.quantity_on_hand < 0 THEN 0
        ELSE i.quantity_on_hand
    END AS adjusted_stock,
    
    --Calculate adjusted stock value
    CASE 
        WHEN i.quantity_on_hand < 0 THEN 0
        ELSE i.quantity_on_hand * p.unit_cost
    END AS adjusted_stock_value,
    
    --DATA QUALITY FLAG:Alert the manager about the glitch
    CASE 
        WHEN i.quantity_on_hand < 0 THEN 'DATA QUALITY ERROR: Negative Stock Detected'
        ELSE 'OK'
    END AS data_quality_status

FROM inventory_snapshots i
INNER JOIN products p ON i.product_id = p.product_id;

--DATA AUDIT:Check for scanning gaps and process errors in orders
SELECT 
    order_id,
    product_id,
    order_date,
    picked_date,
    shipped_date,
    status,
    
    --DATA QUALITY FLAG: Detect missing scans
    CASE 
        WHEN status = 'Shipped' AND picked_date IS NULL THEN 'PROCESS ERROR: Shipped without Picking Scan'
        WHEN shipped_date < order_date THEN 'SYSTEM ERROR: Shipped before Order Date'
        ELSE 'OK'
    END AS order_quality_status

FROM order_fulfillments;

--DATA AUDIT:Identify fulfillment anomalies and execution delays
SELECT 
    order_id,
    product_id,
    order_date,
    shipped_date,
    (shipped_date - order_date) AS days_to_ship,
    
    --BUSINESS LOGIC FLAG:Separate normal warehouse work from supply chain issues
    CASE 
        WHEN (shipped_date - order_date) > 7 THEN 'OUT OF STOCK ANOMALY: Extreme Delay Detected'
        ELSE 'Normal Fulfillment'
    END AS operational_status

FROM order_fulfillments
WHERE status = 'Shipped';

-- MASTER VIEW: Cleaned Logistics & Inventory Analytics
WITH CleanedInventory AS (
    --CTE 1:Clean and adjust inventory snapshots
    SELECT 
        product_id,
        warehouse_zone,
        quantity_on_hand AS raw_stock,
        CASE 
            WHEN quantity_on_hand < 0 THEN 0 
            ELSE quantity_on_hand 
        END AS adjusted_stock
    FROM inventory_snapshots
),

CleanedOrders AS (
    --CTE 2:Calculate operational metrics and flag anomalies
    SELECT 
        order_id,
        product_id,
        order_date,
        shipped_date,
        status,
        (shipped_date - order_date) AS raw_days_to_ship,
        --Exclude out-of-stock anomalies from normal warehouse performance
        CASE 
            WHEN (shipped_date - order_date) > 7 THEN 'Out of Stock Anomaly'
            ELSE 'Normal Operational Flow'
        END AS operational_flag
    FROM order_fulfillments
    WHERE status = 'Shipped'
)

--FINAL OUTPUT:Combine everything for the Business Report
SELECT 
    co.order_id,
    p.product_name,
    p.category,
    co.raw_days_to_ship,
    co.operational_flag,
    ci.adjusted_stock,
    (ci.adjusted_stock * p.unit_cost) AS current_stock_value
FROM CleanedOrders co
INNER JOIN products p ON co.product_id = p.product_id
INNER JOIN CleanedInventory ci ON co.product_id = ci.product_id;

--END OF QUERY--


