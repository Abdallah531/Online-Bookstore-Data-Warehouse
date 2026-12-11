
/*========================================================
  SECTION 4: DWH INCREMENTAL LOAD
  Type 1 Dimensions + Incremental Fact Loading
========================================================*/

CREATE OR ALTER PROCEDURE DWH.Load_DWH_Incremental
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        BEGIN TRANSACTION;


        /*================================================
          1. UNKNOWN MEMBERS
        ================================================*/

        -- Unknown Book
        IF NOT EXISTS
        (
            SELECT 1 FROM DWH.DimBook WHERE Book_ID = -1
        )
        BEGIN
            SET IDENTITY_INSERT DWH.DimBook ON;

            INSERT INTO DWH.DimBook
            (
                Book_SK, Book_ID, ISBN,
                Book_Title, Category_Name,
                Description, Price, IsDeleted
            )
            VALUES
            (
                -1, -1, 'UNKNOWN', 'UNKNOWN',
                'UNKNOWN', 'UNKNOWN', 0, 0
            );

            SET IDENTITY_INSERT DWH.DimBook OFF;
        END;


        -- Unknown Promotion Package
        IF NOT EXISTS
        (
            SELECT 1
            FROM DWH.DimPromotionPackage
            WHERE Promotion_ID = -1
        )
        BEGIN
            SET IDENTITY_INSERT DWH.DimPromotionPackage ON;

            INSERT INTO DWH.DimPromotionPackage
            (
                PromotionPackage_SK,
                Promotion_ID,
                Promotion_Code,
                Promotion_Name,
                IsDeleted
            )
            VALUES
            (
                -1, -1, 'UNKNOWN', 'Unknown Package', 0
            );

            SET IDENTITY_INSERT DWH.DimPromotionPackage OFF;
        END;


        -- Unknown Payment Method
        IF NOT EXISTS
        (
            SELECT 1
            FROM DWH.DimPaymentMethod
            WHERE PaymentMethod = 'UNKNOWN'
        )
        BEGIN
            SET IDENTITY_INSERT DWH.DimPaymentMethod ON;

            INSERT INTO DWH.DimPaymentMethod
            (
                PaymentMethod_SK,
                PaymentMethod
            )
            VALUES (-1, 'UNKNOWN');

            SET IDENTITY_INSERT DWH.DimPaymentMethod OFF;
        END;


        /*================================================
          2. DIM BOOK
          - Insert new books
          - Support inferred members
          - Update existing books
          - Handle deleted books
        ================================================*/

        -- Insert new and inferred members
        ;WITH BookKeys AS
        (
            SELECT BookID
            FROM STG.Book
            WHERE IsNew IN (1, 2)
              AND BookID IS NOT NULL

            UNION

            SELECT BookID
            FROM STG.Sales
            WHERE IsNew IN (1, 2)
              AND BookID IS NOT NULL
        )
        INSERT INTO DWH.DimBook
        (
            Book_ID,
            ISBN,
            Book_Title,
            Category_Name,
            Description,
            Price,
            IsDeleted
        )
        SELECT
            K.BookID,
            COALESCE(B.ISBN, 'UNKNOWN'),
            COALESCE(B.BookTitle, 'UNKNOWN'),
            COALESCE(B.CategoryName, 'UNKNOWN'),
            COALESCE(B.Description, 'UNKNOWN'),
            COALESCE(B.Price, 0),
            0
        FROM BookKeys K
        LEFT JOIN STG.Book B
            ON K.BookID = B.BookID
        WHERE NOT EXISTS
        (
            SELECT 1
            FROM DWH.DimBook D
            WHERE D.Book_ID = K.BookID
        );


        -- Update existing books
        UPDATE D
        SET
            D.ISBN = S.ISBN,
            D.Book_Title = S.BookTitle,
            D.Category_Name = S.CategoryName,
            D.Description = S.Description,
            D.Price = S.Price,
            D.IsDeleted = 0
        FROM DWH.DimBook D
        INNER JOIN STG.Book S
            ON D.Book_ID = S.BookID
        WHERE S.IsNew IN (1, 2);


        -- Mark deleted books
        UPDATE D
        SET D.IsDeleted = 1
        FROM DWH.DimBook D
        INNER JOIN STG.Book S
            ON D.Book_ID = S.BookID
        WHERE S.IsNew = 3;


        /*================================================
          3. DIM PROMOTION PACKAGE
          - Insert new and inferred packages
          - Update existing packages
          - Handle deleted packages
        ================================================*/

        ;WITH PromotionKeys AS
        (
            SELECT PromotionID
            FROM STG.PromotionPackages
            WHERE IsNew IN (1, 2)
              AND PromotionID IS NOT NULL

            UNION

            SELECT PromotionID
            FROM STG.Sales
            WHERE IsNew IN (1, 2)
              AND PromotionID IS NOT NULL
        )
        INSERT INTO DWH.DimPromotionPackage
        (
            Promotion_ID,
            Promotion_Code,
            Promotion_Name,
            IsDeleted
        )
        SELECT
            K.PromotionID,
            COALESCE(P.PromotionCode, 'UNKNOWN'),
            COALESCE(P.PromotionName, 'UNKNOWN'),
            0
        FROM PromotionKeys K
        LEFT JOIN STG.PromotionPackages P
            ON K.PromotionID = P.PromotionID
        WHERE NOT EXISTS
        (
            SELECT 1
            FROM DWH.DimPromotionPackage D
            WHERE D.Promotion_ID = K.PromotionID
        );


        -- Update existing packages
        UPDATE D
        SET
            D.Promotion_Code = S.PromotionCode,
            D.Promotion_Name = S.PromotionName,
            D.IsDeleted = 0
        FROM DWH.DimPromotionPackage D
        INNER JOIN STG.PromotionPackages S
            ON D.Promotion_ID = S.PromotionID
        WHERE S.IsNew IN (1, 2);


        -- Mark deleted packages
        UPDATE D
        SET D.IsDeleted = 1
        FROM DWH.DimPromotionPackage D
        INNER JOIN STG.PromotionPackages S
            ON D.Promotion_ID = S.PromotionID
        WHERE S.IsNew = 3;


        /*================================================
          4. DIM PROMOTION BENEFIT
        ================================================*/

        -- Update existing benefits
        UPDATE D
        SET
            D.PromotionPackage_SK =
                COALESCE(P.PromotionPackage_SK, -1),
            D.Benefit_Code = S.BenefitCode,
            D.Benefit_Name = S.BenefitName,
            D.Discount_Percent = S.DiscountPercent,
            D.IsDeleted = 0
        FROM DWH.DimPromotionBenefit D
        INNER JOIN STG.PromotionBenefits S
            ON D.PromotionBenefit_ID = S.PromotionBenefitID
        LEFT JOIN DWH.DimPromotionPackage P
            ON S.PromotionID = P.Promotion_ID
        WHERE S.IsNew IN (1, 2);


        -- Insert new benefits
        INSERT INTO DWH.DimPromotionBenefit
        (
            PromotionBenefit_ID,
            PromotionPackage_SK,
            Benefit_Code,
            Benefit_Name,
            Discount_Percent,
            IsDeleted
        )
        SELECT
            S.PromotionBenefitID,
            COALESCE(P.PromotionPackage_SK, -1),
            S.BenefitCode,
            S.BenefitName,
            S.DiscountPercent,
            0
        FROM STG.PromotionBenefits S
        LEFT JOIN DWH.DimPromotionPackage P
            ON S.PromotionID = P.Promotion_ID
        WHERE S.IsNew IN (1, 2)
          AND NOT EXISTS
          (
              SELECT 1
              FROM DWH.DimPromotionBenefit D
              WHERE D.PromotionBenefit_ID =
                    S.PromotionBenefitID
          );


        -- Mark deleted benefits
        UPDATE D
        SET D.IsDeleted = 1
        FROM DWH.DimPromotionBenefit D
        INNER JOIN STG.PromotionBenefits S
            ON D.PromotionBenefit_ID = S.PromotionBenefitID
        WHERE S.IsNew = 3;


        /*================================================
          5. DIM PAYMENT METHOD
        ================================================*/

        INSERT INTO DWH.DimPaymentMethod
        (
            PaymentMethod
        )
        SELECT DISTINCT S.PaymentMethod
        FROM STG.PaymentMethod S
        WHERE S.PaymentMethod IS NOT NULL
          AND NOT EXISTS
          (
              SELECT 1
              FROM DWH.DimPaymentMethod D
              WHERE D.PaymentMethod = S.PaymentMethod
          );


        /*================================================
          6. DIM DATE
        ================================================*/

        INSERT INTO DWH.DimDate
        (
            Date_SK,
            FullDate,
            [Day],
            [Month],
            MonthName,
            [Quarter],
            [Year],
            DayOfWeek,
            DayName
        )
        SELECT DISTINCT
            CONVERT(INT, CONVERT(CHAR(8), S.SaleDate, 112)),
            S.SaleDate,
            DAY(S.SaleDate),
            MONTH(S.SaleDate),
            DATENAME(MONTH, S.SaleDate),
            DATEPART(QUARTER, S.SaleDate),
            YEAR(S.SaleDate),
            DATEPART(WEEKDAY, S.SaleDate),
            DATENAME(WEEKDAY, S.SaleDate)
        FROM STG.Sales S
        WHERE S.IsNew IN (1, 2)
          AND S.SaleDate IS NOT NULL
          AND NOT EXISTS
          (
              SELECT 1
              FROM DWH.DimDate D
              WHERE D.FullDate = S.SaleDate
          );


        /*================================================
          7. FACT SALES - UPDATE EXISTING RECORDS
        ================================================*/

        UPDATE F
        SET
            F.SaleID = S.SaleID,
            F.ReceiptNumber = S.ReceiptNumber,
            F.LineNumber = S.LineNumber,

            F.Book_SK =
                COALESCE(B.Book_SK, -1),

            F.Date_SK =
                COALESCE(D.Date_SK, F.Date_SK),

            F.PaymentMethod_SK =
                COALESCE(PM.PaymentMethod_SK, -1),

            F.PromotionPackage_SK =
                COALESCE(PP.PromotionPackage_SK, -1),

            F.Quantity = S.Quantity,
            F.UnitPrice = S.UnitPrice,
            F.DiscountAmount = S.DiscountAmount,

            F.IsDeleted =
                CASE WHEN S.IsNew = 3 THEN 1 ELSE 0 END

        FROM DWH.FactSales F
        INNER JOIN STG.Sales S
            ON F.SalesLineID = S.SalesLineID

        LEFT JOIN DWH.DimBook B
            ON S.BookID = B.Book_ID
           AND B.IsDeleted = 0

        LEFT JOIN DWH.DimDate D
            ON CAST(S.SaleDate AS DATE) = D.FullDate

        LEFT JOIN DWH.DimPaymentMethod PM
            ON S.PaymentMethod = PM.PaymentMethod

        LEFT JOIN DWH.DimPromotionPackage PP
            ON S.PromotionID = PP.Promotion_ID
           AND PP.IsDeleted = 0

        WHERE S.IsNew IN (1, 2, 3);


        /*================================================
          8. FACT SALES - INSERT NEW RECORDS
        ================================================*/

        INSERT INTO DWH.FactSales
        (
            SalesLineID,
            SaleID,
            ReceiptNumber,
            LineNumber,
            Book_SK,
            Date_SK,
            PaymentMethod_SK,
            PromotionPackage_SK,
            Quantity,
            UnitPrice,
            DiscountAmount,
            IsDeleted
        )
        SELECT
            S.SalesLineID,
            S.SaleID,
            S.ReceiptNumber,
            S.LineNumber,

            COALESCE(B.Book_SK, -1),
            D.Date_SK,
            COALESCE(PM.PaymentMethod_SK, -1),
            COALESCE(PP.PromotionPackage_SK, -1),

            S.Quantity,
            S.UnitPrice,
            S.DiscountAmount,
            0

        FROM STG.Sales S

        LEFT JOIN DWH.DimBook B
            ON S.BookID = B.Book_ID
           AND B.IsDeleted = 0

        INNER JOIN DWH.DimDate D
            ON CAST(S.SaleDate AS DATE) = D.FullDate

        LEFT JOIN DWH.DimPaymentMethod PM
            ON S.PaymentMethod = PM.PaymentMethod

        LEFT JOIN DWH.DimPromotionPackage PP
            ON S.PromotionID = PP.Promotion_ID
           AND PP.IsDeleted = 0

        WHERE S.IsNew IN (1, 2)
          AND NOT EXISTS
          (
              SELECT 1
              FROM DWH.FactSales F
              WHERE F.SalesLineID = S.SalesLineID
          );


        /*================================================
          9. RESET STG FLAGS AFTER SUCCESSFUL DWH LOAD
        ================================================*/

        UPDATE STG.Book
        SET IsNew = 0
        WHERE IsNew IN (1, 2, 3);

        UPDATE STG.PromotionPackages
        SET IsNew = 0
        WHERE IsNew IN (1, 2, 3);

        UPDATE STG.PromotionBenefits
        SET IsNew = 0
        WHERE IsNew IN (1, 2, 3);

        UPDATE STG.Sales
        SET IsNew = 0
        WHERE IsNew IN (1, 2, 3);


        COMMIT TRANSACTION;

    END TRY
    BEGIN CATCH

        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        -- Ensure IDENTITY_INSERT is OFF after an error
        BEGIN TRY
            SET IDENTITY_INSERT DWH.DimBook OFF;
        END TRY
        BEGIN CATCH
        END CATCH;

        BEGIN TRY
            SET IDENTITY_INSERT DWH.DimPromotionPackage OFF;
        END TRY
        BEGIN CATCH
        END CATCH;

        BEGIN TRY
            SET IDENTITY_INSERT DWH.DimPaymentMethod OFF;
        END TRY
        BEGIN CATCH
        END CATCH;

        THROW;
    END CATCH
END;
GO
