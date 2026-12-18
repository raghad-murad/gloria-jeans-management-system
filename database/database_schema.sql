-- Recreate the database
DROP DATABASE IF EXISTS Gloria_Jeans_Management_System_db;
CREATE DATABASE Gloria_Jeans_Management_System_db;
USE Gloria_Jeans_Management_System_db;

-- Table: Roles
CREATE TABLE Roles (
    RoleID INT PRIMARY KEY AUTO_INCREMENT,
    RoleName VARCHAR(50) NOT NULL UNIQUE
) COMMENT = 'Stores the job roles for employees';

-- Table: Branches
CREATE TABLE Branches (
    BranchID INT PRIMARY KEY AUTO_INCREMENT,
    BranchName VARCHAR(100) NOT NULL,
    City VARCHAR(50) NOT NULL,
    Address TEXT,
    ManagerID INT -- Foreign key added later
) COMMENT = 'Represents each store branch';

-- Table: Employees
CREATE TABLE Employees (
    EmployeeID INT PRIMARY KEY AUTO_INCREMENT,
    FullName VARCHAR(100) NOT NULL,
    HireDate DATE NOT NULL,
    Salary DECIMAL(10,2),
    BranchID INT NOT NULL,
    RoleID INT NOT NULL,
    FOREIGN KEY (BranchID) REFERENCES Branches(BranchID),
    FOREIGN KEY (RoleID) REFERENCES Roles(RoleID)
) COMMENT = 'Stores employee information with branch and role';

-- FK: ManagerID
ALTER TABLE Branches
ADD CONSTRAINT fk_branch_manager FOREIGN KEY (ManagerID) REFERENCES Employees(EmployeeID)
ON DELETE SET NULL;

-- Table: Users
CREATE TABLE Users (
    UserID INT PRIMARY KEY AUTO_INCREMENT,
    Username VARCHAR(50) UNIQUE NOT NULL,
    PasswordHash VARCHAR(255) NOT NULL,
    EmployeeID INT UNIQUE NOT NULL,
    FOREIGN KEY (EmployeeID) REFERENCES Employees(EmployeeID)
) COMMENT = 'Application login credentials for employees';

-- Table: Categories
CREATE TABLE Categories (
    CategoryID INT PRIMARY KEY AUTO_INCREMENT,
    CategoryName VARCHAR(50) NOT NULL
) COMMENT = 'Product categories (e.g., Coffee, Chillers)';

-- Table: Products
CREATE TABLE Products (
    ProductID INT PRIMARY KEY AUTO_INCREMENT,
    ProductName VARCHAR(100) NOT NULL,
    Description TEXT,
    CategoryID INT NOT NULL,
    Status ENUM('Available', 'Unavailable') DEFAULT 'Available',
    FOREIGN KEY (CategoryID) REFERENCES Categories(CategoryID),
    Type ENUM('Hot', 'Cold') NOT NULL
) COMMENT = 'Product definitions with availability status';

-- Table: Sizes
CREATE TABLE Sizes (
    SizeID INT PRIMARY KEY AUTO_INCREMENT,
    SizeName VARCHAR(10) NOT NULL,
    VolumeML INT,
    Type ENUM('Hot', 'Cold') NOT NULL 
) COMMENT = 'Standard drink sizes and their volumes'; 

-- Table: Product_Size_Price (Many-to-many mapping)
CREATE TABLE Product_Size_Price (
    ProductID INT,
    SizeID INT,
    Price DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (ProductID, SizeID),
    FOREIGN KEY (ProductID) REFERENCES Products(ProductID),
    FOREIGN KEY (SizeID) REFERENCES Sizes(SizeID)
) COMMENT = 'Defines available sizes and prices for each product';

-- Table: Suppliers
CREATE TABLE Suppliers (
    SupplierID INT PRIMARY KEY AUTO_INCREMENT,
    SupplierName VARCHAR(100) NOT NULL,
    Phone VARCHAR(15),
    Email VARCHAR(100) UNIQUE
) COMMENT = 'Registered suppliers and their contact information';

-- Table: Inventory
CREATE TABLE Inventory (
    InventoryID INT PRIMARY KEY AUTO_INCREMENT,
    BranchID INT NOT NULL,
    ProductID INT NOT NULL,
    SizeID INT NOT NULL,
    Quantity INT NOT NULL,
    MinStockLevel INT DEFAULT 10,
    ExpiryDate DATE,
    FOREIGN KEY (BranchID) REFERENCES Branches(BranchID),
    FOREIGN KEY (ProductID) REFERENCES Products(ProductID),
    FOREIGN KEY (SizeID) REFERENCES Sizes(SizeID),
    CHECK (Quantity >= 0)
) COMMENT = 'Current stock for each product-size combination in branches';

