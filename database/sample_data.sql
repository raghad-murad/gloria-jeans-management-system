-- Use the target database
USE Gloria_Jeans_Management_System_db;

-- 1. Insert Roles (Job Titles)
-- These roles represent different job levels in the store
INSERT INTO Roles (RoleName) VALUES
('Manager'),
('Cashier'),
('Barista'),
('Inventory Clerk');

-- 2. Insert Branches (Store Locations)
-- Each branch has a name, city, and address
INSERT INTO Branches (BranchName, City, Address) VALUES
('Ramallah - Al-Tira', 'Ramallah', 'Al-Tira - Main Street'),
('Al-Bireh - Ammar Tower', 'Al-Bireh', 'Next to Ammar Tower'),
('Ramallah - Sarda Station', 'Ramallah', 'Sarda - Al-Zinati Gas Station'),
('Nablus - North Gate', 'Nablus', 'Opposite the North Gate of Academy'),
('Jericho - Extra Market', 'Jericho', 'Jerusalem St., Extra Supermarket Parking');

-- 3. Insert Sizes (Drink Sizes with Volume in ML and Type)
INSERT INTO Sizes (SizeName, VolumeML, Type) VALUES
('SM', 285, 'Hot'),    -- Small size for hot drinks
('LRG', 400, 'Hot'),   -- Large size for hot drinks
('XLG', 500, 'Hot'),   -- Extra Large size for hot drinks
('SM', 355, 'Cold'),   -- Small size for cold drinks
('LRG', 475, 'Cold'),  -- Large size for cold drinks
('XLG', 600, 'Cold');  -- Extra Large size for cold drinks

-- 4. Insert Categories (Product Types)
INSERT INTO Categories (CategoryName) VALUES
('Classics'),
('Specialties'),
('Chocolate Chillers'),
('Espresso Chillers'),
('Hot Chocolate'),
('Milkshake'),
('Ice Cream'),
('Over Ice'),
('Chillers & Smoothies'),
('Fresh Juice'),
('Iced Tea');

-- 5. Insert Products (Menu Items)
-- Classics
INSERT INTO Products (ProductName, Description, CategoryID, Status, Type) VALUES
('Cappuccino', 'Classic Italian coffee drink with espresso and steamed milk foam', 1, 'Available', 'Hot'),
('Cafe Latte', 'Smooth blend of espresso and steamed milk', 1, 'Available', 'Hot'),
('Flat White', 'Strong coffee with velvety microfoam texture', 1, 'Available', 'Hot'),
('Macchiato', 'Espresso with a dash of milk foam', 1, 'Available', 'Hot'),
('Americano', 'Diluted espresso for a milder taste', 1, 'Available', 'Hot'),
('Filter Coffee', 'Classic drip brewed coffee', 1, 'Available', 'Hot'),
('Single Espresso', 'One shot of concentrated coffee', 1, 'Available', 'Hot'),
('Double Espresso', 'Two shots of concentrated coffee', 1, 'Available', 'Hot'),
('Hot Tea', 'Traditional hot tea', 1, 'Available', 'Hot'),
('Chai Tea Latte', 'Spiced black tea with steamed milk', 1, 'Available', 'Hot'),
('Gloria Tea Latte', 'Signature tea latte', 1, 'Available', 'Hot');

-- Specialties
INSERT INTO Products (ProductName, Description, CategoryID, Status, Type) VALUES
('Caramel Latte', 'Latte with caramel syrup', 2, 'Available', 'Cold'),
('Very Vanilla Latte', 'Vanilla-flavored latte', 2, 'Available', 'Cold'),
('Creme Brulee Latte', 'Flavor of crème brûlée in a latte', 2, 'Available', 'Cold'),
('Mocha Caramel Latte', 'Mocha with caramel syrup', 2, 'Available', 'Cold'),
('Mocha Truffle', 'Luxurious mocha with truffle flavor', 2, 'Available', 'Cold'),
('Salted Caramel Latte', 'Sweet and salty combination', 2, 'Available', 'Cold'),
('Chocolate Macadamia Latte', 'Chocolate latte with macadamia nut', 2, 'Available', 'Cold'),
('Chocolate Mint Latte', 'Chocolate with mint flavor', 2, 'Available', 'Cold'),
('White Chocolate Mocha', 'White chocolate blended with mocha', 2, 'Available', 'Cold'),
('Caffe Mocha', 'Rich chocolate coffee', 2, 'Available', 'Cold'),
('Hazelnut Mocha', 'Mocha with hazelnut flavor', 2, 'Available', 'Cold'),
('Caramel Nut Cappuccino', 'Cappuccino with caramel and nuts', 2, 'Available', 'Cold'),
('Irish Nut Creme', 'Nutty Irish cream flavored cappuccino', 2, 'Available', 'Cold');

-- Chocolate Chillers
INSERT INTO Products (ProductName, Description, CategoryID, Status, Type) VALUES
('Original Chocolate', 'Classic chocolate chiller', 3, 'Available', 'Cold'),
('Strawberries N Cream', 'Strawberry and cream chiller', 3, 'Available', 'Cold'),
('Coconut White Chocolate', 'Coconut and white chocolate mix', 3, 'Available', 'Cold'),
('Cookies N Cream', 'Cookie pieces in creamy chiller', 3, 'Available', 'Cold'),
('Cookies N Cream Louts', 'Cookies and cream with lotus', 3, 'Available', 'Cold'),
('White Chocolate', 'White chocolate chiller', 3, 'Available', 'Cold'),
('Chocolate Mint Chiller', 'Mint and chocolate mix', 3, 'Available', 'Cold'),
('KitKat Chiller', 'KitKat candy blended in chiller', 3, 'Available', 'Cold'),
('Pecan Chiller', 'Pecan nut in chocolate base', 3, 'Available', 'Cold'),
('Strawberry Coconut Chiller', 'Strawberry and coconut mix', 3, 'Available', 'Cold'),
('Pistachio Chocolate Chiller', 'Pistachio and chocolate mix', 3, 'Available', 'Cold');

