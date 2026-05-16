SELECT TOP 3 
    st.StoreID,
    st.StoreName,
    SUM(s.TotalAmount) AS TotalRevenue
FROM Sales s
JOIN Stores st
    ON s.StoreID = st.StoreID
WHERE DATEPART(QUARTER, s.SaleDate) = DATEPART(QUARTER, GETDATE())
    AND YEAR(s.SaleDate) = YEAR(GETDATE())
GROUP BY st.StoreID, st.StoreName
ORDER BY TotalRevenue DESC;

WITH TotalStoreRevenue AS (
    SELECT SUM(sd.Quantity * sd.UnitPrice) AS TotalRevenue
    FROM Sales s
    JOIN SalesDetails sd
        ON s.SaleID = sd.SaleID
    WHERE s.StoreID = 5
        AND YEAR(s.SaleDate) = YEAR(GETDATE()) - 1
)

SELECT 
    sd.ProductID,
    p.ProductName,
    SUM(sd.Quantity * sd.UnitPrice) AS ProductRevenue,
    ROUND(
        SUM(sd.Quantity * sd.UnitPrice) * 100.0 /
        (SELECT TotalRevenue FROM TotalStoreRevenue),
        2
    ) AS ContributionPercent
FROM Sales s
JOIN SalesDetails sd
    ON s.SaleID = sd.SaleID
JOIN Products p
    ON sd.ProductID = p.ProductID
WHERE s.StoreID = 5
    AND YEAR(s.SaleDate) = YEAR(GETDATE()) - 1
GROUP BY sd.ProductID, p.ProductName
ORDER BY ContributionPercent DESC;

SELECT 
    c.CustomerID,
    c.CustomerName,
    COUNT(s.SaleID) AS TotalOrders,
    SUM(s.TotalAmount) AS TotalSpent
FROM Customers c
JOIN Sales s
    ON c.CustomerID = s.CustomerID
WHERE YEAR(s.SaleDate) = 2024
GROUP BY c.CustomerID, c.CustomerName
HAVING SUM(s.TotalAmount) > 10000
ORDER BY TotalSpent DESC;

CREATE INDEX idx_sales_date_store
ON Sales(SaleDate, StoreID);

CREATE INDEX idx_sales_customer
ON Sales(CustomerID);

CREATE INDEX idx_salesdetails_saleid
ON SalesDetails(SaleID);

CREATE INDEX idx_salesdetails_productid
ON SalesDetails(ProductID);

-- index cho bảng Products
CREATE INDEX idx_products_productid
ON Products(ProductID);