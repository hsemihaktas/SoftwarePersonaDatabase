-- =====================================================
-- NovaStore E-Ticaret Veri Yönetim Sistemi
-- Öğrenci: Hasan Semih AKTAŞ
-- Tarih   : 25-11-2026
-- =====================================================
-- NOT: Dosya UTF-8 olarak kaydedilmiştir (Türkçe karakterler için).


-- =====================================================
-- BÖLÜM 1: VERİ TABANI TASARIMI (DDL)
-- =====================================================

-- ► 0. Script'in tekrar çalıştırılabilmesi için varsa eski veri tabanını sil
USE master;
GO

IF DB_ID('NovaStoreDB') IS NOT NULL
BEGIN
    ALTER DATABASE NovaStoreDB SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE NovaStoreDB;
END
GO

-- ► 1. Veri Tabanı Oluşturma
--   Turkish_CI_AS: ı, ş, ğ, İ gibi Türkçe karakterlerin
--   varchar sütunlarda bozulmadan saklanması için.
CREATE DATABASE NovaStoreDB COLLATE Turkish_CI_AS;
GO

USE NovaStoreDB;
GO

-- ► A. Categories (Kategoriler) Tablosu
CREATE TABLE Categories (
    CategoryID   INT          IDENTITY(1,1) PRIMARY KEY,
    CategoryName VARCHAR(50)  NOT NULL
);
GO

-- ► B. Products (Ürünler) Tablosu
CREATE TABLE Products (
    ProductID   INT           IDENTITY(1,1) PRIMARY KEY,
    ProductName VARCHAR(100)  NOT NULL,
    Price       DECIMAL(10,2),
    Stock       INT           DEFAULT 0,
    CategoryID  INT,
    CONSTRAINT FK_Products_Categories
        FOREIGN KEY (CategoryID) REFERENCES Categories(CategoryID)
);
GO

-- ► C. Customers (Müşteriler) Tablosu
CREATE TABLE Customers (
    CustomerID INT           IDENTITY(1,1) PRIMARY KEY,
    FullName   VARCHAR(50),
    City       VARCHAR(20),
    Email      VARCHAR(100)  UNIQUE
);
GO

-- ► D. Orders (Siparişler) Tablosu
CREATE TABLE Orders (
    OrderID     INT           IDENTITY(1,1) PRIMARY KEY,
    CustomerID  INT,
    OrderDate   DATETIME      DEFAULT GETDATE(),
    TotalAmount DECIMAL(10,2),
    CONSTRAINT FK_Orders_Customers
        FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID)
);
GO

-- ► E. OrderDetails (Sipariş Detayları - Ara Tablo)
CREATE TABLE OrderDetails (
    DetailID  INT  IDENTITY(1,1) PRIMARY KEY,
    OrderID   INT,
    ProductID INT,
    Quantity  INT,
    CONSTRAINT FK_OrderDetails_Orders
        FOREIGN KEY (OrderID)   REFERENCES Orders(OrderID),
    CONSTRAINT FK_OrderDetails_Products
        FOREIGN KEY (ProductID) REFERENCES Products(ProductID)
);
GO

-- ► Bölüm 1 Kontrol: Oluşturulan tabloları listele
SELECT TABLE_NAME AS TabloAdı
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_TYPE = 'BASE TABLE';
GO


-- =====================================================
-- BÖLÜM 2: VERİ GİRİŞİ (DML - INSERT)
-- =====================================================

-- ► Görev 1: 5 Kategori
INSERT INTO Categories (CategoryName) VALUES
('Elektronik'),
('Giyim'),
('Kitap'),
('Kozmetik'),
('Ev ve Yaşam');
GO

-- ► Görev 2: 12 Ürün (her kategoride 2-3 ürün)
--   Stok değerleri kasıtlı olarak bazı ürünlerde 20'nin
--   altında tutulmuştur (Bölüm 3 - Sorgu 1 için).
INSERT INTO Products (ProductName, Price, Stock, CategoryID) VALUES
-- Elektronik (CategoryID = 1)
('Samsung Galaxy S24',   25000.00,   8,  1),
('iPhone 15',            35000.00,   5,  1),
('Bluetooth Kulaklık',    1200.00,  50,  1),
-- Giyim (CategoryID = 2)
('Erkek Mont',              850.00,  19,  2),
('Kadın Elbise',            650.00,  25,  2),
('Spor Ayakkabı',          1500.00,  18,  2),
-- Kitap (CategoryID = 3)
('Python Programlama',      120.00, 100,  3),
('SQL Server Temelleri',     95.00,  75,  3),
-- Kozmetik (CategoryID = 4)
('Yüz Kremi',               350.00,  60,  4),
('Şampuan',                  85.00,  90,  4),
-- Ev ve Yaşam (CategoryID = 5)
('Kahve Makinesi',         2500.00,  12,  5),
('Ütü',                      750.00,  15,  5);
GO