-- Espresso Chillers
INSERT INTO Products (ProductName, Description, CategoryID, Status, Type) VALUES
('Very Vanilla Chiller', 'Vanilla espresso chiller', 4, 'Available', 'Cold'),
('Creme Brulee Chiller', 'Creme Brulee flavored chiller', 4, 'Available', 'Cold'),
('Salted Caramel Chiller', 'Salted caramel chiller', 4, 'Available', 'Cold'),
('Chocolate Macadamia Chiller', 'Chocolate and macadamia mix', 4, 'Available', 'Cold'),
('Mint Chocolate Bomb', 'Intense cocoa chiller', 4, 'Available', 'Cold'),
('Cocoa Loco', 'Thick chocolate and coffee mix', 4, 'Available', 'Cold'),
('Mudslide Mocha', 'Hazelnut and mocha mix', 4, 'Available', 'Cold'),
('Hazelnut Mocha Chiller', 'High energy mocha java', 4, 'Available', 'Cold'),
('Mocha Java Voltage', 'Energy-packed chiller', 4, 'Available', 'Cold'),
('Voltage', 'White chocolate and macadamia', 4, 'Available', 'Cold'),
('White Macadamia Mocha Chiller', 'White Macadamia Mocha Chiller', 4, 'Available', 'Cold');

-- Hot Chocolate
INSERT INTO Products (ProductName, Description, CategoryID, Status, Type) VALUES
('GJs Signature Hot Chocolate', 'Signature hot chocolate', 5, 'Available', 'Hot'),
('Creamy Hot Cocoa', 'Hot chocolate with milk', 5, 'Available', 'Hot'),
('White Hot Chocolate', 'White chocolate version', 5, 'Available', 'Hot'),
('French Vanilla', 'Vanilla-infused hot chocolate', 5, 'Available', 'Hot');

-- Milkshakes
INSERT INTO Products (ProductName, Description, CategoryID, Status, Type) VALUES
('Strawberry Milkshake', 'Strawberry-flavored milkshake', 6, 'Available', 'Cold'),
('Chocolate Milkshake', 'Classic chocolate milkshake', 6, 'Available', 'Cold'),
('Vanilla Milkshake', 'Vanilla-flavored milkshake', 6, 'Available', 'Cold');

-- Ice Cream
INSERT INTO Products (ProductName, Description, CategoryID, Status, Type) VALUES
('Vanilla Ice Cream', 'Plain vanilla ice cream', 7, 'Available', 'Cold');

-- Over Ice
INSERT INTO Products (ProductName, Description, CategoryID, Status, Type) VALUES
('Iced Caramel Latte', 'Cold caramel latte', 8, 'Available', 'Cold'),
('Iced Mocha', 'Cold mocha', 8, 'Available', 'Cold'),
('Iced White Mocha', 'Cold white mocha', 8, 'Available', 'Cold'),
('Iced Caramel Nut', 'Caramel and nut cold drink', 8, 'Available', 'Cold'),
('Italian Soda', 'Classic soda beverage', 8, 'Available', 'Cold'),
('Signature Iced Coffee', 'Signature cold coffee', 8, 'Available', 'Cold'),
('Iced Latte', 'Cold latte', 8, 'Available', 'Cold'),
('Iced Americano', 'Cold espresso diluted', 8, 'Available', 'Cold');

-- Chillers & Smoothies
INSERT INTO Products (ProductName, Description, CategoryID, Status, Type) VALUES
('Chillers', 'Strawberry, Mixed Berries, Passion Fruit', 9, 'Available', 'Cold'),
('Smoothies', 'Strawberry, Mixed Berries, Passion Fruit', 9, 'Available', 'Cold'),
('White Passion Fruit Chiller', 'Passion fruit and cream mix', 9, 'Available', 'Cold');

-- Fresh Juice
INSERT INTO Products (ProductName, Description, CategoryID, Status, Type) VALUES
('Orange Juice', 'Freshly squeezed orange juice', 10, 'Available', 'Cold');

-- Iced Tea
INSERT INTO Products (ProductName, Description, CategoryID, Status, Type) VALUES
('Iced Tea', 'Classic iced tea', 11, 'Available', 'Cold'),
('Chai Tea Chiller', 'Chilled chai tea', 11, 'Available', 'Cold');

-- 6. Insert Product_Size_Price (Price per product-size combination)
-- Classics (Hot Drinks)
INSERT INTO Product_Size_Price (ProductID, SizeID, Price) VALUES
(1, 1, 14), -- Cappuccino SM (Hot)
(1, 2, 16), -- Cappuccino LRG (Hot)
(1, 3, 18), -- Cappuccino XLG (Hot)

(2, 1, 14), -- Cafe Latte SM (Hot)
(2, 2, 16), -- Cafe Latte LRG (Hot)
(2, 3, 18), -- Cafe Latte XLG (Hot)

(3, 1, 14), -- Flat White SM (Hot)
(3, 2, 16), -- Flat White LRG (Hot)
(3, 3, 18), -- Flat White XLG (Hot)

(4, 2, 12), -- Macchiato SM (Hot)

(5, 1, 10), -- Americano SM (Hot)
(5, 2, 12), -- Americano LRG (Hot)
(5, 3, 14), -- Americano XLG (Hot)

(6, 1, 8),  -- Filter Coffee SM (Hot)
(6, 2, 10), -- Filter Coffee LRG (Hot)
(6, 3, 12), -- Filter Coffee XLG (Hot)

(7, 2, 8),  -- Single Espresso SM (Hot)

