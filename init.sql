use CarHire_db;
create TABLE cars (
    id INT PRIMARY KEY AUTO_INCREMENT,
    Make VARCHAR(50),
    Model VARCHAR(50),
    Seats INT,
    year INT NOT NULL,
    color VARCHAR(30),
    registration_number VARCHAR(20) NOT NULL UNIQUE,
    daily_rate DECIMAL(10,2) NOT NULL,
    status ENUM('Available','Booked')
           DEFAULT 'Available'
);

CREATE TABLE Customers (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    phone VARCHAR(20) NOT NULL UNIQUE,
    license_number VARCHAR(30) NOT NULL UNIQUE,
    address VARCHAR(200),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE Bookings (
    booking_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    id INT NOT NULL,
    pickup_date DATE NOT NULL,
    return_date DATE NOT NULL,
    total_price DECIMAL(10,2) NOT NULL,
    booking_status ENUM('Confirmed','Completed','Cancelled')
    DEFAULT 'Confirmed',
    CONSTRAINT fk_booking_customer
    FOREIGN KEY (customer_id)
    REFERENCES Customers(customer_id),
    CONSTRAINT fk_booking_car
        FOREIGN KEY (id)
        REFERENCES Cars(id),
    CONSTRAINT chk_dates
        CHECK (return_date >= pickup_date)
);
CREATE TABLE Payments (
    payment_id INT AUTO_INCREMENT PRIMARY KEY,
    booking_id INT NOT NULL,
    amount DECIMAL(10,2) NOT NULL,
    payment_date DATE NOT NULL,
    payment_method ENUM('Cash','Card','PayPal')NOT NULL,
    payment_status ENUM('Paid','Pending','Refunded')DEFAULT 'Pending',
    CONSTRAINT fk_payment_booking FOREIGN KEY (booking_id) REFERENCES Bookings(booking_id)
);
CREATE TABLE Reviews (
    review_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    id INT NOT NULL,
    rating INT NOT NULL,
    comment TEXT,
    review_date DATE DEFAULT (CURRENT_DATE),
    CONSTRAINT fk_review_customer
        FOREIGN KEY (customer_id)
        REFERENCES Customers(customer_id),
    CONSTRAINT fk_review_car
        FOREIGN KEY (id)
        REFERENCES Cars(id),
    CONSTRAINT chk_rating
        CHECK (rating BETWEEN 1 AND 5)
);
INSERT INTO cars 
(id, Make, Model, Seats, year, color, registration_number, daily_rate, status)
VALUES
(101,'Toyota','Corolla', 5, 2022, 'White','KBC435R',55.00,'Available'),
(102, 'Honda','Civic', 5, 2023, 'Black','KDE056J',60.00,'Available'),
(103, 'BMW','320i', 4, 2021, 'Blue','KDH989L',95.00,'Booked'),
(104, 'Mercedes','C200', 4, 2022, 'Silver','KLR111H',110.00,'Booked'),
(105, 'Ford','Focus', 4, 2020, 'Red','KAC222C',50.00,'Available');

ALTER TABLE cars 
   ADD COLUMN year INT NOT NULL,
   ADD COLUMN color VARCHAR(30),
   ADD COLUMN registration_number VARCHAR(20) NOT NULL,
   ADD COLUMN daily_rate DECIMAL(10,2) NOT NULL,
   ADD COLUMN status ENUM('Available', 'Booked') DEFAULT 'Available';

   INSERT INTO Customers
(customer_id, first_name, last_name, email, phone, license_number, address, created_at)
VALUES
(201, 'Mike','Mondo','Mondomike@email.com','0720687168','DL1001','12 Buckow Chausee', '2026-01-15 13:30:00'),
(202, 'Matilda','Mwendee','mwendee12@email.com','0167896743','DL1002','45 Waldstrasse', '2026-02-01 11:13:00'),
(203, 'Jimmy','Beamson','jeambeam@email.com','0176567573','DL1003','18 Wilmersdorf', '2026-02-01 14:25:00'),
(204, 'Sophia','Thefirst','sophia1st@email.com','0178672550','DL1004','20 Krumme lanke', '2026-02-01 09:30:00'),
(205, 'Gia','Daniella','daniel.jDgia2026@email.com','0181765586','DL1005','5 Green Lane', '2026-02-03 16:40:00');

INSERT INTO Bookings
(Booking_id, customer_id, id, pickup_date,
return_date, total_price, booking_status)
VALUES
(111, 201,105,'2026-07-05','2026-07-08',165.00,'Confirmed'),
(122, 205,102,'2026-09-17','2026-09-18',170.00,'Confirmed'),
(125, 204,103, '2026-08-09','2026-08-11',285.00,'confirmed');

INSERT INTO Payments
(payment_id, booking_id, amount, payment_date,
payment_method, payment_status)
VALUES
(501, 111,165.00,'2026-07-04','Card','Paid')

INSERT INTO Reviews
(review_id, customer_id, id, rating, comment, review_date)
VALUES
(701,201,105, 5, 'Excellent car and smooth ride.', '2026-07-08')

CREATE TRIGGER after_payment_update
AFTER UPDATE ON payments
FOR EACH ROW
BEGIN
    -- Check if the payment status just changed to 'Paid'
    IF NEW.payment_status = 'Paid' AND OLD.payment_status <> 'Paid' THEN
        
        -- Update the car linked to this booking to make it unavailable
        UPDATE cars 
        SET status = 'Booked'
        WHERE car_id = (
            SELECT id 
            FROM bookings 
            WHERE booking_id = NEW.booking_id
        );
        
    END IF;
END;

CREATE VIEW active_rentals_summary AS SELECT
    b.booking_id,
    CONCAT (c.first_name,' ', c.last_name) AS customer_name,
    CONCAT(car.Make, ' ', car.Model) AS car_rented,
    car.registration_number,
    b.pickup_date,
    b.return_date,
    b.total_price
FROM bookings b
JOIN customers c ON b.customer_id = c.customer_id
JOIN cars car ON b.id = car.id
WHERE b.booking_status = 'Confirmed';

CREATE INDEX idx_car_registration ON cars(registration_number);
CREATE INDEX idx_booking_dates ON bookings(pickup_date, return_date);

