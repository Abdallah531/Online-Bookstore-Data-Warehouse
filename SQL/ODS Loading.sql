
CREATE OR ALTER PROCEDURE ODS.Load_ODS_Incremental
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        -- Categories
        MERGE ODS.Categories AS T
        USING
        (
            SELECT CategoryID, CategoryName, Description
            FROM AZURE_DATAB5.datab5.dbo.Categories
        ) AS S
        ON T.CategoryID = S.CategoryID

        WHEN MATCHED THEN
            UPDATE SET
                T.CategoryName = S.CategoryName,
                T.Description = S.Description,
                T.IsNew =
                    CASE WHEN EXISTS
                    (
                        SELECT T.CategoryName, T.Description
                        EXCEPT
                        SELECT S.CategoryName, S.Description
                    )
                    THEN 2 ELSE 0 END

        WHEN NOT MATCHED BY TARGET THEN
            INSERT (CategoryID, CategoryName, Description, IsNew)
            VALUES (S.CategoryID, S.CategoryName, S.Description, 1)

        WHEN NOT MATCHED BY SOURCE THEN
            UPDATE SET T.IsNew = 3;


        -- Books
        MERGE ODS.Book AS T
        USING
        (
            SELECT BookID, ISBN, BookTitle, CategoryID, Price
            FROM AZURE_DATAB5.datab5.dbo.Books
        ) AS S
        ON T.BookID = S.BookID

        WHEN MATCHED THEN
            UPDATE SET
                T.ISBN = S.ISBN,
                T.BookTitle = S.BookTitle,
                T.CategoryID = S.CategoryID,
                T.Price = S.Price,
                T.IsNew =
                    CASE WHEN EXISTS
                    (
                        SELECT T.ISBN, T.BookTitle, T.CategoryID, T.Price
                        EXCEPT
                        SELECT S.ISBN, S.BookTitle, S.CategoryID, S.Price
                    )
                    THEN 2 ELSE 0 END

        WHEN NOT MATCHED BY TARGET THEN
            INSERT (BookID, ISBN, BookTitle, CategoryID, Price, IsNew)
            VALUES (S.BookID, S.ISBN, S.BookTitle, S.CategoryID, S.Price, 1)

        WHEN NOT MATCHED BY SOURCE THEN
            UPDATE SET T.IsNew = 3;


        -- Promotions
        MERGE ODS.Promotions AS T
        USING
        (
            SELECT
                PromotionBenefitID, PromotionID,
                PromotionCode, PromotionName,
                BenefitCode, BenefitName, DiscountPercent
            FROM AZURE_DATAB5.datab5.dbo.Promotions
        ) AS S
        ON T.PromotionBenefitID = S.PromotionBenefitID

        WHEN MATCHED THEN
            UPDATE SET
                T.PromotionID = S.PromotionID,
                T.PromotionCode = S.PromotionCode,
                T.PromotionName = S.PromotionName,
                T.BenefitCode = S.BenefitCode,
                T.BenefitName = S.BenefitName,
                T.DiscountPercent = S.DiscountPercent,
                T.IsNew =
                    CASE WHEN EXISTS
                    (
                        SELECT
                            T.PromotionID, T.PromotionCode,
                            T.PromotionName, T.BenefitCode,
                            T.BenefitName, T.DiscountPercent
                        EXCEPT
                        SELECT
                            S.PromotionID, S.PromotionCode,
                            S.PromotionName, S.BenefitCode,
                            S.BenefitName, S.DiscountPercent
                    )
                    THEN 2 ELSE 0 END

        WHEN NOT MATCHED BY TARGET THEN
            INSERT
            (
                PromotionBenefitID, PromotionID,
                PromotionCode, PromotionName,
                BenefitCode, BenefitName, DiscountPercent, IsNew
            )
            VALUES
            (
                S.PromotionBenefitID, S.PromotionID,
                S.PromotionCode, S.PromotionName,
                S.BenefitCode, S.BenefitName, S.DiscountPercent, 1
            )

        WHEN NOT MATCHED BY SOURCE THEN
            UPDATE SET T.IsNew = 3;


        -- Sales
        MERGE ODS.Sales AS T
        USING
        (
            SELECT
                SalesLineID, SaleID, ReceiptNumber, LineNumber,
                BookID, SaleDate, PaymentMethod, Quantity,
                UnitPrice, DiscountAmount, PromotionID
            FROM AZURE_DATAB5.datab5.dbo.Sales
        ) AS S
        ON T.SalesLineID = S.SalesLineID

        WHEN MATCHED THEN
            UPDATE SET
                T.SaleID = S.SaleID,
                T.ReceiptNumber = S.ReceiptNumber,
                T.LineNumber = S.LineNumber,
                T.BookID = S.BookID,
                T.SaleDate = S.SaleDate,
                T.PaymentMethod = S.PaymentMethod,
                T.Quantity = S.Quantity,
                T.UnitPrice = S.UnitPrice,
                T.DiscountAmount = S.DiscountAmount,
                T.PromotionID = S.PromotionID,
                T.IsNew =
                    CASE WHEN EXISTS
                    (
                        SELECT
                            T.SaleID, T.ReceiptNumber, T.LineNumber,
                            T.BookID, T.SaleDate, T.PaymentMethod,
                            T.Quantity, T.UnitPrice, T.DiscountAmount,
                            T.PromotionID
                        EXCEPT
                        SELECT
                            S.SaleID, S.ReceiptNumber, S.LineNumber,
                            S.BookID, S.SaleDate, S.PaymentMethod,
                            S.Quantity, S.UnitPrice, S.DiscountAmount,
                            S.PromotionID
                    )
                    THEN 2 ELSE 0 END

        WHEN NOT MATCHED BY TARGET THEN
            INSERT
            (
                SalesLineID, SaleID, ReceiptNumber, LineNumber,
                BookID, SaleDate, PaymentMethod, Quantity,
                UnitPrice, DiscountAmount, PromotionID, IsNew
            )
            VALUES
            (
                S.SalesLineID, S.SaleID, S.ReceiptNumber, S.LineNumber,
                S.BookID, S.SaleDate, S.PaymentMethod, S.Quantity,
                S.UnitPrice, S.DiscountAmount, S.PromotionID, 1
            )

        WHEN NOT MATCHED BY SOURCE THEN
            UPDATE SET T.IsNew = 3;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        THROW;
    END CATCH
END;
GO