(8, 2, 10), -- Double Espresso SM (Hot)

(9, 1, 8),  -- Hot Tea SM (Hot)
(9, 2, 10), -- Hot Tea LRG (Hot)
(9, 3, 12), -- Hot Tea XLG (Hot)

(10, 1, 14), -- Chai Tea Latte SM (Hot)
(10, 2, 16), -- Chai Tea Latte LRG (Hot)
(10, 3, 18), -- Chai Tea Latte XLG (Hot)

(11, 2, 12); -- Gloria Tea Latte SM (Hot)

-- Hot Chocolate (Hot Drinks)
INSERT INTO Product_Size_Price (ProductID, SizeID, Price) VALUES
(47, 1, 14), -- GJs Signature Hot Chocolate SM (Hot)
(47, 2, 16), -- GJs Signature Hot Chocolate LRG (Hot)
(47, 3, 18), -- GJs Signature Hot Chocolate XLG (Hot),

(48, 1, 14), -- Creamy Hot Cocoa SM (Hot)
(48, 2, 16), -- Creamy Hot Cocoa LRG (Hot)
(48, 3, 18), -- Creamy Hot Cocoa XLG (Hot)

(49, 1, 14), -- White Hot Chocolate SM (Hot)
(49, 2, 16), -- White Hot Chocolate LRG (Hot)
(49, 3, 18), -- White Hot Chocolate XLG (Hot),

(50, 1, 14), -- French Vanilla SM (Hot)
(50, 2, 16), -- French Vanilla LRG (Hot)
(50, 3, 18); -- French Vanilla XLG (Hot)

-- Specialties (Cold Drinks)
INSERT INTO Product_Size_Price (ProductID, SizeID, Price) VALUES
(12, 4, 16), -- Caramel Latte SM (Cold)
(12, 5, 18), -- Caramel Latte LRG (Cold)
(12, 6, 20), -- Caramel Latte XLG (Cold)

(13, 4, 16), -- Very Vanilla Latte SM (Cold)
(13, 5, 18), -- Very Vanilla Latte LRG (Cold)
(13, 6, 20), -- Very Vanilla Latte XLG (Cold)

(14, 4, 16), -- Creme Brulee Latte SM (Cold)
(14, 5, 18), -- Creme Brulee Latte LRG (Cold)
(14, 6, 20), -- Creme Brulee Latte XLG (Cold),

(15, 4, 16), -- Mocha Caramel Latte SM (Cold)
(15, 5, 18), -- Mocha Caramel Latte LRG (Cold)
(15, 6, 20), -- Mocha Caramel Latte XLG (Cold);

(16, 4, 16), -- Mocha Truffle SM (Cold)
(16, 5, 18), -- Mocha Truffle LRG (Cold)
(16, 6, 20), -- Mocha Truffle XLG (Cold)

(17, 4, 16), -- Salted Caramel Latte SM (Cold)
(17, 5, 18), -- Salted Caramel Latte LRG (Cold)
(17, 6, 20), -- Salted Caramel Latte XLG (Cold)

(18, 4, 16), -- Chocolate Macadamia Latte SM (Cold)
(18, 5, 18), -- Chocolate Macadamia Latte LRG (Cold)
(18, 6, 20), -- Chocolate Macadamia Latte XLG (Cold),

(19, 4, 16), -- Chocolate Mint Latte SM (Cold)
(19, 5, 18), -- Chocolate Mint Latte LRG (Cold)
(19, 6, 20), -- Chocolate Mint Latte XLG (Cold);

(20, 4, 16), -- White Chocolate Mocha SM (Cold)
(20, 5, 18), -- White Chocolate Mocha LRG (Cold)
(20, 6, 20), -- White Chocolate Mocha XLG (Cold);

(21, 4, 16), -- Caffe Mocha SM (Cold)
(21, 5, 18), -- Caffe Mocha LRG (Cold)
(21, 6, 20), -- Caffe Mocha XLG (Cold)

(22, 4, 16), -- Hazelnut Mocha SM (Cold)
(22, 5, 18), -- Hazelnut Mocha LRG (Cold)
(22, 6, 20), -- Hazelnut Mocha XLG (Cold)

(23, 4, 16), -- Caramel Nut Cappuccino SM (Cold)
(23, 5, 18), -- Caramel Nut Cappuccino LRG (Cold)
(23, 6, 20), -- Caramel Nut Cappuccino XLG (Cold),

(24, 4, 16), -- Irish Nut Creme SM (Cold)
(24, 5, 18), -- Irish Nut Creme LRG (Cold)
(24, 6, 20); -- Irish Nut Creme XLG (Cold);

-- Chocolate Chillers (Cold Drinks)
INSERT INTO Product_Size_Price (ProductID, SizeID, Price) VALUES
(25, 4, 16), -- Original Chocolate SM (Cold)
(25, 5, 18), -- Original Chocolate LRG (Cold)
(25, 6, 20), -- Original Chocolate XLG (Cold),

(26, 4, 16), -- Strawberries N Cream SM (Cold)
(26, 5, 18), -- Strawberries N Cream LRG (Cold)
(26, 6, 20), -- Strawberries N Cream XLG (Cold),

(27, 4, 16), -- Coconut White Chocolate SM (Cold)
(27, 5, 18), -- Coconut White Chocolate LRG (Cold)
(27, 6, 20), -- Coconut White Chocolate XLG (Cold);

(28, 4, 16), -- Cookies N Cream SM (Cold)
(28, 5, 18), -- Cookies N Cream LRG (Cold)
(28, 6, 20), -- Cookies N Cream XLG (Cold),

(29, 4, 16), -- Cookies N Cream Louts SM (Cold)
(29, 5, 18), -- Cookies N Cream Louts LRG (Cold)
(29, 6, 20), -- Cookies N Cream Louts XLG (Cold),

