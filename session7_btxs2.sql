DROP SCHEMA IF EXISTS xs2 CASCADE;
CREATE SCHEMA xs2;
SET search_path TO xs2;
CREATE TABLE customer (
                          customer_id SERIAL PRIMARY KEY,
                          full_name VARCHAR(100),
                          country VARCHAR(50),
                          age INT
);

CREATE TABLE tour (
                      tour_id SERIAL PRIMARY KEY,
                      tour_name VARCHAR(100),
                      category VARCHAR(50),
                      base_price DECIMAL(10,2)
);

CREATE TABLE booking (
                         booking_id SERIAL PRIMARY KEY,
                         customer_id INT REFERENCES customer(customer_id),
                         tour_id INT REFERENCES tour(tour_id),
                         booking_date DATE,
                         num_people INT,
                         total_cost DECIMAL(10,2),
                         status VARCHAR(20) -- 'confirmed', 'canceled'
);
-- Thêm dữ liệu vào bảng customer
INSERT INTO customer (full_name, country, age) VALUES
                                                   ('Nguyen Van Nam', 'Vietnam', 21),
                                                   ('Tran Thi Hoa', 'Vietnam', 25),
                                                   ('John Smith', 'USA', 34),
                                                   ('Yuki Tanaka', 'Japan', 29),
                                                   ('Maria Gonzalez', 'Spain', 40);

-- Thêm dữ liệu vào bảng tour
INSERT INTO tour (tour_name, category, base_price) VALUES
                                                       ('Ha Long Bay Cruise', 'Nature', 120.00),
                                                       ('Sapa Trekking Adventure', 'Adventure', 150.00),
                                                       ('Hanoi City Tour', 'Culture', 60.00),
                                                       ('Da Nang Beach Holiday', 'Relax', 200.00),
                                                       ('Hue Ancient Capital', 'History', 80.00);

-- Thêm dữ liệu vào bảng booking
INSERT INTO booking (customer_id, tour_id, booking_date, num_people, total_cost, status) VALUES
                                                                                             (1, 1, '2025-06-10', 2, 240.00, 'confirmed'),
                                                                                             (2, 3, '2025-07-05', 1, 60.00, 'confirmed'),
                                                                                             (3, 2, '2025-08-15', 4, 600.00, 'canceled'),
                                                                                             (4, 5, '2025-09-12', 2, 160.00, 'confirmed'),
                                                                                             (5, 4, '2025-10-01', 3, 600.00, 'confirmed');

CREATE INDEX idx_tour_id_status on booking(tour_id,status);
CREATE INDEX idx_confirmed_status on booking(status)
WHERE status ='confirmed';
CREATE INDEX idx_tour_name on tour(lower(tour.tour_name));


CREATE VIEW v_tour_revenue AS
SELECT t.category,
       SUM(b.total_cost) AS total_revenue,
       COUNT(DISTINCT b.customer_id) AS num_customers
FROM tour t
JOIN booking b on t.tour_id = b.tour_id
WHERE b.status = 'confirmed'
GROUP BY t.category;


CREATE MATERIALIZED VIEW mv_tour_revenue_monthly as
SELECT TO_CHAR(DATE_TRUNC('month', b.booking_date), 'YYYY-MM') AS thang,
       t.category,
       sum(b.total_cost) as doanh_thu
FROM booking b join tour t on t.tour_id = b.tour_id
GROUP BY t.category,thang;

SELECT t.category,mv_tour_revenue_monthly.thang,mv_tour_revenue_monthly.doanh_thu
FROM tour t join booking b on t.tour_id = b.tour_id
            join mv_tour_revenue_monthly on thang =TO_CHAR(DATE_TRUNC('month', b.booking_date), 'YYYY-MM')
ORDER BY mv_tour_revenue_monthly.doanh_thu
LIMIT 3





