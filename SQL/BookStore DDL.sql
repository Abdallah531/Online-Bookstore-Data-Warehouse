USE [master]
GO
/****** Object:  Database [Online Bookstore IS]    Script Date: 12/11/2026 7:45:43 PM ******/
CREATE DATABASE [Online Bookstore IS]
 CONTAINMENT = NONE
 ON  PRIMARY 
( NAME = N'Online Bookstore IS', FILENAME = N'C:\Program Files\Microsoft SQL Server\MSSQL16.MSSQLSERVER\MSSQL\DATA\Online Bookstore IS.mdf' , SIZE = 73728KB , MAXSIZE = UNLIMITED, FILEGROWTH = 65536KB )
 LOG ON 
( NAME = N'Online Bookstore IS_log', FILENAME = N'C:\Program Files\Microsoft SQL Server\MSSQL16.MSSQLSERVER\MSSQL\DATA\Online Bookstore IS_log.ldf' , SIZE = 73728KB , MAXSIZE = 2048GB , FILEGROWTH = 65536KB )
 WITH CATALOG_COLLATION = DATABASE_DEFAULT, LEDGER = OFF
GO
ALTER DATABASE [Online Bookstore IS] SET COMPATIBILITY_LEVEL = 160
GO
IF (1 = FULLTEXTSERVICEPROPERTY('IsFullTextInstalled'))
begin
EXEC [Online Bookstore IS].[dbo].[sp_fulltext_database] @action = 'enable'
end
GO
ALTER DATABASE [Online Bookstore IS] SET ANSI_NULL_DEFAULT OFF 
GO
ALTER DATABASE [Online Bookstore IS] SET ANSI_NULLS OFF 
GO
ALTER DATABASE [Online Bookstore IS] SET ANSI_PADDING OFF 
GO
ALTER DATABASE [Online Bookstore IS] SET ANSI_WARNINGS OFF 
GO
ALTER DATABASE [Online Bookstore IS] SET ARITHABORT OFF 
GO
ALTER DATABASE [Online Bookstore IS] SET AUTO_CLOSE OFF 
GO
ALTER DATABASE [Online Bookstore IS] SET AUTO_SHRINK OFF 
GO
ALTER DATABASE [Online Bookstore IS] SET AUTO_UPDATE_STATISTICS ON 
GO
ALTER DATABASE [Online Bookstore IS] SET CURSOR_CLOSE_ON_COMMIT OFF 
GO
ALTER DATABASE [Online Bookstore IS] SET CURSOR_DEFAULT  GLOBAL 
GO
ALTER DATABASE [Online Bookstore IS] SET CONCAT_NULL_YIELDS_NULL OFF 
GO
ALTER DATABASE [Online Bookstore IS] SET NUMERIC_ROUNDABORT OFF 
GO
ALTER DATABASE [Online Bookstore IS] SET QUOTED_IDENTIFIER OFF 
GO
ALTER DATABASE [Online Bookstore IS] SET RECURSIVE_TRIGGERS OFF 
GO
ALTER DATABASE [Online Bookstore IS] SET  DISABLE_BROKER 
GO
ALTER DATABASE [Online Bookstore IS] SET AUTO_UPDATE_STATISTICS_ASYNC OFF 
GO
ALTER DATABASE [Online Bookstore IS] SET DATE_CORRELATION_OPTIMIZATION OFF 
GO
ALTER DATABASE [Online Bookstore IS] SET TRUSTWORTHY OFF 
GO
ALTER DATABASE [Online Bookstore IS] SET ALLOW_SNAPSHOT_ISOLATION OFF 
GO
ALTER DATABASE [Online Bookstore IS] SET PARAMETERIZATION SIMPLE 
GO
ALTER DATABASE [Online Bookstore IS] SET READ_COMMITTED_SNAPSHOT OFF 
GO
ALTER DATABASE [Online Bookstore IS] SET HONOR_BROKER_PRIORITY OFF 
GO
ALTER DATABASE [Online Bookstore IS] SET RECOVERY FULL 
GO
ALTER DATABASE [Online Bookstore IS] SET  MULTI_USER 
GO
ALTER DATABASE [Online Bookstore IS] SET PAGE_VERIFY CHECKSUM  
GO
ALTER DATABASE [Online Bookstore IS] SET DB_CHAINING OFF 
GO
ALTER DATABASE [Online Bookstore IS] SET FILESTREAM( NON_TRANSACTED_ACCESS = OFF ) 
GO
ALTER DATABASE [Online Bookstore IS] SET TARGET_RECOVERY_TIME = 60 SECONDS 
GO
ALTER DATABASE [Online Bookstore IS] SET DELAYED_DURABILITY = DISABLED 
GO
ALTER DATABASE [Online Bookstore IS] SET ACCELERATED_DATABASE_RECOVERY = OFF  
GO
EXEC sys.sp_db_vardecimal_storage_format N'Online Bookstore IS', N'ON'
GO
ALTER DATABASE [Online Bookstore IS] SET QUERY_STORE = ON
GO
ALTER DATABASE [Online Bookstore IS] SET QUERY_STORE (OPERATION_MODE = READ_WRITE, CLEANUP_POLICY = (STALE_QUERY_THRESHOLD_DAYS = 30), DATA_FLUSH_INTERVAL_SECONDS = 900, INTERVAL_LENGTH_MINUTES = 60, MAX_STORAGE_SIZE_MB = 1000, QUERY_CAPTURE_MODE = AUTO, SIZE_BASED_CLEANUP_MODE = AUTO, MAX_PLANS_PER_QUERY = 200, WAIT_STATS_CAPTURE_MODE = ON)
GO
USE [Online Bookstore IS]
GO
/****** Object:  User [NT SERVICE\MSSQLServerOLAPService]    Script Date: 12/11/2026 7:45:43 PM ******/
CREATE USER [NT SERVICE\MSSQLServerOLAPService] FOR LOGIN [NT SERVICE\MSSQLServerOLAPService] WITH DEFAULT_SCHEMA=[dbo]
GO
ALTER ROLE [db_datareader] ADD MEMBER [NT SERVICE\MSSQLServerOLAPService]
GO
/****** Object:  Schema [DWH]    Script Date: 12/11/2026 7:45:43 PM ******/
CREATE SCHEMA [DWH]
GO
/****** Object:  Schema [ODS]    Script Date: 12/11/2026 7:45:43 PM ******/
CREATE SCHEMA [ODS]
GO
/****** Object:  Schema [STG]    Script Date: 12/11/2026 7:45:43 PM ******/
CREATE SCHEMA [STG]
GO
/****** Object:  Table [DWH].[DimBook]    Script Date: 12/11/2026 7:45:43 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [DWH].[DimBook](
	[Book_SK] [int] IDENTITY(1,1) NOT NULL,
	[Book_ID] [int] NOT NULL,
	[ISBN] [nvarchar](20) NULL,
	[Book_Title] [nvarchar](150) NULL,
	[Category_Name] [nvarchar](100) NULL,
	[Description] [nvarchar](250) NULL,
	[Price] [numeric](18, 2) NULL,
	[IsDeleted] [bit] NOT NULL,
 CONSTRAINT [PK_DimBook] PRIMARY KEY CLUSTERED 
(
	[Book_SK] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
 CONSTRAINT [UQ_DimBook_Book_ID] UNIQUE NONCLUSTERED 
(
	[Book_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [DWH].[DimDate]    Script Date: 12/11/2026 7:45:43 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [DWH].[DimDate](
	[Date_SK] [int] NOT NULL,
	[FullDate] [date] NOT NULL,
	[Day] [tinyint] NOT NULL,
	[Month] [tinyint] NOT NULL,
	[MonthName] [nvarchar](20) NOT NULL,
	[Quarter] [tinyint] NOT NULL,
	[Year] [smallint] NOT NULL,
	[DayOfWeek] [tinyint] NOT NULL,
	[DayName] [nvarchar](20) NOT NULL,
 CONSTRAINT [PK_DimDate] PRIMARY KEY CLUSTERED 
(
	[Date_SK] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
 CONSTRAINT [UQ_DimDate_FullDate] UNIQUE NONCLUSTERED 
(
	[FullDate] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [DWH].[DimPaymentMethod]    Script Date: 12/11/2026 7:45:43 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [DWH].[DimPaymentMethod](
	[PaymentMethod_SK] [int] IDENTITY(1,1) NOT NULL,
	[PaymentMethod] [nvarchar](50) NOT NULL,
 CONSTRAINT [PK_DimPaymentMethod] PRIMARY KEY CLUSTERED 
(
	[PaymentMethod_SK] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [DWH].[DimPromotionBenefit]    Script Date: 12/11/2026 7:45:43 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [DWH].[DimPromotionBenefit](
	[PromotionBenefit_SK] [int] IDENTITY(1,1) NOT NULL,
	[PromotionBenefit_ID] [int] NOT NULL,
	[PromotionPackage_SK] [int] NOT NULL,
	[Benefit_Code] [nvarchar](30) NULL,
	[Benefit_Name] [nvarchar](120) NULL,
	[Discount_Percent] [numeric](5, 2) NULL,
	[IsDeleted] [bit] NOT NULL,
 CONSTRAINT [PK_DimPromotionBenefit] PRIMARY KEY CLUSTERED 
(
	[PromotionBenefit_SK] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
 CONSTRAINT [UQ_DimPromotionBenefit] UNIQUE NONCLUSTERED 
(
	[PromotionBenefit_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [DWH].[DimPromotionPackage]    Script Date: 12/11/2026 7:45:43 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [DWH].[DimPromotionPackage](
	[PromotionPackage_SK] [int] IDENTITY(1,1) NOT NULL,
	[Promotion_ID] [int] NOT NULL,
	[Promotion_Code] [nvarchar](30) NULL,
	[Promotion_Name] [nvarchar](120) NULL,
	[IsDeleted] [bit] NOT NULL,
 CONSTRAINT [PK_DimPromotionPackage] PRIMARY KEY CLUSTERED 
(
	[PromotionPackage_SK] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
 CONSTRAINT [UQ_DimPromotionPackage] UNIQUE NONCLUSTERED 
(
	[Promotion_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [DWH].[FactSales]    Script Date: 12/11/2026 7:45:43 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [DWH].[FactSales](
	[FactSales_SK] [int] IDENTITY(1,1) NOT NULL,
	[SalesLineID] [int] NOT NULL,
	[SaleID] [int] NOT NULL,
	[ReceiptNumber] [nvarchar](60) NOT NULL,
	[LineNumber] [int] NOT NULL,
	[Book_SK] [int] NOT NULL,
	[Date_SK] [int] NOT NULL,
	[PaymentMethod_SK] [int] NOT NULL,
	[PromotionPackage_SK] [int] NULL,
	[Quantity] [int] NOT NULL,
	[UnitPrice] [numeric](18, 2) NOT NULL,
	[DiscountAmount] [numeric](18, 2) NULL,
	[IsDeleted] [bit] NOT NULL,
 CONSTRAINT [PK_FactSales] PRIMARY KEY CLUSTERED 
(
	[FactSales_SK] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
 CONSTRAINT [UQ_FactSales_Receipt_Line] UNIQUE NONCLUSTERED 
(
	[ReceiptNumber] ASC,
	[LineNumber] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
 CONSTRAINT [UQ_FactSales_SalesLineID] UNIQUE NONCLUSTERED 
(
	[SalesLineID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [ODS].[Book]    Script Date: 12/11/2026 7:45:43 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [ODS].[Book](
	[BookID] [int] NULL,
	[ISBN] [nvarchar](20) NULL,
	[BookTitle] [nvarchar](150) NULL,
	[CategoryID] [int] NULL,
	[Price] [nvarchar](30) NULL,
	[IsNew] [int] NULL
) ON [PRIMARY]
GO
/****** Object:  Table [ODS].[Categories]    Script Date: 12/11/2026 7:45:43 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [ODS].[Categories](
	[CategoryID] [int] NULL,
	[CategoryName] [nvarchar](100) NULL,
	[Description] [nvarchar](250) NULL,
	[IsNew] [int] NULL
) ON [PRIMARY]
GO
/****** Object:  Table [ODS].[Promotions]    Script Date: 12/11/2026 7:45:43 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [ODS].[Promotions](
	[PromotionBenefitID] [int] NULL,
	[PromotionID] [int] NULL,
	[PromotionCode] [nvarchar](30) NULL,
	[PromotionName] [nvarchar](120) NULL,
	[BenefitCode] [nvarchar](30) NULL,
	[BenefitName] [nvarchar](120) NULL,
	[DiscountPercent] [nvarchar](20) NULL,
	[IsNew] [int] NULL
) ON [PRIMARY]
GO
/****** Object:  Table [ODS].[Sales]    Script Date: 12/11/2026 7:45:43 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [ODS].[Sales](
	[SalesLineID] [int] NULL,
	[SaleID] [int] NULL,
	[ReceiptNumber] [nvarchar](30) NULL,
	[LineNumber] [int] NULL,
	[BookID] [int] NULL,
	[SaleDate] [nvarchar](30) NULL,
	[PaymentMethod] [nvarchar](50) NULL,
	[Quantity] [nvarchar](10) NULL,
	[UnitPrice] [nvarchar](30) NULL,
	[DiscountAmount] [nvarchar](30) NULL,
	[PromotionID] [int] NULL,
	[IsNew] [int] NULL
) ON [PRIMARY]
GO
/****** Object:  Table [STG].[Book]    Script Date: 12/11/2026 7:45:43 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [STG].[Book](
	[BookID] [int] NULL,
	[ISBN] [nvarchar](20) NULL,
	[BookTitle] [nvarchar](150) NULL,
	[CategoryID] [int] NULL,
	[CategoryName] [nvarchar](100) NULL,
	[Description] [nvarchar](250) NULL,
	[Price] [numeric](18, 2) NULL,
	[IsNew] [int] NULL
) ON [PRIMARY]
GO
/****** Object:  Table [STG].[PaymentMethod]    Script Date: 12/11/2026 7:45:43 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [STG].[PaymentMethod](
	[PaymentMethod] [nvarchar](50) NULL
) ON [PRIMARY]
GO
/****** Object:  Table [STG].[PromotionBenefits]    Script Date: 12/11/2026 7:45:43 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [STG].[PromotionBenefits](
	[PromotionBenefitID] [int] NOT NULL,
	[PromotionID] [int] NOT NULL,
	[BenefitCode] [nvarchar](30) NULL,
	[BenefitName] [nvarchar](120) NULL,
	[DiscountPercent] [numeric](5, 2) NULL,
	[IsNew] [int] NULL,
 CONSTRAINT [PK_STG_PromotionBenefits] PRIMARY KEY CLUSTERED 
(
	[PromotionBenefitID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [STG].[PromotionPackages]    Script Date: 12/11/2026 7:45:43 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [STG].[PromotionPackages](
	[PromotionID] [int] NOT NULL,
	[PromotionCode] [nvarchar](30) NULL,
	[PromotionName] [nvarchar](120) NULL,
	[IsNew] [int] NULL,
 CONSTRAINT [PK_STG_PromotionPackages] PRIMARY KEY CLUSTERED 
(
	[PromotionID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [STG].[Sales]    Script Date: 12/11/2026 7:45:43 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [STG].[Sales](
	[SalesLineID] [int] NOT NULL,
	[SaleID] [int] NOT NULL,
	[ReceiptNumber] [nvarchar](60) NOT NULL,
	[LineNumber] [int] NOT NULL,
	[BookID] [int] NOT NULL,
	[SaleDate] [date] NOT NULL,
	[PaymentMethod] [nvarchar](50) NULL,
	[Quantity] [int] NOT NULL,
	[UnitPrice] [numeric](18, 2) NOT NULL,
	[DiscountAmount] [numeric](18, 2) NULL,
	[PromotionID] [int] NULL,
	[IsNew] [int] NULL,
 CONSTRAINT [PK_STG_Sales] PRIMARY KEY CLUSTERED 
(
	[SalesLineID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
 CONSTRAINT [UQ_STG_Sales_Receipt_Line] UNIQUE NONCLUSTERED 
(
	[ReceiptNumber] ASC,
	[LineNumber] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
ALTER TABLE [DWH].[DimBook] ADD  CONSTRAINT [DF_DimBook_IsDeleted]  DEFAULT ((0)) FOR [IsDeleted]
GO
ALTER TABLE [DWH].[DimPromotionBenefit] ADD  CONSTRAINT [DF_DimPromotionBenefit_IsDeleted]  DEFAULT ((0)) FOR [IsDeleted]
GO
ALTER TABLE [DWH].[DimPromotionPackage] ADD  CONSTRAINT [DF_DimPromotionPackage_IsDeleted]  DEFAULT ((0)) FOR [IsDeleted]
GO
ALTER TABLE [DWH].[FactSales] ADD  CONSTRAINT [DF_FactSales_IsDeleted]  DEFAULT ((0)) FOR [IsDeleted]
GO
ALTER TABLE [ODS].[Book] ADD  DEFAULT ((1)) FOR [IsNew]
GO
ALTER TABLE [ODS].[Categories] ADD  DEFAULT ((1)) FOR [IsNew]
GO
ALTER TABLE [ODS].[Promotions] ADD  DEFAULT ((1)) FOR [IsNew]
GO
ALTER TABLE [ODS].[Sales] ADD  DEFAULT ((1)) FOR [IsNew]
GO
ALTER TABLE [STG].[PromotionBenefits] ADD  CONSTRAINT [DF_STG_PromotionBenefits_IsNew]  DEFAULT ((1)) FOR [IsNew]
GO
ALTER TABLE [STG].[PromotionPackages] ADD  CONSTRAINT [DF_STG_PromotionPackages_IsNew]  DEFAULT ((1)) FOR [IsNew]
GO
ALTER TABLE [STG].[Sales] ADD  DEFAULT ((1)) FOR [IsNew]
GO
USE [master]
GO
ALTER DATABASE [Online Bookstore IS] SET  READ_WRITE 
GO