(30, 4, 16), -- White Chocolate SM (Cold)
(30, 5, 18), -- White Chocolate LRG (Cold)
(30, 6, 20), -- White Chocolate XLG (Cold);

(31, 4, 16), -- Chocolate Mint Chiller SM (Cold)
(31, 5, 18), -- Chocolate Mint Chiller LRG (Cold)
(31, 6, 20), -- Chocolate Mint Chiller XLG (Cold),

(32, 4, 16), -- KitKat Chiller SM (Cold)
(32, 5, 18), -- KitKat Chiller LRG (Cold)
(32, 6, 20), -- KitKat Chiller XLG (Cold),

(33, 4, 16), -- Pecan Chiller SM (Cold)
(33, 5, 18), -- Pecan Chiller LRG (Cold)
(33, 6, 20), -- Pecan Chiller XLG (Cold);

(34, 4, 16), -- Strawberry Coconut Chiller SM (Cold)
(34, 5, 18), -- Strawberry Coconut Chiller LRG (Cold)
(34, 6, 20), -- Strawberry Coconut Chiller XLG (Cold),

(35, 4, 16), -- Pistachio Chocolate Chiller SM (Cold)
(35, 5, 18), -- Pistachio Chocolate Chiller LRG (Cold)
(35, 6, 20); -- Pistachio Chocolate Chiller XLG (Cold);

-- Espresso Chillers (Cold Drinks)
INSERT INTO Product_Size_Price (ProductID, SizeID, Price) VALUES
(36, 4, 16), -- Very Vanilla Chiller SM (Cold)
(36, 5, 18), -- Very Vanilla Chiller LRG (Cold)
(36, 6, 20), -- Very Vanilla Chiller XLG (Cold),

(37, 4, 16), -- Creme Brulee Chiller SM (Cold)
(37, 5, 18), -- Creme Brulee Chiller LRG (Cold)
(37, 6, 20), -- Creme Brulee Chiller XLG (Cold),

(38, 4, 16), -- Salted Caramel Chiller SM (Cold)
(38, 5, 18), -- Salted Caramel Chiller LRG (Cold)
(38, 6, 20), -- Salted Caramel Chiller XLG (Cold);

(39, 4, 16), -- Chocolate Macadamia Chiller SM (Cold)
(39, 5, 18), -- Chocolate Macadamia Chiller LRG (Cold)
(39, 6, 20), -- Chocolate Macadamia Chiller XLG (Cold),

(40, 4, 16), -- Mint Chocolate Bomb SM (Cold)
(40, 5, 18), -- Mint Chocolate Bomb LRG (Cold)
(40, 6, 20), -- Mint Chocolate Bomb XLG (Cold),

(41, 4, 16), -- Cocoa Loco SM (Cold)
(41, 5, 18), -- Cocoa Loco LRG (Cold)
(41, 6, 20), -- Cocoa Loco XLG (Cold);

(42, 4, 16), -- Mudslide Mocha SM (Cold)
(42, 5, 18), -- Mudslide Mocha LRG (Cold)
(42, 6, 20), -- Mudslide Mocha XLG (Cold),

(43, 4, 16), -- Hazelnut Mocha Chiller SM (Cold)
(43, 5, 18), -- Hazelnut Mocha Chiller LRG (Cold)
(43, 6, 20), -- Hazelnut Mocha Chiller XLG (Cold),

(44, 4, 16), -- Mocha Java Voltage SM (Cold)
(44, 5, 18), -- Mocha Java Voltage LRG (Cold)
(44, 6, 20), -- Mocha Java Voltage XLG (Cold);

(45, 4, 16), -- Voltage SM (Cold)
(45, 5, 18), -- Voltage LRG (Cold)
(45, 6, 20), -- Voltage XLG (Cold),

(46, 4, 16), -- White Macadamia Mocha Chiller SM (Cold)
(46, 5, 18), -- White Macadamia Mocha Chiller LRG (Cold)
(46, 6, 20); -- White Macadamia Mocha Chiller XLG (Cold);

-- Milkshakes (Cold Drinks)
INSERT INTO Product_Size_Price (ProductID, SizeID, Price) VALUES
(51, 4, 16), -- Strawberry Milkshake SM (Cold)
(51, 5, 18), -- Strawberry Milkshake LRG (Cold)
(51, 6, 20), -- Strawberry Milkshake XLG (Cold),

(52, 4, 16), -- Chocolate Milkshake SM (Cold)
(52, 5, 18), -- Chocolate Milkshake LRG (Cold)
(52, 6, 20), -- Chocolate Milkshake XLG (Cold)

(53, 4, 16), -- Vanilla Milkshake SM (Cold)
(53, 5, 18), -- Vanilla Milkshake LRG (Cold)
(53, 6, 20); -- Vanilla Milkshake XLG (Cold)

-- Ice Cream (Cold Drinks)
INSERT INTO Product_Size_Price (ProductID, SizeID, Price) VALUES
(54, 4, 5); -- Vanilla Ice Cream SM (Cold)

-- Over Ice (Cold Drinks)
INSERT INTO Product_Size_Price (ProductID, SizeID, Price) VALUES
(55, 4, 16), -- Iced Caramel Latte SM (Cold)
(55, 5, 18), -- Iced Caramel Latte LRG (Cold)
(55, 6, 20), -- Iced Caramel Latte XLG (Cold),

(56, 4, 16), -- Iced Mocha SM (Cold)
(56, 5, 18), -- Iced Mocha LRG (Cold)
(56, 6, 20), -- Iced Mocha XLG (Cold)

(57, 4, 16), -- Iced White Mocha SM (Cold)
(57, 5, 18), -- Iced White Mocha LRG (Cold)
(57, 6, 20), -- Iced White Mocha XLG (Cold),