-- ► Görev 3: 6 Müşteri
INSERT INTO Customers (FullName, City, Email) VALUES
('Ahmet Yılmaz',  'İstanbul', 'ahmet.yilmaz@email.com'),
('Fatma Demir',   'Ankara',   'fatma.demir@email.com'),
('Mehmet Kaya',   'İzmir',    'mehmet.kaya@email.com'),
('Ayşe Çelik',    'Bursa',    'ayse.celik@email.com'),
('Ali Öztürk',    'Antalya',  'ali.ozturk@email.com'),
('Zeynep Arslan', 'İstanbul', 'zeynep.arslan@email.com');
GO

-- ► Görev 4: 10 Sipariş (farklı tarihlerde)
--   Tarihler YYYYMMDD formatındadır: SQL Server dil ayarından bağımsız çalışır.
--   TotalAmount = OrderDetails içindeki (Quantity × Price) toplamıyla eşleşir.
INSERT INTO Orders (CustomerID, OrderDate, TotalAmount) VALUES
(1, '20251115', 35000.00),  -- Sipariş 1 : Ahmet Yılmaz
(2, '20251220',   955.00),  -- Sipariş 2 : Fatma Demir
(3, '20260110',  1440.00),  -- Sipariş 3 : Mehmet Kaya
(4, '20260205',  1650.00),  -- Sipariş 4 : Ayşe Çelik
(5, '20260318',  2500.00),  -- Sipariş 5 : Ali Öztürk
(1, '20260522',  2350.00),  -- Sipariş 6 : Ahmet Yılmaz
(6, '20260714', 25000.00),  -- Sipariş 7 : Zeynep Arslan
(2, '20260830',   405.00),  -- Sipariş 8 : Fatma Demir
(3, '20260912',   920.00),  -- Sipariş 9 : Mehmet Kaya
(5, '20261025',  3200.00);  -- Sipariş 10: Ali Öztürk
GO

-- ► Görev 4 (devam): Sipariş Detayları (OrderDetails)
INSERT INTO OrderDetails (OrderID, ProductID, Quantity) VALUES
-- Sipariş 1 → iPhone 15 (1 × 35000) = 35000
(1,  2, 1),
-- Sipariş 2 → Yüz Kremi (2 × 350) + Şampuan (3 × 85) = 700 + 255 = 955
(2,  9, 2),
(2, 10, 3),
-- Sipariş 3 → Bluetooth Kulaklık (1 × 1200) + Python Programlama (2 × 120) = 1440
(3,  3, 1),
(3,  7, 2),
-- Sipariş 4 → Kadın Elbise (2 × 650) + Yüz Kremi (1 × 350) = 1650
(4,  5, 2),
(4,  9, 1),
-- Sipariş 5 → Kahve Makinesi (1 × 2500) = 2500
(5, 11, 1),
-- Sipariş 6 → Erkek Mont (1 × 850) + Spor Ayakkabı (1 × 1500) = 2350
(6,  4, 1),
(6,  6, 1),
-- Sipariş 7 → Samsung Galaxy S24 (1 × 25000) = 25000
(7,  1, 1),
-- Sipariş 8 → SQL Server Temelleri (3 × 95) + Python Programlama (1 × 120) = 405
(8,  8, 3),
(8,  7, 1),
-- Sipariş 9 → Ütü (1 × 750) + Şampuan (2 × 85) = 920
(9, 12, 1),
(9, 10, 2),
-- Sipariş 10 → Erkek Mont (2 × 850) + Spor Ayakkabı (1 × 1500) = 3200
(10,  4, 2),
(10,  6, 1);
GO

-- ► Bölüm 2 Kontrol: Tablolara eklenen kayıt sayıları
SELECT 'Categories'   AS Tablo, COUNT(*) AS KayıtSayısı FROM Categories
UNION ALL SELECT 'Products',     COUNT(*) FROM Products
UNION ALL SELECT 'Customers',    COUNT(*) FROM Customers
UNION ALL SELECT 'Orders',       COUNT(*) FROM Orders
UNION ALL SELECT 'OrderDetails', COUNT(*) FROM OrderDetails;
GO


-- =====================================================
-- BÖLÜM 3: SORGULAMA VE ANALİZ (DQL)
-- =====================================================

