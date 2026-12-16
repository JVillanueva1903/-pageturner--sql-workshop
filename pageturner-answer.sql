# Tier 1 — Querying a Single Table Skills: SELECT, WHERE, ORDER BY, DISTINCT, LIMIT, LIKE 1. List every book's title and price, with the most expensive first.
SELECT Title, Price
FROM Books
ORDER BY Price DESC;

#2. Show the titles and publication years of all books published after the year 2000.
SELECT Title, PublicationYear
FROM Books
WHERE PublicationYear > 2000;

#3. List the full details of all customers from the USA.
SELECT *
FROM Customers
WHERE Country = 'USA';

#4. The marketing team wants to know which countries we have customers in. List each country only once. 
SELECT DISTINCT Country
FROM Customers;


# 5. Show the 5 cheapest books (title and price).
SELECT Title, Price
FROM Books
ORDER BY Price ASC
LIMIT 5;

# 6. Find every book whose title contains the word "Foundation".
SELECT *
FROM Books
WHERE Title LIKE '%Foundation%';

# 7. List all books that are out of stock (stock quantity of 0).
SELECT *
FROM Books
WHERE StockQuantity = 0;

# Tier 2 — Summarizing Data Skills: COUNT, SUM, AVG, MIN, MAX, GROUP BY, HAVING
#8. How many books does the store carry in total?
SELECT COUNT(*) AS TotalBooks
FROM Books;

#9. What is the average price of a book? (Round it to 2 decimal places.)
SELECT ROUND(AVG(Price), 2) AS AveragePrice
FROM Books;
#10. What are the highest and lowest book prices in the store?
SELECT
    MAX(Price) AS HighestPrice,
    MIN(Price) AS LowestPrice
FROM Books;
#11. How many books belong to each genre? Show the genre_id and the count. (Stretch the moment you're comfortable: show the genre name instead of its id — that needs a join, which is Tier 3.)
SELECT Genre_ID, COUNT(*) AS BookCount
FROM Books
GROUP BY Genre_ID;

#12. What is the total stock quantity held in each genre?
SELECT Genre_ID, SUM(StockQuantity) AS TotalStock
FROM Books
GROUP BY Genre_ID;
#13. List only the genres that contain more than 3 books.
SELECT Genre_ID, COUNT(*) AS BookCount
FROM Books
GROUP BY Genre_ID
HAVING COUNT(*) > 3;
#14. For each order status (Completed, Shipped, etc.), count how many orders have it.
SELECT Status, COUNT(*) AS OrderCount
FROM Orders
GROUP BY Status;

#Tier 3 — Combining Tables with JOINs Skills: INNER JOIN, LEFT JOIN, joining 3+ tables, grouping across joins
#15. List each book title alongside its author's full name (first and last name).
SELECT b.Title,
       CONCAT(a.FirstName, ' ', a.LastName) AS AuthorName
FROM Books b
JOIN Authors a
    ON b.Author_ID = a.Author_ID;
#16. List each book title alongside its genre name.
SELECT b.Title, g.Genre_Name
FROM Books b
JOIN Genres g
    ON b.Genre_ID = g.Genre_ID;
#17. Show every order's order id, order date, and the customer's full name.
SELECT o.Order_ID,
       o.Order_Date,
       CONCAT(c.FirstName, ' ', c.LastName) AS CustomerName
FROM Orders o
JOIN Customers c
    ON o.Customer_ID = c.Customer_ID;
#18. Show each order item's book title, quantity, and unit price.
SELECT b.Title,
       oi.Quantity,
       oi.UnitPrice
FROM OrderItems oi
JOIN Books b
    ON oi.Book_ID = b.Book_ID;
# 19. List every author and how many books they have written. Authors with no books should still appear, showing a count of 0.
SELECT
    a.Author_ID,
    CONCAT(a.FirstName, ' ', a.LastName) AS AuthorName,
    COUNT(b.Book_ID) AS BookCount
FROM Authors a
LEFT JOIN Books b
    ON a.Author_ID = b.Author_ID
GROUP BY a.Author_ID, a.FirstName, a.LastName;
#20. List every customer's full name and how many orders they have placed. Customers who have never ordered should still appear, showing 0.
SELECT
    CONCAT(c.FirstName, ' ', c.LastName) AS CustomerName,
    COUNT(o.Order_ID) AS OrderCount