(58, 4, 16), -- Iced Caramel Nut SM (Cold)
(58, 5, 18), -- Iced Caramel Nut LRG (Cold)
(58, 6, 20), -- Iced Caramel Nut XLG (Cold)

(59, 4, 16), -- Italian Soda SM (Cold)
(59, 5, 18), -- Italian Soda LRG (Cold)
(59, 6, 20), -- Italian Soda XLG (Cold),

(60, 4, 14), -- Signature Iced Coffee SM (Cold)
(60, 5, 16), -- Signature Iced Coffee LRG (Cold)
(60, 6, 18), -- Signature Iced Coffee XLG (Cold)

(61, 4, 14), -- Iced Latte SM (Cold)
(61, 5, 16), -- Iced Latte LRG (Cold)
(61, 6, 18), -- Iced Latte XLG (Cold),

(62, 4, 14), -- Iced Americano SM (Cold)
(62, 5, 16), -- Iced Americano LRG (Cold)
(62, 6, 18); -- Iced Americano XLG (Cold)

-- Chillers & Smoothies (Cold Drinks)
INSERT INTO Product_Size_Price (ProductID, SizeID, Price) VALUES
(63, 4, 16), -- Chillers SM (Cold)
(63, 5, 18), -- Chillers LRG (Cold)
(63, 6, 20), -- Chillers XLG (Cold),

(64, 4, 16), -- Smoothies SM (Cold)
(64, 5, 18), -- Smoothies LRG (Cold)
(64, 6, 20), -- Smoothies XLG (Cold),

(65, 4, 16), -- White Passion Fruit Chiller SM (Cold)
(65, 5, 18), -- White Passion Fruit Chiller LRG (Cold)
(65, 6, 20); -- White Passion Fruit Chiller XLG (Cold)

-- Fresh Juice (Cold Drinks)
INSERT INTO Product_Size_Price (ProductID, SizeID, Price) VALUES
(66, 4, 14), -- Orange Juice SM (Cold)
(66, 5, 16), -- Orange Juice LRG (Cold)
(66, 6, 18); -- Orange Juice XLG (Cold)

-- Iced Tea (Cold Drinks)
INSERT INTO Product_Size_Price (ProductID, SizeID, Price) VALUES
(67, 4, 13), -- Iced Tea SM (Cold)
(67, 5, 15), -- Iced Tea LRG (Cold)
(67, 6, 17), -- Iced Tea XLG (Cold)

(68, 4, 16), -- Chai Tea Chiller SM (Cold)
(68, 5, 18), -- Chai Tea Chiller LRG (Cold)
(68, 6, 20); -- Chai Tea Chiller XLG (Cold)

-- 7. Insert Suppliers (Vendors providing ingredients)
INSERT INTO Suppliers (SupplierName, Phone, Email) VALUES
('Golden Beans Coffee Co.', '+972591234567', 'contact@goldenbeans.com'),
('FreshDairy Supplies', '+972598765432', 'sales@freshdairy.ps'),
('SweetNest Syrups', '+972599876543', 'syrup@sweetnest.jo'),
('ColdChain Logistics', '+972591122334', 'logistics@ccl.ps');

-- 8. Insert Employees (Staff working at branches)
-- Ramallah - Al-Tira (BranchID = 1)
INSERT INTO Employees (FullName, HireDate, Salary, BranchID, RoleID) VALUES
('Ahmed Ali', '2022-03-15', 3000.00, 1, 1), -- Manager
('Layla Hassan', '2023-06-22', 1800.00, 1, 2), -- Cashier
('Omar Khalid', '2024-01-10', 1600.00, 1, 3), -- Barista
('Nora Mohamed', '2023-09-05', 1700.00, 1, 4); -- Inventory Clerk

-- Al-Bireh - Ammar Tower (BranchID = 2)
INSERT INTO Employees (FullName, HireDate, Salary, BranchID, RoleID) VALUES
('Sara Naser', '2021-11-05', 2800.00, 2, 1), -- Manager
('Tareq Zaid', '2023-09-18', 1750.00, 2, 2), -- Cashier
('Yara Mahmoud', '2024-02-01', 1600.00, 2, 3), -- Barista
('Hossam Fawzi', '2023-12-12', 1650.00, 2, 4); -- Inventory Clerk

-- Ramallah - Sarda Station (BranchID = 3)
INSERT INTO Employees (FullName, HireDate, Salary, BranchID, RoleID) VALUES
('Khaled Maher', '2022-05-12', 2900.00, 3, 1), -- Manager
('Noor Jamal', '2023-10-20', 1700.00, 3, 2), -- Cashier
('Hadi Sami', '2024-03-05', 1550.00, 3, 3), -- Barista
('Lama Abu Ghazal', '2023-08-15', 1600.00, 3, 4); -- Inventory Clerk

-- Nablus - North Gate (BranchID = 4)
INSERT INTO Employees (FullName, HireDate, Salary, BranchID, RoleID) VALUES
('Rana Adel', '2021-08-25', 2950.00, 4, 1), -- Manager
('Ziad Karim', '2023-07-10', 1750.00, 4, 2), -- Cashier
('Dina Fares', '2024-01-15', 1600.00, 4, 3), -- Barista
('Ali Sabri', '2023-11-30', 1620.00, 4, 4); -- Inventory Clerk

-- Jericho - Extra Market (BranchID = 5)
INSERT INTO Employees (FullName, HireDate, Salary, BranchID, RoleID) VALUES
('Majed Tawfiq', '2022-10-01', 3100.00, 5, 1), -- Manager
('Maya Khalil', '2023-11-05', 1800.00, 5, 2), -- Cashier
('Fadi Yousef', '2024-02-10', 1600.00, 5, 3), -- Barista
('Salma Osman', '2023-10-25', 1680.00, 5, 4); -- Inventory Clerk