-- ► Sorgu 1 (Temel Listeleme): Stok miktarı 20'den az olan ürünler (azalan sıra)
--   Kullanılan: SELECT, WHERE, ORDER BY
SELECT
    ProductName AS ÜrünAdı,
    Stock       AS StokMiktarı
FROM Products
WHERE Stock < 20
ORDER BY Stock DESC;
GO


-- ► Sorgu 2 (Veri Birleştirme): Hangi müşteri, hangi tarihte sipariş vermiş?
--   Kullanılan: INNER JOIN (Customers + Orders)
SELECT
    c.FullName    AS MüşteriAdı,
    c.City        AS Şehir,
    o.OrderDate   AS SiparişTarihi,
    o.TotalAmount AS ToplamTutar
FROM Customers c
INNER JOIN Orders o ON c.CustomerID = o.CustomerID;
GO


-- ► Sorgu 3 (Çoklu Birleştirme ve Detay Raporu): Ahmet Yılmaz'ın aldığı ürünler
--   Kullanılan: 5 tablo zincirleme JOIN
SELECT
    p.ProductName    AS ÜrünAdı,
    p.Price          AS Fiyat,
    cat.CategoryName AS Kategori
FROM Customers c
INNER JOIN Orders       o   ON c.CustomerID = o.CustomerID
INNER JOIN OrderDetails od  ON o.OrderID    = od.OrderID
INNER JOIN Products     p   ON od.ProductID = p.ProductID
INNER JOIN Categories   cat ON p.CategoryID = cat.CategoryID
WHERE c.FullName = 'Ahmet Yılmaz';
GO


-- ► Sorgu 4 (Gruplama ve Aggregate Fonksiyonlar): Kategori bazında ürün sayısı
--   Kullanılan: LEFT JOIN, GROUP BY, COUNT()
SELECT
    cat.CategoryName   AS Kategori,
    COUNT(p.ProductID) AS ÜrünSayısı
FROM Categories cat
LEFT JOIN Products p ON cat.CategoryID = p.CategoryID
GROUP BY cat.CategoryID, cat.CategoryName;
GO


-- ► Sorgu 5 (Ciro Analizi - Zor): Müşteri bazında toplam ciro (en çoktan en aza)
--   Kullanılan: SUM(), GROUP BY, ORDER BY
SELECT
    c.FullName         AS MüşteriAdı,
    SUM(o.TotalAmount) AS ToplamHarcama
FROM Customers c
INNER JOIN Orders o ON c.CustomerID = o.CustomerID
GROUP BY c.CustomerID, c.FullName
ORDER BY ToplamHarcama DESC;
GO


-- ► Sorgu 6 (Zaman Analizi): Siparişlerin üzerinden geçen gün sayısı
--   Kullanılan: DATEDIFF(), GETDATE()
SELECT
    o.OrderID,
    c.FullName  AS MüşteriAdı,
    o.OrderDate AS SiparişTarihi,
    DATEDIFF(DAY, o.OrderDate, GETDATE()) AS GeçenGünSayısı
FROM Orders o
INNER JOIN Customers c ON o.CustomerID = c.CustomerID;
GO


-- =====================================================
-- BÖLÜM 4: İLERİ SEVİYE VERİ TABANI NESNELERİ
-- =====================================================

-- ► 1. View (Görünüm) Oluşturma: vw_SiparisOzet
--   Müşteri Adı, Sipariş Tarihi, Ürün Adı ve Adet bilgilerini
--   tek tablodaymış gibi getirir.
CREATE VIEW vw_SiparisOzet AS
SELECT
    c.FullName    AS MüşteriAdı,
    o.OrderDate   AS SiparişTarihi,
    p.ProductName AS ÜrünAdı,
    od.Quantity   AS Adet
FROM Customers c
INNER JOIN Orders       o  ON c.CustomerID = o.CustomerID
INNER JOIN OrderDetails od ON o.OrderID    = od.OrderID
INNER JOIN Products     p  ON od.ProductID = p.ProductID;
GO

-- View'i test etmek için:
SELECT * FROM vw_SiparisOzet;
GO


-- ► 2. Yedekleme (Backup): NovaStoreDB → C:\Yedek\
--   NOT: C:\Yedek\ klasörü önceden oluşturulmuş olmalı ve
--   SQL Server servis hesabının bu klasöre yazma izni bulunmalıdır.
--   WITH INIT: aynı dosya varsa üzerine yazar.
BACKUP DATABASE NovaStoreDB
TO DISK = 'C:\Yedek\NovaStoreDB.bak'
WITH INIT,
     NAME = 'NovaStoreDB Tam Yedek';
GO