FROM Customers c
LEFT JOIN Orders o
    ON c.Customer_ID = o.Customer_ID
GROUP BY c.Customer_ID, c.FirstName, c.LastName;
#21. For each book that has at least one review, show its title and its average rating(rounded to 1 decimal place).
SELECT b.Title,
       ROUND(AVG(r.Rating), 1) AS AverageRating
FROM Books b
JOIN Reviews r
    ON b.Book_ID = r.Book_ID
GROUP BY b.Book_ID, b.Title;
# Tier 4 — Subqueries & Nested Questions
# Skills: subqueries in WHERE, NOT IN / NOT EXISTS, combining everything
# 22. Find all books priced above the average book price.
SELECT Title, Price
FROM Books
WHERE Price > (
    SELECT AVG(Price)
    FROM Books
);
#23. Find all books that have never been ordered (they appear in books but never in order_items).
SELECT b.Title
FROM Books b
LEFT JOIN OrderItems oi
    ON b.Book_ID = oi.Book_ID
WHERE oi.Book_ID IS NULL;
#24. Find all customers who have never placed an order.
SELECT
    c.Customer_ID,
    CONCAT(c.FirstName, ' ', c.LastName) AS CustomerName
FROM Customers c
LEFT JOIN Orders o
    ON c.Customer_ID = o.Customer_ID
WHERE o.Order_ID IS NULL;
#25. Which book has the most total reviews? Show the title and the number of reviews.
SELECT b.Title,
       COUNT(r.Review_ID) AS ReviewCount
FROM Books b
JOIN Reviews r
    ON b.Book_ID = r.Book_ID
GROUP BY b.Book_ID, b.Title
ORDER BY ReviewCount DESC
LIMIT 1;
#Tier 5 — Stretch Challenges These combine joins, grouping, and subqueries. This is where the real thinking is — don't worry if they take some real effort.
# 26. Which single book has sold the most total copies (sum of quantities across all orders)? Show the title and the total copies sold.
SELECT b.Title,
       SUM(oi.Quantity) AS TotalCopiesSold
FROM Books b
JOIN OrderItems oi
    ON b.Book_ID = oi.Book_ID
GROUP BY b.Book_ID, b.Title
ORDER BY TotalCopiesSold DESC
LIMIT 1;
#27. Show the total revenue (quantity * unit_price) generated by each genre, highest first.
SELECT g.Genre_Name,
       SUM(oi.Quantity * oi.UnitPrice) AS TotalRevenue
FROM Genres g
JOIN Books b
    ON g.Genre_ID = b.Genre_ID
JOIN OrderItems oi
    ON b.Book_ID = oi.Book_ID
GROUP BY g.Genre_ID, g.Genre_Name
ORDER BY TotalRevenue DESC;
#28. Show each customer's full name and the total amount they have spent, highest spender first. (Customers who never ordered can be left out or shown as 0 — your choice; note which you did.)
SELECT
    CONCAT(c.FirstName, ' ', c.LastName) AS CustomerName,
    COALESCE(SUM(oi.Quantity * oi.UnitPrice), 0) AS TotalSpent
FROM Customers c
LEFT JOIN Orders o
    ON c.Customer_ID = o.Customer_ID
LEFT JOIN OrderItems oi
    ON o.Order_ID = oi.Order_ID
GROUP BY c.Customer_ID, c.FirstName, c.LastName
ORDER BY TotalSpent DESC;
# 29. Which author has the highest average review rating across all of their books?
SELECT
    CONCAT(a.FirstName, ' ', a.LastName) AS AuthorName,
    ROUND(AVG(r.Rating), 2) AS AverageRating
FROM Authors a
JOIN Books b
    ON a.Author_ID = b.Author_ID
JOIN Reviews r
    ON b.Book_ID = r.Book_ID
GROUP BY a.Author_ID, a.FirstName, a.LastName
ORDER BY AverageRating DESC
LIMIT 1;
#30. (Hard) For each genre, find the most expensive book in that genre — show the genre name, the book title, and its price.
SELECT g.Genre_Name,
       b.Title,
       b.Price
FROM Books b
JOIN Genres g
    ON b.Genre_ID = g.Genre_ID
WHERE b.Price = (
    SELECT MAX(b2.Price)
    FROM Books b2
    WHERE b2.Genre_ID = b.Genre_ID
);