-- 9. Update Managers for each branch
UPDATE Branches SET ManagerID = 1 WHERE BranchID = 1; -- Ahmad Ali
UPDATE Branches SET ManagerID = 5 WHERE BranchID = 2; -- Sara Naser
UPDATE Branches SET ManagerID = 9 WHERE BranchID = 3; -- Khalid Maher
UPDATE Branches SET ManagerID = 13 WHERE BranchID = 4; -- Rana Adel
UPDATE Branches SET ManagerID = 17 WHERE BranchID = 5; -- Majed Tawfiq

-- 10. Insert Users (Login credentials for employees)
-- Every sample user's password is: password123
-- Hashes were generated with werkzeug.security.generate_password_hash (scrypt, salted)
INSERT INTO Users (Username, PasswordHash, EmployeeID) VALUES
('ahmadali', 'scrypt:32768:8:1$SURVubb2jcCB0jln$dcf7dfed19504a3ea54b358b68cfe1be93fc9839cfd1932310e7bfed1c225ddfc9882f589619785888ec50fd726f7538bff3e9b5e0a0332a1215adefa0951a80', 1),
('laylahassan', 'scrypt:32768:8:1$jsi0CdqB48Cje2rp$240faeba60c3323b58947f12583dd6e00cab36b4aed36d5421a8946680a85e6a4bbb729967e4f8cc633d832e428f10ced71490556622ad619ff9994a3607e5e8', 2),
('omarkhaled', 'scrypt:32768:8:1$3LGQMCoV2m0nVZbt$1fcd95f23b35a17e324dbcd51b447f74ef42cf28595472f4c91c9710a3446c0449f197e104ca5c89c68e9b7f43c1b5e644ef511007c00b5ed74501ecd14b852d', 3),
('saranaser', 'scrypt:32768:8:1$fPGsDbhfTJg5beLX$89db9d4b62b2c0f57cce297173295ed03dc66c1d2226c77bec41d164b6eee892a3f8d3acd36cff85f0e3278a0d7f2d181a0adaf6a00b126357aebdcc462f30c7', 5),
('tareqzaid', 'scrypt:32768:8:1$5MGnqpyEbKVQIVOS$0b97020c3ddc60c9b2b021ab4133464c2bff76ffe9668a05f9a4ad1b55c7cafceb8a2785ca1fd844491e63435361b6e9867935ba08c2cd0102581d29bb4718b7', 6),
('yaramahmoud', 'scrypt:32768:8:1$iMCxwtxzGy7OZmIZ$098e50319e90aa121239584fa18391a7e1784fa52700d4207e706390e873145dc9420e0d2c89fddd94cca03a10f3977f577b74a48dc322e9fd8aafad10552c68', 7),
('khalidmaher', 'scrypt:32768:8:1$0kuDZ0FC0kYSgi4I$33dd3a961cc4e2047e8134c0b0becddf814dd0281b2aaf2c50265668f51aefd96bdd0fca5423dff66d9d01e164d597ba0325885fce47a71efe0cdbcb6758c8a3', 9),
('noorjamal', 'scrypt:32768:8:1$4KqQethOKr1apkKF$ebe78a7ef2b529f5dcf173e1a593b2cb34db7bff8ab960f275477d6e6c7363f746aa170253cbd9ea8c26fac7d1b6d0f61d2b6afa64b703487d5025dcd1c3278b', 10),
('hadisami', 'scrypt:32768:8:1$NIWYZxXY7iiCcgUR$9687c9bebd6b24f31daa53fc99d9210fe873ff1746e514a58a71fa6c661b20413235902d95670d8564dbffa8e8fb17b413481a50d92be6c00c2e50e85d2d4389', 11),
('ranaadel', 'scrypt:32768:8:1$tCH7FAV5dtKFpVZx$329835d1e6b623597fa068bb4f87cb58bea12c3ba34d6d0424b0c2005ee3beecf550d04a25339c36552ebebe13926c5d9048fd856a7ef6d77998622da64686f1', 13),
('ziadkarim', 'scrypt:32768:8:1$4CpySuGdVB7czlUZ$6b4ed4ecee4e859cc71396bc7053b94ee1706944de76a19b9c46d0486756ec562aa12b202ee8f7421da2e9e4a6933fdf1b9b17035085e536eb280cf52f8c202c', 14),
('dinafares', 'scrypt:32768:8:1$TeWRwTPvtO6Mjd3r$9fab61ebaa07dbcb32f75cbcfbdd66f7be5c88ba4a8459954dee351d2a2f858c09d0c58a97b99b5a6b6b332a84c1db27ea4b139b5cddc99da06e02917fbbe3c7', 15),
('majedtawfiq', 'scrypt:32768:8:1$s5j5y7jPhtNFsfvt$7df6066b8a4ec24c28eb04d99fb1ceccb8ca9acb37efc4fa3dc80f0b559a0abea690689cb982c90dc8077403619d98431847a87659959d9cadce192c20b96671', 17),
('mayakhalil', 'scrypt:32768:8:1$95pm2lMEsNVG653q$08f892e34ab981443184476956cbf45861fef75bf3b7e481c60d7234a6804f5ba25b798201121d3e8109d482316ceefc751ccc54cc6b3d5b5796a5806cbb982a', 18),
('fadiyousef', 'scrypt:32768:8:1$ENDAbIEdMBbDCq3j$2982a8a425275f1536449cd7d6334aba8c1b8feebc45fa026c5d54efa4146f61a02becbca981e9846279708117fb069003153d19df9b77d31d924d18982f56c8', 19);