-- Table: Transactions
CREATE TABLE Transactions (
    TransactionID INT PRIMARY KEY AUTO_INCREMENT,
    ProductID INT NOT NULL,
    SizeID INT NOT NULL,
    BranchID INT NOT NULL,
    Quantity INT NOT NULL,
    TransactionType ENUM('Supply', 'Sale', 'Waste') NOT NULL,
    TransactionDate DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (ProductID) REFERENCES Products(ProductID),
    FOREIGN KEY (SizeID) REFERENCES Sizes(SizeID),
    FOREIGN KEY (BranchID) REFERENCES Branches(BranchID)
) COMMENT = 'Logs product movement into/out of inventory';

-- Table: Customers
CREATE TABLE Customers (
    CustomerID INT PRIMARY KEY AUTO_INCREMENT,
    FullName VARCHAR(100) NOT NULL,
    Phone VARCHAR(15),
    Email VARCHAR(100) UNIQUE,
    JoinDate DATE DEFAULT (CURRENT_DATE)
) COMMENT = 'Customer registration information';

-- Table: Orders
CREATE TABLE Orders (
    OrderID INT PRIMARY KEY AUTO_INCREMENT,
    OrderDate DATETIME DEFAULT CURRENT_TIMESTAMP,
    TotalAmount DECIMAL(10,2) NOT NULL,
    EmployeeID INT NOT NULL,
    BranchID INT NOT NULL,
    CustomerID INT,
    FOREIGN KEY (EmployeeID) REFERENCES Employees(EmployeeID),
    FOREIGN KEY (BranchID) REFERENCES Branches(BranchID),
    FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID)
) COMMENT = 'Customer orders handled by employees';

-- Table: Order_Items (Composite PK)
CREATE TABLE Order_Items (
    OrderID INT,
    ProductID INT,
    SizeID INT,
    Quantity INT NOT NULL,
    Subtotal DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (OrderID, ProductID, SizeID),
    FOREIGN KEY (OrderID) REFERENCES Orders(OrderID),
    FOREIGN KEY (ProductID, SizeID) REFERENCES Product_Size_Price(ProductID, SizeID)
) COMMENT = 'Products sold per order (with quantity and size)';

-- Composite index to speed up lookups
CREATE INDEX idx_order_items ON Order_Items(OrderID, ProductID, SizeID);

-- Trigger: Auto-update inventory after transaction
DELIMITER //
CREATE TRIGGER update_inventory_on_transaction
AFTER INSERT ON Transactions
FOR EACH ROW
BEGIN
    IF NEW.TransactionType = 'Sale' THEN
        UPDATE Inventory
        SET Quantity = Quantity - NEW.Quantity
        WHERE BranchID = NEW.BranchID
        AND ProductID = NEW.ProductID
        AND SizeID = NEW.SizeID;
    ELSEIF NEW.TransactionType = 'Supply' THEN
        UPDATE Inventory
        SET Quantity = Quantity + NEW.Quantity
        WHERE BranchID = NEW.BranchID
        AND ProductID = NEW.ProductID
        AND SizeID = NEW.SizeID;
    END IF;
END//
DELIMITER ;

-- View: Inventory summary by branch, product, size
CREATE VIEW CurrentInventory AS
SELECT 
    B.BranchName,
    P.ProductName,
    S.SizeName,
    I.Quantity,
    I.ExpiryDate
FROM Inventory I
JOIN Branches B ON I.BranchID = B.BranchID
JOIN Products P ON I.ProductID = P.ProductID
JOIN Sizes S ON I.SizeID = S.SizeID;

-- View: Sales summary grouped by order
CREATE VIEW SalesSummary AS
SELECT 
    O.OrderID,
    O.OrderDate,
    B.BranchName,
    E.FullName AS Employee,
    SUM(OI.Subtotal) AS TotalSales
FROM Orders O
JOIN Employees E ON O.EmployeeID = E.EmployeeID
JOIN Branches B ON O.BranchID = B.BranchID
JOIN Order_Items OI ON O.OrderID = OI.OrderID
GROUP BY O.OrderID;

