-- ============================================================
-- Little Lemon Restaurant Database Schema
-- ============================================================

CREATE DATABASE IF NOT EXISTS LittleLemonDB;
USE LittleLemonDB;

-- ============================================================
-- TABLE: Customers
-- ============================================================
CREATE TABLE IF NOT EXISTS Customers (
    CustomerID      VARCHAR(20)  NOT NULL,
    CustomerName    VARCHAR(100) NOT NULL,
    City            VARCHAR(100),
    Country         VARCHAR(100),
    PostalCode      VARCHAR(20),
    CountryCode     VARCHAR(10),
    PRIMARY KEY (CustomerID)
);

-- ============================================================
-- TABLE: MenuItems  (Starters, Mains, Desserts, Drinks, Sides)
-- ============================================================
CREATE TABLE IF NOT EXISTS MenuItems (
    MenuItemID      INT          NOT NULL AUTO_INCREMENT,
    CourseName      VARCHAR(100),
    CuisineName     VARCHAR(100),
    StarterName     VARCHAR(100),
    DessertName     VARCHAR(100),
    Drink           VARCHAR(100),
    Sides           VARCHAR(100),
    PRIMARY KEY (MenuItemID)
);

-- ============================================================
-- TABLE: Bookings
-- ============================================================
CREATE TABLE IF NOT EXISTS Bookings (
    BookingID       INT          NOT NULL AUTO_INCREMENT,
    CustomerID      VARCHAR(20)  NOT NULL,
    BookingDate     DATE         NOT NULL,
    TableNo         INT          NOT NULL DEFAULT 1,
    NumGuests       INT          NOT NULL DEFAULT 1,
    PRIMARY KEY (BookingID),
    FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID)
        ON UPDATE CASCADE ON DELETE RESTRICT
);

-- ============================================================
-- TABLE: Orders
-- ============================================================
CREATE TABLE IF NOT EXISTS Orders (
    OrderID         VARCHAR(20)  NOT NULL,
    OrderDate       DATE         NOT NULL,
    DeliveryDate    DATE,
    CustomerID      VARCHAR(20)  NOT NULL,
    MenuItemID      INT          NOT NULL,
    Quantity        INT          NOT NULL DEFAULT 1,
    Cost            DECIMAL(10,2),
    Sales           DECIMAL(10,2),
    Discount        DECIMAL(10,2),
    DeliveryCost    DECIMAL(10,2),
    PRIMARY KEY (OrderID),
    FOREIGN KEY (CustomerID)  REFERENCES Customers(CustomerID)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    FOREIGN KEY (MenuItemID)  REFERENCES MenuItems(MenuItemID)
        ON UPDATE CASCADE ON DELETE RESTRICT
);

-- ============================================================
-- TABLE: OrderDeliveryStatus  (optional tracking table)
-- ============================================================
CREATE TABLE IF NOT EXISTS OrderDeliveryStatus (
    StatusID        INT          NOT NULL AUTO_INCREMENT,
    OrderID         VARCHAR(20)  NOT NULL,
    DeliveryDate    DATE,
    Status          VARCHAR(50)  DEFAULT 'Pending',
    PRIMARY KEY (StatusID),
    FOREIGN KEY (OrderID) REFERENCES Orders(OrderID)
        ON UPDATE CASCADE ON DELETE CASCADE
);

-- ============================================================
-- STORED PROCEDURE: GetMaxQuantity
-- Returns the maximum quantity ordered in a single order
-- ============================================================
DROP PROCEDURE IF EXISTS GetMaxQuantity;
DELIMITER //
CREATE PROCEDURE GetMaxQuantity()
BEGIN
    SELECT MAX(Quantity) AS `Max Quantity in Order`
    FROM Orders;
END //
DELIMITER ;

-- ============================================================
-- STORED PROCEDURE: ManageBooking
-- Checks whether a table is already booked on a given date
-- ============================================================
DROP PROCEDURE IF EXISTS ManageBooking;
DELIMITER //
CREATE PROCEDURE ManageBooking(
    IN p_BookingDate DATE,
    IN p_TableNo     INT
)
BEGIN
    DECLARE v_BookingID INT DEFAULT 0;

    SELECT BookingID INTO v_BookingID
    FROM Bookings
    WHERE BookingDate = p_BookingDate
      AND TableNo     = p_TableNo
    LIMIT 1;

    IF v_BookingID > 0 THEN
        SELECT CONCAT('Table ', p_TableNo,
                      ' is already booked on ', p_BookingDate,
                      '. Booking ID: ', v_BookingID) AS `Booking Status`;
    ELSE
        SELECT CONCAT('Table ', p_TableNo,
                      ' is available on ', p_BookingDate) AS `Booking Status`;
    END IF;
END //
DELIMITER ;

-- ============================================================
-- STORED PROCEDURE: AddBooking
-- Inserts a new booking record
-- ============================================================
DROP PROCEDURE IF EXISTS AddBooking;
DELIMITER //
CREATE PROCEDURE AddBooking(
    IN p_BookingID   INT,
    IN p_CustomerID  VARCHAR(20),
    IN p_BookingDate DATE,
    IN p_TableNo     INT
)
BEGIN
    INSERT INTO Bookings (BookingID, CustomerID, BookingDate, TableNo)
    VALUES (p_BookingID, p_CustomerID, p_BookingDate, p_TableNo);

    SELECT 'New booking added' AS `Confirmation`;
END //
DELIMITER ;

-- ============================================================
-- STORED PROCEDURE: UpdateBooking
-- Updates the date of an existing booking
-- ============================================================
DROP PROCEDURE IF EXISTS UpdateBooking;
DELIMITER //
CREATE PROCEDURE UpdateBooking(
    IN p_BookingID   INT,
    IN p_BookingDate DATE
)
BEGIN
    UPDATE Bookings
    SET    BookingDate = p_BookingDate
    WHERE  BookingID  = p_BookingID;

    SELECT CONCAT('Booking ', p_BookingID, ' updated') AS `Confirmation`;
END //
DELIMITER ;

-- ============================================================
-- STORED PROCEDURE: CancelBooking
-- Deletes a booking by BookingID
-- ============================================================
DROP PROCEDURE IF EXISTS CancelBooking;
DELIMITER //
CREATE PROCEDURE CancelBooking(
    IN p_BookingID INT
)
BEGIN
    DELETE FROM Bookings
    WHERE BookingID = p_BookingID;

    SELECT CONCAT('Booking ', p_BookingID, ' cancelled') AS `Confirmation`;
END //
DELIMITER ;

-- ============================================================
-- Sample Usage (uncomment to test)
-- ============================================================
-- CALL GetMaxQuantity();
-- CALL ManageBooking('2023-11-15', 3);
-- CALL AddBooking(1, 'C001', '2023-11-20', 5);
-- CALL UpdateBooking(1, '2023-11-25');
-- CALL CancelBooking(1);