-- Insert Inventory for Branch 1 - Ramallah - Al-Tira
INSERT INTO Inventory (BranchID, ProductID, SizeID, Quantity, MinStockLevel, ExpiryDate)
SELECT 
    1 AS BranchID,
    psp.ProductID,
    psp.SizeID,
    FLOOR(15 + RAND() * 35) AS Quantity,
    10 AS MinStockLevel,
    CASE 
        WHEN p.Type = 'Cold' AND c.CategoryName IN ('Fresh Juice', 'Smoothies') THEN '2025-06-30'
        ELSE '2025-12-31'
    END AS ExpiryDate
FROM Product_Size_Price psp
JOIN Products p ON psp.ProductID = p.ProductID
JOIN Categories c ON p.CategoryID = c.CategoryID
JOIN Sizes s ON psp.SizeID = s.SizeID AND p.Type = s.Type; -- التحقق من توافق النوع

-- Branch 2
INSERT INTO Inventory (BranchID, ProductID, SizeID, Quantity, MinStockLevel, ExpiryDate)
SELECT 
    2 AS BranchID,
    psp.ProductID,
    psp.SizeID,
    FLOOR(15 + RAND() * 35),
    10,
    CASE 
        WHEN p.Type = 'Cold' AND c.CategoryName IN ('Fresh Juice', 'Smoothies') THEN '2025-06-30'
        ELSE '2025-12-31'
    END
FROM Product_Size_Price psp
JOIN Products p ON psp.ProductID = p.ProductID
JOIN Categories c ON p.CategoryID = c.CategoryID
JOIN Sizes s ON psp.SizeID = s.SizeID AND p.Type = s.Type;

-- Branch 3
INSERT INTO Inventory (BranchID, ProductID, SizeID, Quantity, MinStockLevel, ExpiryDate)
SELECT 
    3,
    psp.ProductID,
    psp.SizeID,
    FLOOR(15 + RAND() * 35),
    10,
    CASE 
        WHEN p.Type = 'Cold' AND c.CategoryName IN ('Fresh Juice', 'Smoothies') THEN '2025-06-30'
        ELSE '2025-12-31'
    END
FROM Product_Size_Price psp
JOIN Products p ON psp.ProductID = p.ProductID
JOIN Categories c ON p.CategoryID = c.CategoryID
JOIN Sizes s ON psp.SizeID = s.SizeID AND p.Type = s.Type;

-- Branch 4
INSERT INTO Inventory (BranchID, ProductID, SizeID, Quantity, MinStockLevel, ExpiryDate)
SELECT 
    4,
    psp.ProductID,
    psp.SizeID,
    FLOOR(15 + RAND() * 35),
    10,
    CASE 
        WHEN p.Type = 'Cold' AND c.CategoryName IN ('Fresh Juice', 'Smoothies') THEN '2025-06-30'
        ELSE '2025-12-31'
    END
FROM Product_Size_Price psp
JOIN Products p ON psp.ProductID = p.ProductID
JOIN Categories c ON p.CategoryID = c.CategoryID
JOIN Sizes s ON psp.SizeID = s.SizeID AND p.Type = s.Type;

-- Branch 5
INSERT INTO Inventory (BranchID, ProductID, SizeID, Quantity, MinStockLevel, ExpiryDate)
SELECT 
    5,
    psp.ProductID,
    psp.SizeID,
    FLOOR(15 + RAND() * 35),
    10,
    CASE 
        WHEN p.Type = 'Cold' AND c.CategoryName IN ('Fresh Juice', 'Smoothies') THEN '2025-06-30'
        ELSE '2025-12-31'
    END
FROM Product_Size_Price psp
JOIN Products p ON psp.ProductID = p.ProductID
JOIN Categories c ON p.CategoryID = c.CategoryID
JOIN Sizes s ON psp.SizeID = s.SizeID AND p.Type = s.Type;

-- 12. Insert Customers (Registered customers)
INSERT INTO Customers (FullName, Phone, Email, JoinDate) VALUES
('Yara Shalabi', '+972591234567', 'yara.shalabi@example.com', '2023-05-12'),
('Mohammad Hani', '+972598765432', 'mohammad.hani@example.com', '2023-08-23'),
('Rana Adel', '+972599876543', 'rana.adel@example.com', '2024-01-15'),
('Khalid Tariq', '+972591122334', 'khalid.tariq@example.com', '2022-12-01'),
('Lina Fares', '+972592233445', 'lina.fares@example.com', '2023-11-10'),
('Omar Hassan', '+966501234567', 'omar.h@example.com', '2021-11-10'),
('Lina Ahmed', '+966502345678', 'lina.ahmed@example.com', '2022-11-10'),
('Khalid Ibrahim', '+966503456789', 'khalid.i@example.com', '2024-11-10'),
('Noura Ali', '+966504567890', 'noura.ali@example.com','2021-05-12');

-- 13. Insert Orders (Customer transactions)
INSERT INTO Orders (OrderDate, TotalAmount, EmployeeID, BranchID, CustomerID) VALUES
('2025-04-01 09:30:00', 48.00, 2, 1, 1),   -- Order by Layla Hassan (EmployeeID=2) - Branch 1 - Customer Yara Shalabi
('2025-04-01 11:45:00', 62.00, 5, 2, 2),   -- Order by Tareq Zaid (EmployeeID=5) - Branch 2 - Customer Mohammad Hani
('2025-04-02 14:20:00', 34.00, 3, 1, 3),   -- Order by Omar Khaled (EmployeeID=3) - Branch 1 - Customer Rana Adel
('2025-04-03 16:10:00', 56.00, 6, 3, 4),   -- Order by Yara Mahmoud (EmployeeID=6) - Branch 3 - Customer Khalid Tariq
('2025-04-05 10:05:00', 40.00, 1, 1, 5),   -- Order by Ahmad Ali (Manager, EmployeeID=1) - Branch 1 - Customer Lina Fares
('2025-04-05 11:30:00', 30.00, 14, 5, NULL),-- Order by Maya Khalil (EmployeeID=14) - Branch 5 - Customer غير مسجل
('2025-04-06 15:45:00', 64.00, 10, 4, 2); -- Order by Rana Adel (EmployeeID=10) - Branch 4 - Customer Mohammad Hani