-- Stored Procedure: Create user with password encryption
-- Note: the Flask app hashes passwords with werkzeug.security. Users created with this
-- procedure (SHA-256) can still log in; their hash is upgraded on first login.
DELIMITER //
CREATE PROCEDURE CreateUser(
    IN p_Username VARCHAR(50),
    IN p_Password VARCHAR(255),
    IN p_EmployeeID INT
)
BEGIN
    INSERT INTO Users (Username, PasswordHash, EmployeeID)
    VALUES (p_Username, SHA2(p_Password, 256), p_EmployeeID);
END//
DELIMITER ;

-- Audit trail: logs changes to important tables
CREATE TABLE AuditLog (
    AuditID INT PRIMARY KEY AUTO_INCREMENT,
    TableName VARCHAR(50),
    ActionType ENUM('INSERT', 'UPDATE', 'DELETE'),
    RecordID INT,
    UserID VARCHAR(100),
    Timestamp DATETIME DEFAULT CURRENT_TIMESTAMP
) COMMENT = 'Tracks changes (auditing) for key records';

-- Trigger 1: Trace operations on the Products table

DELIMITER //
CREATE TRIGGER products_audit_insert
AFTER INSERT ON Products
FOR EACH ROW
BEGIN
    INSERT INTO AuditLog (TableName, ActionType, RecordID, UserID)
    VALUES ('Products', 'INSERT', NEW.ProductID, CURRENT_USER());
END//
DELIMITER ;

DELIMITER //
CREATE TRIGGER products_audit_update
AFTER UPDATE ON Products
FOR EACH ROW
BEGIN
    INSERT INTO AuditLog (TableName, ActionType, RecordID, UserID)
    VALUES ('Products', 'UPDATE', NEW.ProductID, CURRENT_USER());
END//
DELIMITER ;

DELIMITER //
CREATE TRIGGER products_audit_delete
AFTER DELETE ON Products
FOR EACH ROW
BEGIN
    INSERT INTO AuditLog (TableName, ActionType, RecordID, UserID)
    VALUES ('Products', 'DELETE', OLD.ProductID, CURRENT_USER());
END//
DELIMITER ;

-- Trigger 2: Trace operations on an Inventory table

DELIMITER //
CREATE TRIGGER inventory_audit_insert
AFTER INSERT ON Inventory
FOR EACH ROW
BEGIN
    INSERT INTO AuditLog (TableName, ActionType, RecordID, UserID)
    VALUES ('Inventory', 'INSERT', NEW.InventoryID, CURRENT_USER());
END//
DELIMITER ;

DELIMITER //
CREATE TRIGGER inventory_audit_update
AFTER UPDATE ON Inventory
FOR EACH ROW
BEGIN
    INSERT INTO AuditLog (TableName, ActionType, RecordID, UserID)
    VALUES ('Inventory', 'UPDATE', NEW.InventoryID, CURRENT_USER());
END//
DELIMITER ;

DELIMITER //
CREATE TRIGGER inventory_audit_delete
AFTER DELETE ON Inventory
FOR EACH ROW
BEGIN
    INSERT INTO AuditLog (TableName, ActionType, RecordID, UserID)
    VALUES ('Inventory', 'DELETE', OLD.InventoryID, CURRENT_USER());
END//
DELIMITER ;

-- Trigger 3: Trace operations on the Orders table

DELIMITER //
CREATE TRIGGER orders_audit_insert
AFTER INSERT ON Orders
FOR EACH ROW
BEGIN
    INSERT INTO AuditLog (TableName, ActionType, RecordID, UserID)
    VALUES ('Orders', 'INSERT', NEW.OrderID, CURRENT_USER());
END//
DELIMITER ;

DELIMITER //
CREATE TRIGGER orders_audit_update
AFTER UPDATE ON Orders
FOR EACH ROW
BEGIN
    INSERT INTO AuditLog (TableName, ActionType, RecordID, UserID)
    VALUES ('Orders', 'UPDATE', NEW.OrderID, CURRENT_USER());
END//
DELIMITER ;

DELIMITER //
CREATE TRIGGER orders_audit_delete
AFTER DELETE ON Orders
FOR EACH ROW
BEGIN
    INSERT INTO AuditLog (TableName, ActionType, RecordID, UserID)
    VALUES ('Orders', 'DELETE', OLD.OrderID, CURRENT_USER());
END//
DELIMITER ;