-- 14. Insert Order_Items (Details of items sold in each order)
-- (OrderID, ProductID, SizeID, Quantity, Subtotal)
INSERT INTO Order_Items (OrderID, ProductID, SizeID, Quantity, Subtotal) VALUES
(1, 1, 2, 2, 32.00),  -- 2 × Cappuccino LRG
(1, 10, 1, 1, 16.00); -- 1 × Chai Tea Latte SM
INSERT INTO Order_Items (OrderID, ProductID, SizeID, Quantity, Subtotal) VALUES
(2, 12, 6, 1, 20.00),  -- 1 × Caramel Latte XLG
(2, 47, 2, 2, 30.00); -- 2 × GJ’s Signature Hot Chocolate LRG
INSERT INTO Order_Items (OrderID, ProductID, SizeID, Quantity, Subtotal) VALUES
(3, 51, 5, 1, 18.00),  -- 1 × Strawberry Milkshake LRG
(3, 55, 4, 2, 32.00); -- 2 × Iced Caramel Latte SM
INSERT INTO Order_Items (OrderID, ProductID, SizeID, Quantity, Subtotal) VALUES
(4, 54, 4, 3, 15.00); -- 3 × Vanilla Ice Cream SM
INSERT INTO Order_Items (OrderID, ProductID, SizeID, Quantity, Subtotal) VALUES
(5, 1, 3, 2, 36.00),  -- 2 × Cappuccino XLG
(5, 64, 5, 1, 16.00); -- 1 × Orange Juice LRG
INSERT INTO Order_Items (OrderID, ProductID, SizeID, Quantity, Subtotal) VALUES
(6, 65, 4, 2, 28.00); -- 2 × Iced Tea SM
INSERT INTO Order_Items (OrderID, ProductID, SizeID, Quantity, Subtotal) VALUES
(7, 12, 6, 2, 36.00), -- 2 × Caramel Latte XLG
(7, 64, 5, 1, 16.00); -- 1 × Orange Juice LRG

-- 15. Insert Transactions (Logs of inventory movement)
-- Insert Transactions (Logs of inventory movement)
INSERT INTO Transactions (ProductID, SizeID, BranchID, Quantity, TransactionType, TransactionDate) VALUES
-- Supply Transactions
(1, 2, 1, 50, 'Supply', '2025-04-01 08:00:00'), -- Supply: Cappuccino LRG to Ramallah - Al-Tira
(10, 1, 1, 30, 'Supply', '2025-04-01 09:00:00'), -- Supply: Chai Tea Latte SM to Ramallah - Al-Tira
(12, 3, 2, 40, 'Supply', '2025-04-02 08:30:00'), -- Supply: Caramel Latte XLG to Al-Bireh - Ammar Tower
(51, 5, 2, 35, 'Supply', '2025-04-02 09:15:00'), -- Supply: Strawberry Milkshake LRG to Al-Bireh - Ammar Tower
(64, 2, 3, 50, 'Supply', '2025-04-03 08:45:00'), -- Supply: Orange Juice LRG in Ramallah - Sarda Station
(47, 3, 3, 30, 'Supply', '2025-04-03 09:30:00'), -- Supply: GJs Signature Hot Chocolate XLG in Ramallah - Sarda Station
(54, 1, 5, 20, 'Supply', '2025-04-04 10:00:00'), -- Supply: Vanilla Ice Cream SM to Jericho - Extra Market
(65, 6, 5, 40, 'Supply', '2025-04-04 11:00:00'), -- Supply: Iced Tea XLG to Jericho - Extra Market
-- Sale Transactions
(1, 2, 1, 2, 'Sale', '2025-04-01 09:30:00'),     -- Sale: 2 x Cappuccino LRG in Ramallah - Al-Tira
(10, 1, 1, 1, 'Sale', '2025-04-01 11:45:00'),    -- Sale: 1 x Chai Tea Latte SM in Ramallah - Al-Tira
(12, 3, 2, 1, 'Sale', '2025-04-02 14:20:00'),   -- Sale: 1 x Caramel Latte XLG in Al-Bireh - Ammar Tower
(47, 2, 2, 2, 'Sale', '2025-04-02 15:10:00'),   -- Sale: 2 x GJ’s Signature Hot Chocolate LRG to Al-Bireh - Ammar Tower
(51, 5, 3, 1, 'Sale', '2025-04-03 16:10:00'),   -- Sale: 1 x Strawberry Milkshake LRG to Ramallah - Sarda Station
(64, 2, 3, 1, 'Sale', '2025-04-03 16:20:00'),   -- Sale: 1 x Orange Juice LRG to Ramallah - Sarda Station
(1, 3, 1, 2, 'Sale', '2025-04-05 10:05:00'),    -- Sale: 2 x Cappuccino XLG to Ramallah - Al-Tira
(65, 6, 1, 1, 'Sale', '2025-04-05 10:15:00'),   -- Sale: 1 x Iced Tea XLG to Ramallah - Al-Tira
-- Waste Transactions
(54, 1, 1, 2, 'Waste', '2025-04-03 16:15:00'),  -- Waste: 2 x Vanilla Ice Cream SM at Ramallah - Al-Tira
(10, 2, 2, 1, 'Waste', '2025-04-04 09:00:00'),  -- Waste: 1 x Chai Tea Latte LRG at Al-Bireh - Ammar Tower
(12, 3, 3, 1, 'Waste', '2025-04-05 11:00:00');  -- Waste: 1 x Caramel Latte XLG at Ramallah - Sarda Station